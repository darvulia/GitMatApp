import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/utils/uuid_generator.dart';
import '../../domain/entities/cash_register_models.dart';

final cashRepositoryProvider = Provider<CashRepository>((ref) {
  return CashRepository(ref.watch(databaseProvider));
});

/// Repositorio de caja única, movimientos monetarios y cortes de caja (`CAJ-`).
class CashRepository {
  final AppDatabase db;

  CashRepository(this.db);

  Future<String> getActiveCashRegisterId() async {
    final openRows = await (db.select(db.cashRegister)
          ..orderBy([(t) => OrderingTerm.desc(t.isOpen)])
          ..limit(1))
        .get();
    if (openRows.isNotEmpty) return openRows.first.id;

    final newId = UuidGenerator.v4();
    final nowIso = DateTime.now().toIso8601String();
    await db.into(db.cashRegister).insert(
          CashRegisterCompanion.insert(
            id: newId,
            openingBalanceCents: 2000000,
            openedAt: nowIso,
            createdAt: nowIso,
          ),
        );
    return newId;
  }

  Future<int> getOpeningBalanceCents() async {
    final registerId = await getActiveCashRegisterId();
    final row = await (db.select(db.cashRegister)
          ..where((t) => t.id.equals(registerId)))
        .getSingleOrNull();
    return row?.openingBalanceCents ?? 2000000;
  }

  Future<void> updateOpeningBalanceCents(int newCents) async {
    final registerId = await getActiveCashRegisterId();
    await (db.update(db.cashRegister)..where((t) => t.id.equals(registerId)))
        .write(CashRegisterCompanion(openingBalanceCents: Value(newCents)));
  }

  Future<List<CashMovementRecord>> getManualCashMovements() async {
    final rows = await (db.select(db.cashMovements)
          ..orderBy([(t) => OrderingTerm.desc(t.movementAt)]))
        .get();
    return rows
        .map(
          (r) => CashMovementRecord(
            id: r.id,
            folio: r.folio,
            direction: CashMovementDirection.fromCode(r.direction),
            amountCents: r.amountCents,
            paymentMethod: CashPaymentMethod.fromCode(r.paymentMethod),
            category: switch (r.referenceType) {
              'MANUAL_INFLOW' => 'Ingreso / Refuerzo',
              'PURCHASE_TICKET' => 'Compra Metal',
              'PURCHASE_TICKET_CANCEL' => 'Reversión Compra',
              _ => 'Gasto Operativo',
            },
            title: r.title,
            description: r.description,
            referenceType: r.referenceType,
            referenceId: r.referenceId,
            createdAt: DateTime.tryParse(r.movementAt) ?? DateTime.now(),
          ),
        )
        .toList();
  }

  Future<void> insertCashMovement(CashMovementRecord record) async {
    if (!CashRegisterDomain.isValidMovementAmountCents(record.amountCents)) {
      throw ArgumentError('amount_cents debe ser mayor a 0');
    }
    final registerId = await getActiveCashRegisterId();
    final id = UuidGenerator.isValid(record.id) ? record.id : UuidGenerator.v4();
    await db.into(db.cashMovements).insert(
          CashMovementsCompanion.insert(
            id: id,
            folio: record.folio,
            cashRegisterId: registerId,
            direction: record.direction.code,
            amountCents: record.amountCents,
            paymentMethod: Value(record.paymentMethod.code),
            referenceType: Value(record.referenceType),
            referenceId: Value(record.referenceId),
            title: record.title,
            description: record.description,
            movementAt: record.createdAt.toIso8601String(),
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
  }

  Future<List<CashCutRecord>> getCashCuts() async {
    final rows = await (db.select(db.cashCuts)
          ..orderBy([(t) => OrderingTerm.desc(t.cutDate)]))
        .get();
    return rows
        .map(
          (r) => CashCutRecord(
            id: r.id,
            folio: r.folio,
            cutDate: DateTime.tryParse(r.cutDate) ?? DateTime.now(),
            openingBalanceCents: r.openingBalanceCents,
            totalInflowsCents: r.totalInflowsCents,
            totalOutflowsCents: r.totalOutflowsCents,
            expectedBalanceCents: r.expectedBalanceCents,
            countedCashCents: r.countedCashCents ?? r.expectedBalanceCents,
            differenceCents: r.differenceCents ?? 0,
            notes: r.notes ?? '',
            createdAt: DateTime.tryParse(r.createdAt) ?? DateTime.now(),
          ),
        )
        .toList();
  }

  Future<void> insertCashCut(CashCutRecord cut) async {
    final registerId = await getActiveCashRegisterId();
    final id = UuidGenerator.isValid(cut.id) ? cut.id : UuidGenerator.v4();
    await db.into(db.cashCuts).insert(
          CashCutsCompanion.insert(
            id: id,
            folio: cut.folio,
            cashRegisterId: registerId,
            cutDate: cut.cutDate.toIso8601String(),
            openingBalanceCents: cut.openingBalanceCents,
            totalInflowsCents: cut.totalInflowsCents,
            totalOutflowsCents: cut.totalOutflowsCents,
            expectedBalanceCents: cut.expectedBalanceCents,
            countedCashCents: Value(cut.countedCashCents),
            differenceCents: Value(cut.differenceCents),
            notes: Value(cut.notes),
            createdAt: cut.createdAt.toIso8601String(),
          ),
        );
  }
}

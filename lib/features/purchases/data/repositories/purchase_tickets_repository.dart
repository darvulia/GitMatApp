import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/utils/uuid_generator.dart';

final purchaseTicketsRepositoryProvider =
    Provider<PurchaseTicketsRepository>((ref) {
  return PurchaseTicketsRepository(ref.watch(databaseProvider));
});

/// Stream reactivo de los tickets de compra pagados (`purchase_tickets` + `purchase_ticket_items`).
final paidPurchaseTicketsStreamProvider =
    StreamProvider.autoDispose<List<PurchaseTicketAggregate>>((ref) {
  final repo = ref.watch(purchaseTicketsRepositoryProvider);
  return repo.watchPaidPurchaseTickets();
});

/// Stream reactivo del Top 20 de detalles de compra (`purchase_ticket_items`) de tickets pagados.
final recentPurchaseItemsStreamProvider =
    StreamProvider.autoDispose<List<RecentPurchaseItemRecord>>((ref) {
  final repo = ref.watch(purchaseTicketsRepositoryProvider);
  return repo.watchRecentPurchaseTicketItems(limit: 20);
});

/// DTO de un renglón de detalle (`purchase_ticket_items`) con su ticket padre (`purchase_tickets`).
class RecentPurchaseItemRecord {
  final PurchaseTicket ticket;
  final PurchaseTicketItem item;

  const RecentPurchaseItemRecord({
    required this.ticket,
    required this.item,
  });
}

/// DTO de ticket de compra con sus renglones (`purchase_tickets` + `purchase_ticket_items`).
class PurchaseTicketAggregate {
  final PurchaseTicket ticket;
  final List<PurchaseTicketItem> items;

  const PurchaseTicketAggregate({
    required this.ticket,
    required this.items,
  });
}

/// Entrada para crear un renglón de ticket de compra multi-ítem.
class PurchaseTicketItemDraft {
  final String id;
  final String materialId;
  final String? materialCode;
  final String materialName;
  final String? classificationId;
  final String? classificationName;
  final String? qualityLabel;
  final int grossWeightGrams;
  final int tareWeightGrams;
  final String shrinkageType; // PERCENT | FIXED
  final int? shrinkagePctBasisPoints;
  final int shrinkageWeightGrams;
  final int netWeightGrams;
  final int pricePerKgCents;
  final int lineTotalCents;
  final String? qualityNotes;

  const PurchaseTicketItemDraft({
    required this.id,
    required this.materialId,
    this.materialCode,
    required this.materialName,
    this.classificationId,
    this.classificationName,
    this.qualityLabel,
    required this.grossWeightGrams,
    this.tareWeightGrams = 0,
    this.shrinkageType = 'FIXED',
    this.shrinkagePctBasisPoints,
    this.shrinkageWeightGrams = 0,
    required this.netWeightGrams,
    required this.pricePerKgCents,
    required this.lineTotalCents,
    this.qualityNotes,
  });
}

/// Repositorio transaccional de tickets de compra multi-ítem (`CMP-`), historial filtrado y exportaciones.
class PurchaseTicketsRepository {
  final AppDatabase db;

  PurchaseTicketsRepository(this.db);

  Future<void> createPurchaseTicketTransaction({
    required String id,
    required String folio,
    String? sellerId,
    String? sellerName,
    String? priceListId,
    required DateTime purchaseDate,
    required List<PurchaseTicketItemDraft> items,
    int? totalPaidCentsOverride,
    String paymentMethod = 'CASH',
    String? paymentReference,
    String? notes,
  }) async {
    if (items.isEmpty) {
      throw ArgumentError('El ticket de compra debe incluir al menos un ítem.');
    }
    if (paymentMethod != 'CASH' && paymentMethod != 'SPEI_TRANSFER') {
      throw ArgumentError('Método de pago no permitido: $paymentMethod');
    }

    int subtotalCents = 0;
    int totalGrossGrams = 0;
    int totalShrinkageGrams = 0;
    int totalNetGrams = 0;

    for (final item in items) {
      if (item.grossWeightGrams <= 0 || item.pricePerKgCents <= 0) {
        throw ArgumentError(
          'Peso bruto y precio por kg deben ser mayores a 0.',
        );
      }
      if (item.tareWeightGrams < 0 ||
          item.shrinkageWeightGrams < 0 ||
          item.netWeightGrams < 0) {
        throw ArgumentError('Tara, merma y peso neto no pueden ser negativos.');
      }
      subtotalCents += item.lineTotalCents;
      totalGrossGrams += item.grossWeightGrams;
      totalShrinkageGrams += item.shrinkageWeightGrams;
      totalNetGrams += item.netWeightGrams;
    }

    final totalPayableCents = subtotalCents;
    final totalPaidCents = totalPaidCentsOverride ?? totalPayableCents;
    if (totalPaidCents <= 0) {
      throw ArgumentError('total_paid_cents debe ser mayor a 0.');
    }

    final nowIso = DateTime.now().toIso8601String();
    final purchaseDateIso = purchaseDate.toIso8601String();
    final ticketUuid = UuidGenerator.isValid(id) ? id : UuidGenerator.v4();

    await db.transaction(() async {
      final registerRows = await (db.select(db.cashRegister)
            ..orderBy([(t) => OrderingTerm.desc(t.isOpen)])
            ..limit(1))
          .get();
      final cashRegisterId = registerRows.isNotEmpty
          ? registerRows.first.id
          : UuidGenerator.v4();
      if (registerRows.isEmpty) {
        await db.into(db.cashRegister).insert(
              CashRegisterCompanion.insert(
                id: cashRegisterId,
                openingBalanceCents: 2000000,
                openedAt: nowIso,
                createdAt: nowIso,
              ),
            );
      }

      await db.into(db.purchaseTickets).insert(
            PurchaseTicketsCompanion.insert(
              id: ticketUuid,
              folio: folio,
              sellerId: Value(sellerId),
              sellerName: Value(sellerName),
              priceListId: Value(priceListId),
              purchaseDate: purchaseDateIso,
              subtotalCents: subtotalCents,
              totalPayableCents: totalPayableCents,
              totalPaidCents: Value(totalPaidCents),
              totalGrossWeightGrams: Value(totalGrossGrams),
              totalShrinkageWeightGrams: Value(totalShrinkageGrams),
              totalNetWeightGrams: Value(totalNetGrams),
              paymentMethod: paymentMethod,
              paymentReference: Value(paymentReference),
              status: 'PAID',
              notes: Value(notes),
              createdAt: nowIso,
              paidAt: Value(nowIso),
            ),
          );

      for (final item in items) {
        final itemUuid =
            UuidGenerator.isValid(item.id) ? item.id : UuidGenerator.v4();
        await db.into(db.purchaseTicketItems).insert(
              PurchaseTicketItemsCompanion.insert(
                id: itemUuid,
                purchaseTicketId: ticketUuid,
                materialId: item.materialId,
                materialCode: Value(item.materialCode),
                materialName: Value(item.materialName),
                classificationId: Value(item.classificationId),
                classificationName: Value(item.classificationName),
                qualityLabel: Value(item.qualityLabel),
                grossWeightGrams: item.grossWeightGrams,
                tareWeightGrams: Value(item.tareWeightGrams),
                shrinkageType: item.shrinkageType,
                shrinkagePctBasisPoints: Value(item.shrinkagePctBasisPoints),
                shrinkageWeightGrams: Value(item.shrinkageWeightGrams),
                netWeightGrams: item.netWeightGrams,
                pricePerKgCents: item.pricePerKgCents,
                lineTotalCents: item.lineTotalCents,
                qualityNotes: Value(item.qualityNotes),
                createdAt: nowIso,
              ),
            );

        if (item.netWeightGrams > 0) {
          await db.into(db.inventoryMovements).insert(
                InventoryMovementsCompanion.insert(
                  id: UuidGenerator.v4(),
                  materialId: item.materialId,
                  movementType: 'PURCHASE_IN',
                  quantityGrams: item.netWeightGrams,
                  referenceType: 'PURCHASE_TICKET',
                  referenceId: ticketUuid,
                  notes: Value('Compra $folio (${item.materialName})'),
                  createdAt: nowIso,
                ),
              );
        }
      }

      await db.into(db.cashMovements).insert(
            CashMovementsCompanion.insert(
              id: UuidGenerator.v4(),
              folio: folio,
              cashRegisterId: cashRegisterId,
              direction: 'OUTFLOW',
              amountCents: totalPaidCents,
              paymentMethod: Value(paymentMethod),
              referenceType: const Value('PURCHASE_TICKET'),
              referenceId: Value(ticketUuid),
              title: 'Compra $folio',
              description: sellerName != null && sellerName.isNotEmpty
                  ? 'Compra a $sellerName ($folio)'
                  : 'Compra en mostrador ($folio)',
              movementAt: purchaseDateIso,
              createdAt: nowIso,
            ),
          );
    });
  }

  /// Observa en tiempo real los tickets pagados (`PAID`) con sus renglones ordenados del más reciente al más antiguo.
  Stream<List<PurchaseTicketAggregate>> watchPaidPurchaseTickets() {
    final query = db.select(db.purchaseTickets)
      ..where((t) => t.status.equals('PAID'))
      ..orderBy([
        (t) => OrderingTerm.desc(t.purchaseDate),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);

    return query.watch().asyncMap((tickets) async {
      if (tickets.isEmpty) return const <PurchaseTicketAggregate>[];
      final ticketIds = tickets.map((t) => t.id).toList();
      final allItems = await (db.select(db.purchaseTicketItems)
            ..where((i) => i.purchaseTicketId.isIn(ticketIds))
            ..orderBy([(i) => OrderingTerm.asc(i.createdAt)]))
          .get();

      final itemsByTicket = <String, List<PurchaseTicketItem>>{};
      for (final item in allItems) {
        itemsByTicket.putIfAbsent(item.purchaseTicketId, () => []).add(item);
      }

      return tickets
          .map(
            (t) => PurchaseTicketAggregate(
              ticket: t,
              items: itemsByTicket[t.id] ?? const <PurchaseTicketItem>[],
            ),
          )
          .toList();
    });
  }

  /// Observa en tiempo real los últimos [limit] renglones de `purchase_ticket_items`
  /// pertenecientes a tickets pagados (`PAID`), ordenados del más reciente al más antiguo.
  Stream<List<RecentPurchaseItemRecord>> watchRecentPurchaseTicketItems({
    int limit = 20,
  }) {
    final query = db.select(db.purchaseTicketItems).join([
      innerJoin(
        db.purchaseTickets,
        db.purchaseTickets.id.equalsExp(db.purchaseTicketItems.purchaseTicketId),
      ),
    ])
      ..where(db.purchaseTickets.status.equals('PAID'))
      ..orderBy([
        OrderingTerm.desc(db.purchaseTickets.purchaseDate),
        OrderingTerm.desc(db.purchaseTickets.createdAt),
        OrderingTerm.desc(db.purchaseTicketItems.createdAt),
      ])
      ..limit(limit);

    return query.watch().map((rows) {
      return rows
          .map(
            (row) => RecentPurchaseItemRecord(
              ticket: row.readTable(db.purchaseTickets),
              item: row.readTable(db.purchaseTicketItems),
            ),
          )
          .toList();
    });
  }

  Future<List<PurchaseTicketAggregate>> getPurchaseTicketsFiltered({
    DateTime? startDate,
    DateTime? endDate,
    String? classificationId,
    String? materialId,
    bool includeCancelled = false,
  }) async {
    final ticketsQuery = db.select(db.purchaseTickets)
      ..orderBy([(t) => OrderingTerm.desc(t.purchaseDate)]);
    if (!includeCancelled) {
      ticketsQuery.where((t) => t.status.equals('PAID'));
    }

    final tickets = await ticketsQuery.get();
    final allItems = await db.select(db.purchaseTicketItems).get();

    final result = <PurchaseTicketAggregate>[];
    for (final ticket in tickets) {
      final parsedDate = DateTime.tryParse(ticket.purchaseDate);
      if (parsedDate != null) {
        if (startDate != null && parsedDate.isBefore(startDate)) continue;
        if (endDate != null && parsedDate.isAfter(endDate)) continue;
      }

      final ticketItems = allItems
          .where((i) => i.purchaseTicketId == ticket.id)
          .where((i) {
        final matchesClass =
            classificationId == null || i.classificationId == classificationId;
        final matchesMat = materialId == null || i.materialId == materialId;
        return matchesClass && matchesMat;
      }).toList();

      if (ticketItems.isEmpty &&
          (classificationId != null || materialId != null)) {
        continue;
      }

      result.add(PurchaseTicketAggregate(ticket: ticket, items: ticketItems));
    }
    return result;
  }

  Future<void> cancelPurchaseTicket(String ticketId) async {
    final nowIso = DateTime.now().toIso8601String();
    await db.transaction(() async {
      final ticket = await (db.select(db.purchaseTickets)
            ..where((t) => t.id.equals(ticketId)))
          .getSingleOrNull();
      if (ticket == null || ticket.status != 'PAID') return;

      await (db.update(db.purchaseTickets)..where((t) => t.id.equals(ticketId)))
          .write(
        PurchaseTicketsCompanion(
          status: const Value('CANCELLED'),
          cancelledAt: Value(nowIso),
        ),
      );

      final items = await (db.select(db.purchaseTicketItems)
            ..where((t) => t.purchaseTicketId.equals(ticketId)))
          .get();

      for (final item in items) {
        if (item.netWeightGrams > 0) {
          await db.into(db.inventoryMovements).insert(
                InventoryMovementsCompanion.insert(
                  id: UuidGenerator.v4(),
                  materialId: item.materialId,
                  movementType: 'CANCELLATION_OUT',
                  quantityGrams: item.netWeightGrams,
                  referenceType: 'PURCHASE_TICKET_CANCEL',
                  referenceId: ticketId,
                  notes: Value('Cancelación compra ${ticket.folio}'),
                  createdAt: nowIso,
                ),
              );
        }
      }

      final registerRows = await (db.select(db.cashRegister)
            ..orderBy([(t) => OrderingTerm.desc(t.isOpen)])
            ..limit(1))
          .get();
      final cashRegisterId = registerRows.isNotEmpty
          ? registerRows.first.id
          : null;

      final refundCents = ticket.totalPaidCents > 0
          ? ticket.totalPaidCents
          : ticket.totalPayableCents;
      if (refundCents > 0 && cashRegisterId != null) {
        await db.into(db.cashMovements).insert(
              CashMovementsCompanion.insert(
                id: UuidGenerator.v4(),
                folio: '${ticket.folio}-REV',
                cashRegisterId: cashRegisterId,
                direction: 'INFLOW',
                amountCents: refundCents,
                paymentMethod: Value(ticket.paymentMethod),
                referenceType: const Value('PURCHASE_TICKET_CANCEL'),
                referenceId: Value(ticketId),
                title: 'Reversión ${ticket.folio}',
                description: 'Cancelación lógica de compra ${ticket.folio}',
                movementAt: nowIso,
                createdAt: nowIso,
              ),
            );
      }
    });
  }

  Future<void> insertReportExport(ReportExportsCompanion entry) async {
    await db.into(db.reportExports).insertOnConflictUpdate(entry);
  }

  Future<List<ReportExport>> getReportExports() {
    return (db.select(db.reportExports)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Future<Set<int>> getCancelledLegacyPurchaseIds() async {
    final rows = await (db.select(db.purchaseTickets)
          ..where((t) => t.status.equals('CANCELLED')))
        .get();
    final ids = <int>{};
    for (final r in rows) {
      final fromNotes = r.notes != null && r.notes!.startsWith('legacy-')
          ? int.tryParse(r.notes!.replaceFirst('legacy-', ''))
          : null;
      final fromId = r.id.startsWith('legacy-')
          ? int.tryParse(r.id.replaceFirst('legacy-', ''))
          : null;
      final parsed = fromNotes ?? fromId;
      if (parsed != null) ids.add(parsed);
    }
    return ids;
  }

  Future<void> markLegacyPurchaseCancelled({
    required int legacyId,
    required String folio,
    required int totalCents,
  }) async {
    final nowIso = DateTime.now().toIso8601String();
    await db.transaction(() async {
      await db.into(db.purchaseTickets).insertOnConflictUpdate(
            PurchaseTicketsCompanion.insert(
              id: UuidGenerator.v4(),
              folio: folio,
              sellerId: const Value(null),
              purchaseDate: nowIso,
              subtotalCents: totalCents,
              totalPayableCents: totalCents,
              totalPaidCents: Value(totalCents),
              paymentMethod: 'CASH',
              status: 'CANCELLED',
              notes: Value('legacy-$legacyId'),
              createdAt: nowIso,
              cancelledAt: Value(nowIso),
            ),
          );
    });
  }
}

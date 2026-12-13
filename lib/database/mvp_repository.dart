import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/admin/domain/entities/backup_history_record.dart';
import '../features/admin/domain/entities/cash_register_models.dart';
import '../features/admin/domain/entities/delivery_cutoff.dart';
import '../features/purchases/presentation/providers/purchases_provider.dart';
import 'app_database.dart';

/// Provider global del repositorio MVP sobre Drift / SQLite local.
final mvpRepositoryProvider = Provider<MvpDriftRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return MvpDriftRepository(db);
});

/// DTO de lista de precios con sus renglones por material (`price_lists` + `price_list_items`).
class PriceListAggregate {
  final PriceList list;
  final Map<String, int> pricesPerKgCents;
  final String? clonedFromFolio;

  const PriceListAggregate({
    required this.list,
    required this.pricesPerKgCents,
    this.clonedFromFolio,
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

/// Repositorio centralizado en Drift / SQLite para las 17 tablas oficiales del MVP v1.1.
class MvpDriftRepository {
  final AppDatabase db;

  MvpDriftRepository(this.db);

  // ── 1. Catálogos (Vendedores, Compradores, Clasificaciones, Materiales) ─────

  Stream<List<Seller>> watchSellers() {
    return (db.select(db.sellers)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  Future<List<Seller>> getSellers() {
    return (db.select(db.sellers)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Future<void> upsertSeller({
    required String id,
    required String name,
    String? phone,
    String? notes,
    bool isActive = true,
  }) async {
    final nowIso = DateTime.now().toIso8601String();
    final existing =
        await (db.select(db.sellers)..where((t) => t.id.equals(id)))
            .getSingleOrNull();
    if (existing == null) {
      await db.into(db.sellers).insert(
            SellersCompanion.insert(
              id: id,
              name: name,
              phone: Value(phone),
              notes: Value(notes),
              isActive: Value(isActive),
              createdAt: nowIso,
              updatedAt: nowIso,
            ),
          );
    } else {
      await (db.update(db.sellers)..where((t) => t.id.equals(id))).write(
        SellersCompanion(
          name: Value(name),
          phone: Value(phone),
          notes: Value(notes),
          isActive: Value(isActive),
          updatedAt: Value(nowIso),
        ),
      );
    }
  }

  Future<void> setSellerActive(String id, bool isActive) async {
    await (db.update(db.sellers)..where((t) => t.id.equals(id))).write(
      SellersCompanion(
        isActive: Value(isActive),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  Stream<List<Buyer>> watchBuyers() {
    return (db.select(db.buyers)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  Future<List<Buyer>> getBuyers() {
    return (db.select(db.buyers)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Future<void> upsertBuyer({
    required String id,
    required String name,
    String? phone,
    String? notes,
    bool isActive = true,
  }) async {
    final nowIso = DateTime.now().toIso8601String();
    final existing =
        await (db.select(db.buyers)..where((t) => t.id.equals(id)))
            .getSingleOrNull();
    if (existing == null) {
      await db.into(db.buyers).insert(
            BuyersCompanion.insert(
              id: id,
              name: name,
              phone: Value(phone),
              notes: Value(notes),
              isActive: Value(isActive),
              createdAt: nowIso,
              updatedAt: nowIso,
            ),
          );
    } else {
      await (db.update(db.buyers)..where((t) => t.id.equals(id))).write(
        BuyersCompanion(
          name: Value(name),
          phone: Value(phone),
          notes: Value(notes),
          isActive: Value(isActive),
          updatedAt: Value(nowIso),
        ),
      );
    }
  }

  Future<void> setBuyerActive(String id, bool isActive) async {
    await (db.update(db.buyers)..where((t) => t.id.equals(id))).write(
      BuyersCompanion(
        isActive: Value(isActive),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  // ── 2. Listas de Precios (Garantía transaccional de única Default) ──────────

  Future<List<PriceListAggregate>> getPriceLists() async {
    final lists = await (db.select(db.priceLists)
          ..orderBy([(t) => OrderingTerm.asc(t.folio)]))
        .get();
    final items = await db.select(db.priceListItems).get();

    final folioById = {for (final l in lists) l.id: l.folio};
    return lists.map((list) {
      final listItems = items.where((i) => i.priceListId == list.id);
      return PriceListAggregate(
        list: list,
        clonedFromFolio:
            list.clonedFromId != null ? folioById[list.clonedFromId!] : null,
        pricesPerKgCents: {
          for (final item in listItems) item.materialId: item.pricePerKgCents,
        },
      );
    }).toList();
  }

  Future<int> getActivePriceListsCount() async {
    final active = await (db.select(db.priceLists)
          ..where((t) => t.isActive.equals(true)))
        .get();
    return active.length;
  }

  Future<void> savePriceList({
    required String id,
    required String folio,
    required String name,
    String? description,
    String? clonedFromId,
    required bool isDefault,
    required bool isActive,
    required Map<String, int> pricesPerKgCents,
  }) async {
    await db.transaction(() async {
      final nowIso = DateTime.now().toIso8601String();
      if (isDefault) {
        await db.update(db.priceLists).write(
              const PriceListsCompanion(isDefault: Value(false)),
            );
      }

      final existing =
          await (db.select(db.priceLists)..where((t) => t.id.equals(id)))
              .getSingleOrNull();
      if (existing == null) {
        await db.into(db.priceLists).insert(
              PriceListsCompanion.insert(
                id: id,
                folio: folio,
                name: name,
                description: Value(description),
                clonedFromId: Value(clonedFromId),
                isDefault: Value(isDefault),
                isActive: Value(isActive),
                createdAt: nowIso,
                updatedAt: nowIso,
              ),
            );
      } else {
        await (db.update(db.priceLists)..where((t) => t.id.equals(id))).write(
          PriceListsCompanion(
            name: Value(name),
            description: Value(description),
            isDefault: Value(isDefault),
            isActive: Value(isActive),
            updatedAt: Value(nowIso),
          ),
        );
      }

      await (db.delete(db.priceListItems)
            ..where((t) => t.priceListId.equals(id)))
          .go();

      for (final entry in pricesPerKgCents.entries) {
        await db.into(db.priceListItems).insert(
              PriceListItemsCompanion.insert(
                id: '$id-${entry.key}',
                priceListId: id,
                materialId: entry.key,
                pricePerKgCents: entry.value,
                createdAt: nowIso,
                updatedAt: nowIso,
              ),
            );
      }
    });
  }

  Future<void> setDefaultPriceList(String id) async {
    await db.transaction(() async {
      final nowIso = DateTime.now().toIso8601String();
      await db.update(db.priceLists).write(
            const PriceListsCompanion(isDefault: Value(false)),
          );
      await (db.update(db.priceLists)..where((t) => t.id.equals(id))).write(
        PriceListsCompanion(
          isDefault: const Value(true),
          isActive: const Value(true),
          updatedAt: Value(nowIso),
        ),
      );
    });
  }

  Future<void> setPriceListActive(String id, bool isActive) async {
    await (db.update(db.priceLists)..where((t) => t.id.equals(id))).write(
      PriceListsCompanion(
        isActive: Value(isActive),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  // ── 3. Cortes de Entrega a Fundición + Movimientos de Inventario ────────────

  Future<List<DeliveryCutoffRecord>> getDeliveryCutoffs() async {
    final cutoffs = await (db.select(db.deliveryCutoffs)
          ..orderBy([(t) => OrderingTerm.desc(t.deliveryDate)]))
        .get();
    final packages = await db.select(db.deliveryPackages).get();

    return cutoffs.map((c) {
      final pkgs = packages
          .where((p) => p.deliveryCutoffId == c.id)
          .map(
            (p) => DeliveryPackageRecord(
              id: p.id,
              materialId: p.materialId,
              materialName: p.materialName,
              materialSymbol: p.materialSymbol,
              classificationLabel: p.classificationLabel,
              packageType: DeliveryPackageType.fromCode(p.packageType),
              packageCount: p.packageCount,
              netWeightGrams: p.netWeightGrams,
              shrinkagePctBasisPoints: p.shrinkagePctBasisPoints,
              referencePricePerKgCents: p.referencePricePerKgCents,
              notes: p.notes ?? '',
              createdAt:
                  DateTime.tryParse(p.createdAt) ?? DateTime.now(),
            ),
          )
          .toList();

      return DeliveryCutoffRecord(
        id: c.id,
        folio: c.folio,
        buyerId: c.buyerId,
        buyerName: c.buyerName,
        destinationName: c.destinationName,
        deliveryDate: DateTime.tryParse(c.deliveryDate) ?? DateTime.now(),
        status: DeliveryCutoffStatus.fromCode(c.status),
        notes: c.notes ?? '',
        packages: pkgs,
        createdAt: DateTime.tryParse(c.createdAt) ?? DateTime.now(),
        confirmedAt:
            c.confirmedAt != null ? DateTime.tryParse(c.confirmedAt!) : null,
      );
    }).toList();
  }

  Future<void> saveDeliveryCutoff(DeliveryCutoffRecord record) async {
    await db.transaction(() async {
      final existing = await (db.select(db.deliveryCutoffs)
            ..where((t) => t.id.equals(record.id)))
          .getSingleOrNull();

      if (existing == null) {
        await db.into(db.deliveryCutoffs).insert(
              DeliveryCutoffsCompanion.insert(
                id: record.id,
                folio: record.folio,
                buyerId: Value(record.buyerId),
                buyerName: Value(record.buyerName),
                destinationName: record.destinationName,
                deliveryDate: record.deliveryDate.toIso8601String(),
                status: record.status.code,
                notes: Value(record.notes),
                createdAt: record.createdAt.toIso8601String(),
                confirmedAt: Value(record.confirmedAt?.toIso8601String()),
              ),
            );
      } else {
        await (db.update(db.deliveryCutoffs)
              ..where((t) => t.id.equals(record.id)))
            .write(
          DeliveryCutoffsCompanion(
            buyerId: Value(record.buyerId),
            buyerName: Value(record.buyerName),
            destinationName: Value(record.destinationName),
            deliveryDate: Value(record.deliveryDate.toIso8601String()),
            status: Value(record.status.code),
            notes: Value(record.notes),
            confirmedAt: Value(record.confirmedAt?.toIso8601String()),
          ),
        );
      }

      // Reemplazar paquetes del corte y actualizar salidas de inventario si está CONFIRMED
      await (db.delete(db.deliveryPackages)
            ..where((t) => t.deliveryCutoffId.equals(record.id)))
          .go();

      final nowIso = DateTime.now().toIso8601String();
      for (final pkg in record.packages) {
        await db.into(db.deliveryPackages).insert(
              DeliveryPackagesCompanion.insert(
                id: pkg.id,
                deliveryCutoffId: record.id,
                materialId: pkg.materialId,
                materialName: pkg.materialName,
                materialSymbol: pkg.materialSymbol,
                classificationLabel: Value(pkg.classificationLabel),
                packageType: pkg.packageType.code,
                packageCount: Value(pkg.packageCount),
                netWeightGrams: pkg.netWeightGrams,
                shrinkagePctBasisPoints: Value(pkg.shrinkagePctBasisPoints),
                referencePricePerKgCents: Value(pkg.referencePricePerKgCents),
                notes: Value(pkg.notes),
                createdAt: pkg.createdAt.toIso8601String(),
              ),
            );

        if (record.status == DeliveryCutoffStatus.confirmed &&
            existing?.status != 'CONFIRMED') {
          await db.into(db.inventoryMovements).insert(
                InventoryMovementsCompanion.insert(
                  id: 'inv-del-${pkg.id}-${DateTime.now().microsecondsSinceEpoch}',
                  materialId: pkg.materialId,
                  movementType: 'DELIVERY_OUT',
                  quantityGrams: pkg.netWeightGrams > 0 ? pkg.netWeightGrams : 1,
                  referenceType: 'DELIVERY_CUTOFF',
                  referenceId: record.id,
                  notes: Value('Entrega ${record.folio} a ${record.destinationName}'),
                  createdAt: nowIso,
                ),
              );
        }
      }

      if (record.status == DeliveryCutoffStatus.cancelled &&
          existing?.status == 'CONFIRMED') {
        for (final pkg in record.packages) {
          await db.into(db.inventoryMovements).insert(
                InventoryMovementsCompanion.insert(
                  id: 'inv-can-${pkg.id}-${DateTime.now().microsecondsSinceEpoch}',
                  materialId: pkg.materialId,
                  movementType: 'CANCELLATION_IN',
                  quantityGrams: pkg.netWeightGrams > 0 ? pkg.netWeightGrams : 1,
                  referenceType: 'DELIVERY_CUTOFF_CANCEL',
                  referenceId: record.id,
                  notes: Value('Reversión por cancelación de ${record.folio}'),
                  createdAt: nowIso,
                ),
              );
        }
      }
    });
  }

  // ── 4. Caja Única, Movimientos y Cortes de Caja ─────────────────────────────

  Future<int> getOpeningBalanceCents() async {
    final row = await (db.select(db.cashRegister)
          ..where((t) => t.id.equals('cash-main')))
        .getSingleOrNull();
    return row?.openingBalanceCents ?? 2000000;
  }

  Future<void> updateOpeningBalanceCents(int newCents) async {
    await (db.update(db.cashRegister)..where((t) => t.id.equals('cash-main')))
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
            category: r.referenceType == 'MANUAL_INFLOW'
                ? 'Ingreso / Refuerzo'
                : 'Gasto Operativo',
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
    await db.into(db.cashMovements).insert(
          CashMovementsCompanion.insert(
            id: record.id,
            folio: record.folio,
            cashRegisterId: 'cash-main',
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
    await db.into(db.cashCuts).insert(
          CashCutsCompanion.insert(
            id: cut.id,
            folio: cut.folio,
            cashRegisterId: 'cash-main',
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

  // ── 5. Historial de Respaldos (`backup_history`) ────────────────────────────

  Future<List<BackupHistoryRecord>> getBackupHistory() async {
    final rows = await (db.select(db.backupHistory)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    return rows
        .map(
          (r) => BackupHistoryRecord(
            id: r.id,
            code: r.code,
            fileName: r.fileName,
            filePath: r.filePath,
            createdAt: DateTime.tryParse(r.createdAt) ?? DateTime.now(),
            fileSizeBytes: r.fileSizeBytes ?? 0,
            status: BackupRecordStatus.fromCode(r.status),
            notes: r.notes ?? '',
          ),
        )
        .toList();
  }

  Future<void> insertBackupHistory(BackupHistoryRecord record) async {
    await db.into(db.backupHistory).insertOnConflictUpdate(
          BackupHistoryCompanion.insert(
            id: record.id,
            code: record.code,
            fileName: record.fileName,
            filePath: record.filePath,
            createdAt: record.createdAt.toIso8601String(),
            fileSizeBytes: Value(record.fileSizeBytes),
            status: record.status.code,
            notes: Value(record.notes),
          ),
        );
  }

  Future<void> deleteBackupHistory(String id) async {
    await (db.delete(db.backupHistory)..where((t) => t.id.equals(id))).go();
  }

  // ── 6. Catálogo de Materiales, Tickets de Compra Multi-Ítem y Exportaciones ─

  Future<List<MaterialClassification>> getMaterialClassifications() {
    return (db.select(db.materialClassifications)
          ..where((t) => t.isActive.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Future<List<CatalogMaterial>> getCatalogMaterials({
    String? classificationId,
    String? query,
  }) async {
    final rows = await (db.select(db.catalogMaterials)
          ..where((t) => t.isActive.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();

    final normalizedQuery = query?.trim().toLowerCase() ?? '';
    return rows.where((m) {
      final matchesClass =
          classificationId == null || m.classificationId == classificationId;
      final matchesQuery = normalizedQuery.isEmpty ||
          m.name.toLowerCase().contains(normalizedQuery) ||
          (m.code?.toLowerCase().contains(normalizedQuery) ?? false);
      return matchesClass && matchesQuery;
    }).toList();
  }

  /// Crea un ticket de compra multi-ítem (`PAID`), su egreso en caja única
  /// (`totalPaidCents`) y las entradas `PURCHASE_IN` de inventario en una sola transacción.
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

    await db.transaction(() async {
      await db.into(db.purchaseTickets).insert(
            PurchaseTicketsCompanion.insert(
              id: id,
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
        await db.into(db.purchaseTicketItems).insert(
              PurchaseTicketItemsCompanion.insert(
                id: item.id,
                purchaseTicketId: id,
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
                  id: 'inv-pur-${item.id}',
                  materialId: item.materialId,
                  movementType: 'PURCHASE_IN',
                  quantityGrams: item.netWeightGrams,
                  referenceType: 'PURCHASE_TICKET',
                  referenceId: id,
                  notes: Value('Compra $folio (${item.materialName})'),
                  createdAt: nowIso,
                ),
              );
        }
      }

      await db.into(db.cashMovements).insert(
            CashMovementsCompanion.insert(
              id: 'cash-pur-$id',
              folio: folio,
              cashRegisterId: 'cash-main',
              direction: 'OUTFLOW',
              amountCents: totalPaidCents,
              paymentMethod: Value(paymentMethod),
              referenceType: const Value('PURCHASE_TICKET'),
              referenceId: Value(id),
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

  /// Consulta tickets de compra filtrados por rango de fechas, clasificación y/o material.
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

  /// Cancela lógicamente un ticket pagado (`CANCELLED`) generando reversión en caja e inventario.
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
                  id: 'inv-can-pur-${item.id}',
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

      final refundCents = ticket.totalPaidCents > 0
          ? ticket.totalPaidCents
          : ticket.totalPayableCents;
      if (refundCents > 0) {
        await db.into(db.cashMovements).insert(
              CashMovementsCompanion.insert(
                id: 'cash-can-pur-$ticketId',
                folio: '${ticket.folio}-REV',
                cashRegisterId: 'cash-main',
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

  // ── 7. Cancelación Lógica de Compras Legadas (Compatibilidad) ──────────────

  Future<Set<int>> getCancelledLegacyPurchaseIds() async {
    final rows = await (db.select(db.purchaseTickets)
          ..where((t) => t.status.equals('CANCELLED')))
        .get();
    return rows
        .map((r) => int.tryParse(r.id.replaceFirst('legacy-', '')))
        .whereType<int>()
        .toSet();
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
              id: 'legacy-$legacyId',
              folio: folio,
              sellerId: const Value('sel-1'),
              purchaseDate: nowIso,
              subtotalCents: totalCents,
              totalPayableCents: totalCents,
              totalPaidCents: Value(totalCents),
              paymentMethod: 'CASH',
              status: 'CANCELLED',
              createdAt: nowIso,
              cancelledAt: Value(nowIso),
            ),
          );
    });
  }
}

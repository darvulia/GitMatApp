import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/backup/data/repositories/backup_repository.dart';
import '../../features/backup/domain/entities/backup_history_record.dart';
import '../../features/cash/data/repositories/cash_repository.dart';
import '../../features/cash/domain/entities/cash_register_models.dart';
import '../../features/catalogs/data/repositories/catalogs_repository.dart';
import '../../features/delivery/data/repositories/delivery_repository.dart';
import '../../features/delivery/domain/entities/delivery_cutoff.dart';
import '../../features/price_lists/data/repositories/price_lists_repository.dart';
import '../../features/purchases/data/repositories/purchase_tickets_repository.dart';
import 'app_database.dart';
import 'database_provider.dart';

export '../../features/price_lists/data/repositories/price_lists_repository.dart'
    show PriceListAggregate;
export '../../features/purchases/data/repositories/purchase_tickets_repository.dart'
    show PurchaseTicketAggregate, PurchaseTicketItemDraft;

/// Provider global del repositorio fachada MVP sobre Drift / SQLite local.
/// Para nuevos módulos, preferir los providers especializados por dominio
/// (`catalogsRepositoryProvider`, `priceListsRepositoryProvider`, `cashRepositoryProvider`,
/// `deliveryRepositoryProvider`, `backupRepositoryProvider`, `purchaseTicketsRepositoryProvider`).
final mvpRepositoryProvider = Provider<MvpDriftRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return MvpDriftRepository(db);
});

/// Fachada retrocompatible que delega en los 6 repositorios especializados por dominio.
class MvpDriftRepository {
  final AppDatabase db;
  final CatalogsRepository catalogs;
  final PriceListsRepository priceLists;
  final DeliveryRepository delivery;
  final CashRepository cash;
  final BackupRepository backup;
  final PurchaseTicketsRepository purchases;

  MvpDriftRepository(this.db)
      : catalogs = CatalogsRepository(db),
        priceLists = PriceListsRepository(db),
        delivery = DeliveryRepository(db),
        cash = CashRepository(db),
        backup = BackupRepository(db),
        purchases = PurchaseTicketsRepository(db);

  // ── 1. Catálogos ───────────────────────────────────────────────────────────

  Stream<List<Seller>> watchSellers() => catalogs.watchSellers();
  Future<List<Seller>> getSellers() => catalogs.getSellers();
  Future<void> upsertSeller({
    required String id,
    required String name,
    String? phone,
    String? notes,
    bool isActive = true,
  }) =>
      catalogs.upsertSeller(
        id: id,
        name: name,
        phone: phone,
        notes: notes,
        isActive: isActive,
      );
  Future<void> setSellerActive(String id, bool isActive) =>
      catalogs.setSellerActive(id, isActive);

  Stream<List<Buyer>> watchBuyers() => catalogs.watchBuyers();
  Future<List<Buyer>> getBuyers() => catalogs.getBuyers();
  Future<void> upsertBuyer({
    required String id,
    required String name,
    String? phone,
    String? notes,
    bool isActive = true,
  }) =>
      catalogs.upsertBuyer(
        id: id,
        name: name,
        phone: phone,
        notes: notes,
        isActive: isActive,
      );
  Future<void> setBuyerActive(String id, bool isActive) =>
      catalogs.setBuyerActive(id, isActive);

  Future<List<MaterialClassification>> getMaterialClassifications() =>
      catalogs.getMaterialClassifications();
  Future<List<CatalogMaterial>> getCatalogMaterials({
    String? classificationId,
    String? query,
  }) =>
      catalogs.getCatalogMaterials(
        classificationId: classificationId,
        query: query,
      );

  // ── 2. Listas de Precios ───────────────────────────────────────────────────

  Future<List<PriceListAggregate>> getPriceLists() =>
      priceLists.getPriceLists();
  Future<int> getActivePriceListsCount() =>
      priceLists.getActivePriceListsCount();
  Future<void> savePriceList({
    required String id,
    required String folio,
    required String name,
    String? description,
    String? clonedFromId,
    required bool isDefault,
    required bool isActive,
    required Map<String, int> pricesPerKgCents,
  }) =>
      priceLists.savePriceList(
        id: id,
        folio: folio,
        name: name,
        description: description,
        clonedFromId: clonedFromId,
        isDefault: isDefault,
        isActive: isActive,
        pricesPerKgCents: pricesPerKgCents,
      );
  Future<void> setDefaultPriceList(String id) =>
      priceLists.setDefaultPriceList(id);
  Future<void> setPriceListActive(String id, bool isActive) =>
      priceLists.setPriceListActive(id, isActive);

  // ── 3. Cortes de Entrega a Fundición ───────────────────────────────────────

  Future<List<DeliveryCutoffRecord>> getDeliveryCutoffs() =>
      delivery.getDeliveryCutoffs();
  Future<void> saveDeliveryCutoff(DeliveryCutoffRecord record) =>
      delivery.saveDeliveryCutoff(record);

  // ── 4. Caja Única y Cortes ─────────────────────────────────────────────────

  Future<int> getOpeningBalanceCents() => cash.getOpeningBalanceCents();
  Future<void> updateOpeningBalanceCents(int newCents) =>
      cash.updateOpeningBalanceCents(newCents);
  Future<List<CashMovementRecord>> getManualCashMovements() =>
      cash.getManualCashMovements();
  Future<void> insertCashMovement(CashMovementRecord record) =>
      cash.insertCashMovement(record);
  Future<List<CashCutRecord>> getCashCuts() => cash.getCashCuts();
  Future<void> insertCashCut(CashCutRecord cut) => cash.insertCashCut(cut);

  // ── 5. Respaldos Locales ───────────────────────────────────────────────────

  Future<List<BackupHistoryRecord>> getBackupHistory() =>
      backup.getBackupHistory();
  Future<void> insertBackupHistory(BackupHistoryRecord record) =>
      backup.insertBackupHistory(record);
  Future<void> deleteBackupHistory(String id) => backup.deleteBackupHistory(id);

  // ── 6. Compras Multi-Ítem, Historial y Exportaciones ───────────────────────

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
  }) =>
      purchases.createPurchaseTicketTransaction(
        id: id,
        folio: folio,
        sellerId: sellerId,
        sellerName: sellerName,
        priceListId: priceListId,
        purchaseDate: purchaseDate,
        items: items,
        totalPaidCentsOverride: totalPaidCentsOverride,
        paymentMethod: paymentMethod,
        paymentReference: paymentReference,
        notes: notes,
      );

  Future<List<PurchaseTicketAggregate>> getPurchaseTicketsFiltered({
    DateTime? startDate,
    DateTime? endDate,
    String? classificationId,
    String? materialId,
    bool includeCancelled = false,
  }) =>
      purchases.getPurchaseTicketsFiltered(
        startDate: startDate,
        endDate: endDate,
        classificationId: classificationId,
        materialId: materialId,
        includeCancelled: includeCancelled,
      );

  Future<void> cancelPurchaseTicket(String ticketId) =>
      purchases.cancelPurchaseTicket(ticketId);

  Future<void> insertReportExport(ReportExportsCompanion entry) =>
      purchases.insertReportExport(entry);
  Future<List<ReportExport>> getReportExports() => purchases.getReportExports();

  Future<Set<int>> getCancelledLegacyPurchaseIds() =>
      purchases.getCancelledLegacyPurchaseIds();
  Future<void> markLegacyPurchaseCancelled({
    required int legacyId,
    required String folio,
    required int totalCents,
  }) =>
      purchases.markLegacyPurchaseCancelled(
        legacyId: legacyId,
        folio: folio,
        totalCents: totalCents,
      );
}

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matapp/core/database/app_database.dart';
import 'package:matapp/core/database/mvp_repository.dart';
import 'package:matapp/features/cash/domain/entities/cash_register_models.dart';
import 'package:matapp/features/delivery/domain/entities/delivery_cutoff.dart';

void main() {
  late AppDatabase db;
  late MvpDriftRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = MvpDriftRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('MvpDriftRepository Transactional Tests (SQLite in-memory)', () {
    test('Inicializa catálogos, listas de precios, caja única y entregas semilla', () async {
      final sellers = await repo.getSellers();
      final buyers = await repo.getBuyers();
      final priceLists = await repo.getPriceLists();
      final openingCents = await repo.getOpeningBalanceCents();
      final cutoffs = await repo.getDeliveryCutoffs();

      expect(sellers.length, 3);
      expect(buyers.length, 2);
      expect(priceLists.length, 2);
      expect(priceLists.where((p) => p.list.isDefault).length, 1);
      expect(openingCents, 2000000);
      expect(cutoffs.length, 1);
    });

    test('Garantiza transaccionalmente una sola lista predeterminada al cambiar default', () async {
      await repo.setDefaultPriceList('pl-2');
      final lists = await repo.getPriceLists();
      final defaults = lists.where((l) => l.list.isDefault).toList();
      expect(defaults.length, 1);
      expect(defaults.first.list.id, 'pl-2');
    });

    test('Confirmar y cancelar corte de entrega genera movimientos DELIVERY_OUT y CANCELLATION_IN', () async {
      final now = DateTime(2026, 12, 11, 12, 0);
      final record = DeliveryCutoffRecord(
        id: 'ent-test-1',
        folio: 'ENT-20261211-0099',
        destinationName: 'Fundidora Test',
        deliveryDate: now,
        status: DeliveryCutoffStatus.confirmed,
        createdAt: now,
        confirmedAt: now,
        packages: [
          DeliveryPackageRecord(
            id: 'pkg-test-1',
            materialId: 'cobre',
            materialName: 'Cobre de 1ra',
            materialSymbol: 'Cu',
            packageType: DeliveryPackageType.bale,
            packageCount: 2,
            netWeightGrams: 500000,
            referencePricePerKgCents: 15000,
            createdAt: now,
          ),
        ],
      );

      await repo.saveDeliveryCutoff(record);
      final outMoves = await (db.select(db.inventoryMovements)
            ..where((t) => t.referenceId.equals('ent-test-1')))
          .get();
      expect(outMoves.length, 1);
      expect(outMoves.first.movementType, 'DELIVERY_OUT');
      expect(outMoves.first.quantityGrams, 500000);

      await repo.saveDeliveryCutoff(
        record.copyWith(status: DeliveryCutoffStatus.cancelled),
      );
      final allMoves = await (db.select(db.inventoryMovements)
            ..where((t) => t.referenceId.equals('ent-test-1')))
          .get();
      expect(allMoves.length, 2);
      expect(allMoves.last.movementType, 'CANCELLATION_IN');
    });

    test('Caja única valida amount_cents > 0 y guarda cortes CAJ-', () async {
      expect(
        () => repo.insertCashMovement(
          CashMovementRecord(
            id: 'mov-invalid',
            folio: 'MOV-099',
            direction: CashMovementDirection.outflow,
            amountCents: 0,
            paymentMethod: CashPaymentMethod.cash,
            category: 'Gasto',
            title: 'Inválido',
            createdAt: DateTime.now(),
          ),
        ),
        throwsArgumentError,
      );

      final cut = CashCutRecord(
        id: 'cut-1',
        folio: 'CAJ-20261211-0001',
        cutDate: DateTime(2026, 12, 11),
        openingBalanceCents: 2000000,
        totalInflowsCents: 1500000,
        totalOutflowsCents: 65000,
        expectedBalanceCents: 3435000,
        countedCashCents: 3435000,
        differenceCents: 0,
        createdAt: DateTime.now(),
      );
      await repo.insertCashCut(cut);
      final cuts = await repo.getCashCuts();
      expect(cuts.length, 1);
      expect(cuts.first.folio, 'CAJ-20261211-0001');
    });

    test('Catálogo soporta búsqueda por nombre/código y filtro por clasificación', () async {
      final classifications = await repo.getMaterialClassifications();
      expect(classifications.map((c) => c.name), containsAll(['No Ferrosos', 'Ferrosos', 'Aleaciones']));

      final byCode = await repo.getCatalogMaterials(query: 'CU-01');
      expect(byCode.length, 1);
      expect(byCode.first.id, 'cobre');
      expect(byCode.first.qualityLabel, 'Primera');
      expect(byCode.first.iconName, 'bolt');

      final alloys = await repo.getCatalogMaterials(classificationId: 'cls-alloys');
      expect(alloys.length, 1);
      expect(alloys.first.id, 'bronce');
    });

    test('Compra multi-ítem sin vendedor, con Total Pagado editable, filtra historial y revierte al cancelar', () async {
      final purchaseDate = DateTime(2026, 12, 9, 10, 30);
      await repo.createPurchaseTicketTransaction(
        id: 'pur-test-1',
        folio: 'CMP-20261209-0001',
        sellerId: null,
        sellerName: 'Carlos Méndez',
        priceListId: 'pl-1',
        purchaseDate: purchaseDate,
        totalPaidCentsOverride: 285000, // Difiere del total a pagar ($2,885.00 -> $2,850.00)
        notes: 'Cobre con ligera humedad',
        items: const [
          PurchaseTicketItemDraft(
            id: 'item-1',
            materialId: 'cobre',
            materialCode: 'CU-01',
            materialName: 'Cobre de 1ra',
            classificationId: 'cls-non-ferrous',
            classificationName: 'No Ferrosos',
            qualityLabel: 'Primera',
            grossWeightGrams: 15000,
            shrinkageType: 'FIXED',
            shrinkageWeightGrams: 500,
            netWeightGrams: 14500,
            pricePerKgCents: 14000,
            lineTotalCents: 203000,
          ),
          PurchaseTicketItemDraft(
            id: 'item-2',
            materialId: 'bronce',
            materialCode: 'BZ-01',
            materialName: 'Bronce Pesado',
            classificationId: 'cls-alloys',
            classificationName: 'Aleaciones',
            qualityLabel: 'Calidad A',
            grossWeightGrams: 10000,
            shrinkageType: 'FIXED',
            shrinkageWeightGrams: 1000,
            netWeightGrams: 9000,
            pricePerKgCents: 9500,
            lineTotalCents: 85500,
          ),
        ],
      );

      // Validar historial filtrado por rango y clasificación
      final filtered = await repo.getPurchaseTicketsFiltered(
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 10),
        classificationId: 'cls-non-ferrous',
      );
      expect(filtered.length, 1);
      expect(filtered.first.ticket.sellerId, isNull);
      expect(filtered.first.ticket.sellerName, 'Carlos Méndez');
      expect(filtered.first.ticket.totalPayableCents, 288500);
      expect(filtered.first.ticket.totalPaidCents, 285000);
      expect(filtered.first.ticket.totalNetWeightGrams, 23500);
      expect(filtered.first.items.length, 1);
      expect(filtered.first.items.first.materialId, 'cobre');

      // Validar egreso de caja por totalPaidCents e inventario PURCHASE_IN
      final cashOut = await (db.select(db.cashMovements)
            ..where((t) => t.referenceId.equals('pur-test-1')))
          .get();
      expect(cashOut.length, 1);
      expect(cashOut.first.direction, 'OUTFLOW');
      expect(cashOut.first.amountCents, 285000);

      final invIn = await (db.select(db.inventoryMovements)
            ..where((t) => t.referenceId.equals('pur-test-1')))
          .get();
      expect(invIn.length, 2);
      expect(invIn.every((m) => m.movementType == 'PURCHASE_IN'), isTrue);

      // Cancelación lógica revierte caja e inventario
      await repo.cancelPurchaseTicket('pur-test-1');
      final activeAfterCancel = await repo.getPurchaseTicketsFiltered();
      expect(activeAfterCancel, isEmpty);

      final cashAfterCancel = await (db.select(db.cashMovements)
            ..where((t) => t.referenceId.equals('pur-test-1')))
          .get();
      expect(cashAfterCancel.length, 2);
      expect(cashAfterCancel.last.direction, 'INFLOW');
      expect(cashAfterCancel.last.amountCents, 285000);

      final invAfterCancel = await (db.select(db.inventoryMovements)
            ..where((t) => t.referenceId.equals('pur-test-1')))
          .get();
      expect(invAfterCancel.length, 4);
      expect(
        invAfterCancel.where((m) => m.movementType == 'CANCELLATION_OUT').length,
        2,
      );
    });

    test('Registra historial de exportaciones PDF/Excel en report_exports', () async {
      await repo.insertReportExport(
        ReportExportsCompanion.insert(
          id: 'exp-1',
          format: 'PDF',
          periodType: 'RANGE',
          startDate: const Value('2026-12-01'),
          endDate: const Value('2026-12-09'),
          classificationFilter: const Value('Todas'),
          recordCount: const Value(3),
          totalSpentCents: const Value(93500),
          fileName: 'historial_compras_20261209.pdf',
          filePath: '/storage/emulated/0/Download/historial_compras_20261209.pdf',
          sharedVia: const Value('WHATSAPP'),
          createdAt: DateTime(2026, 12, 9, 18, 0).toIso8601String(),
        ),
      );
      final exports = await repo.getReportExports();
      expect(exports.length, 1);
      expect(exports.first.format, 'PDF');
      expect(exports.first.sharedVia, 'WHATSAPP');
      expect(exports.first.totalSpentCents, 93500);
    });
  });
}

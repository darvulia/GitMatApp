import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matapp/core/database/app_database.dart';
import 'package:matapp/core/database/mvp_repository.dart';
import 'package:matapp/core/utils/uuid_generator.dart';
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

  group('MvpDriftRepository Transactional Tests (SQLite in-memory, UUID v4)', () {
    test('Inicializa catálogos, listas de precios, caja única y entregas semilla con UUID v4', () async {
      final sellers = await repo.getSellers();
      final buyers = await repo.getBuyers();
      final priceLists = await repo.getPriceLists();
      final openingCents = await repo.getOpeningBalanceCents();
      final cutoffs = await repo.getDeliveryCutoffs();
      final classifications = await repo.getMaterialClassifications();
      final materials = await repo.getCatalogMaterials();

      expect(sellers.length, 3);
      expect(buyers.length, 2);
      expect(priceLists.length, 2);
      expect(priceLists.where((p) => p.list.isDefault).length, 1);
      expect(openingCents, 2000000);
      expect(cutoffs.length, 1);
      expect(classifications.length, 3);
      expect(materials.length, 4);

      // Todas las llaves primarias MVP deben ser UUID v4 válidos
      expect(sellers.every((s) => UuidGenerator.isValid(s.id)), isTrue);
      expect(buyers.every((b) => UuidGenerator.isValid(b.id)), isTrue);
      expect(priceLists.every((p) => UuidGenerator.isValid(p.list.id)), isTrue);
      expect(cutoffs.every((c) => UuidGenerator.isValid(c.id)), isTrue);
      expect(classifications.every((c) => UuidGenerator.isValid(c.id)), isTrue);
      expect(materials.every((m) => UuidGenerator.isValid(m.id)), isTrue);
    });

    test('Garantiza transaccionalmente una sola lista predeterminada al cambiar default', () async {
      final initialLists = await repo.getPriceLists();
      final secondList = initialLists.firstWhere((l) => !l.list.isDefault);

      await repo.setDefaultPriceList(secondList.list.id);
      final lists = await repo.getPriceLists();
      final defaults = lists.where((l) => l.list.isDefault).toList();
      expect(defaults.length, 1);
      expect(defaults.first.list.id, secondList.list.id);
    });

    test('Confirmar y cancelar corte de entrega genera movimientos DELIVERY_OUT y CANCELLATION_IN con UUID v4', () async {
      final cobre = (await repo.getCatalogMaterials(query: 'CU-01')).first;
      final now = DateTime(2026, 12, 11, 12, 0);
      final cutoffId = UuidGenerator.v4();
      final pkgId = UuidGenerator.v4();

      final record = DeliveryCutoffRecord(
        id: cutoffId,
        folio: 'ENT-20261211-0099',
        destinationName: 'Fundidora Test',
        deliveryDate: now,
        status: DeliveryCutoffStatus.confirmed,
        createdAt: now,
        confirmedAt: now,
        packages: [
          DeliveryPackageRecord(
            id: pkgId,
            materialId: cobre.id,
            materialName: cobre.name,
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
            ..where((t) => t.referenceId.equals(cutoffId)))
          .get();
      expect(outMoves.length, 1);
      expect(UuidGenerator.isValid(outMoves.first.id), isTrue);
      expect(outMoves.first.movementType, 'DELIVERY_OUT');
      expect(outMoves.first.quantityGrams, 500000);

      await repo.saveDeliveryCutoff(
        record.copyWith(status: DeliveryCutoffStatus.cancelled),
      );
      final allMoves = await (db.select(db.inventoryMovements)
            ..where((t) => t.referenceId.equals(cutoffId)))
          .get();
      expect(allMoves.length, 2);
      expect(UuidGenerator.isValid(allMoves.last.id), isTrue);
      expect(allMoves.last.movementType, 'CANCELLATION_IN');
    });

    test('Caja única valida amount_cents > 0 y guarda cortes CAJ- con UUID v4', () async {
      expect(
        () => repo.insertCashMovement(
          CashMovementRecord(
            id: UuidGenerator.v4(),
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
        id: UuidGenerator.v4(),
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
      expect(UuidGenerator.isValid(cuts.first.id), isTrue);
      expect(cuts.first.folio, 'CAJ-20261211-0001');
    });

    test('Alta de nuevo material crea UUID v4 único sin sobrescribir materiales existentes y sincroniza tarifas', () async {
      final classifications = await repo.getMaterialClassifications();
      final nonFerrous = classifications.firstWhere(
        (c) => c.name == 'No Ferrosos',
      );
      final alloys = classifications.firstWhere(
        (c) => c.name == 'Aleaciones',
      );

      final byCode = await repo.getCatalogMaterials(query: 'CU-01');
      expect(byCode.length, 1);
      expect(byCode.first.qualityLabel, 'Primera');
      expect(byCode.first.iconName, 'bolt');

      final alloysMats = await repo.getCatalogMaterials(
        classificationId: alloys.id,
      );
      expect(alloysMats.length, 1);
      expect(alloysMats.first.code, 'BZ-01');

      // Crear "Radiador L.C." NO debe sobrescribir "Cobre de 1ra" y guarda precio de venta independiente
      final newMatId = await repo.catalogs.upsertCatalogMaterial(
        classificationId: nonFerrous.id,
        code: 'RAD-01',
        name: 'Radiador L.C.',
        description: 'Radiador limpio de cobre y aluminio',
        qualityLabel: 'Primera',
        iconName: 'bolt',
        initialPricePerKgCents: 11500,
        salePricePerKgCents: 14250,
      );
      expect(UuidGenerator.isValid(newMatId), isTrue);

      final allMats = await repo.getCatalogMaterials();
      expect(allMats.length, 5);
      expect(allMats.any((m) => m.code == 'CU-01'), isTrue);
      final rad = allMats.firstWhere((m) => m.code == 'RAD-01');
      expect(rad.salePricePerKgCents, 14250);

      final lists = await repo.getPriceLists();
      for (final pl in lists) {
        expect(pl.pricesPerKgCents[newMatId], 11500);
      }
    });

    test('Compra multi-ítem sin vendedor, con Total Pagado editable, filtra historial y revierte al cancelar', () async {
      final cobre = (await repo.getCatalogMaterials(query: 'CU-01')).first;
      final bronce = (await repo.getCatalogMaterials(query: 'BZ-01')).first;
      final defaultList =
          (await repo.getPriceLists()).firstWhere((l) => l.list.isDefault);

      final ticketId = UuidGenerator.v4();
      final purchaseDate = DateTime(2026, 12, 9, 10, 30);

      await repo.createPurchaseTicketTransaction(
        id: ticketId,
        folio: 'CMP-20261209-0001',
        sellerId: null,
        sellerName: 'Carlos Méndez',
        priceListId: defaultList.list.id,
        purchaseDate: purchaseDate,
        totalPaidCentsOverride: 285000,
        notes: 'Cobre con ligera humedad',
        items: [
          PurchaseTicketItemDraft(
            id: UuidGenerator.v4(),
            materialId: cobre.id,
            materialCode: cobre.code,
            materialName: cobre.name,
            classificationId: cobre.classificationId,
            classificationName: 'No Ferrosos',
            qualityLabel: cobre.qualityLabel,
            grossWeightGrams: 15000,
            shrinkageType: 'FIXED',
            shrinkageWeightGrams: 500,
            netWeightGrams: 14500,
            pricePerKgCents: 14000,
            lineTotalCents: 203000,
          ),
          PurchaseTicketItemDraft(
            id: UuidGenerator.v4(),
            materialId: bronce.id,
            materialCode: bronce.code,
            materialName: bronce.name,
            classificationId: bronce.classificationId,
            classificationName: 'Aleaciones',
            qualityLabel: bronce.qualityLabel,
            grossWeightGrams: 10000,
            shrinkageType: 'FIXED',
            shrinkageWeightGrams: 1000,
            netWeightGrams: 9000,
            pricePerKgCents: 9500,
            lineTotalCents: 85500,
          ),
        ],
      );

      final filtered = await repo.getPurchaseTicketsFiltered(
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 10),
        classificationId: cobre.classificationId,
      );
      expect(filtered.length, 1);
      expect(UuidGenerator.isValid(filtered.first.ticket.id), isTrue);
      expect(filtered.first.ticket.sellerId, isNull);
      expect(filtered.first.ticket.sellerName, 'Carlos Méndez');
      expect(filtered.first.ticket.totalPayableCents, 288500);
      expect(filtered.first.ticket.totalPaidCents, 285000);
      expect(filtered.first.ticket.totalNetWeightGrams, 23500);
      expect(filtered.first.items.length, 1);
      expect(filtered.first.items.first.materialId, cobre.id);

      final cashOut = await (db.select(db.cashMovements)
            ..where((t) => t.referenceId.equals(ticketId)))
          .get();
      expect(cashOut.length, 1);
      expect(UuidGenerator.isValid(cashOut.first.id), isTrue);
      expect(cashOut.first.direction, 'OUTFLOW');
      expect(cashOut.first.amountCents, 285000);

      final invIn = await (db.select(db.inventoryMovements)
            ..where((t) => t.referenceId.equals(ticketId)))
          .get();
      expect(invIn.length, 2);
      expect(invIn.every((m) => UuidGenerator.isValid(m.id)), isTrue);
      expect(invIn.every((m) => m.movementType == 'PURCHASE_IN'), isTrue);

      await repo.cancelPurchaseTicket(ticketId);
      final activeAfterCancel = await repo.getPurchaseTicketsFiltered();
      expect(activeAfterCancel, isEmpty);

      final cashAfterCancel = await (db.select(db.cashMovements)
            ..where((t) => t.referenceId.equals(ticketId)))
          .get();
      expect(cashAfterCancel.length, 2);
      expect(cashAfterCancel.last.direction, 'INFLOW');
      expect(cashAfterCancel.last.amountCents, 285000);

      final invAfterCancel = await (db.select(db.inventoryMovements)
            ..where((t) => t.referenceId.equals(ticketId)))
          .get();
      expect(invAfterCancel.length, 4);
      expect(
        invAfterCancel.where((m) => m.movementType == 'CANCELLATION_OUT').length,
        2,
      );
    });

    test('Registra historial de exportaciones PDF/Excel en report_exports con UUID v4', () async {
      final exportId = UuidGenerator.v4();
      await repo.insertReportExport(
        ReportExportsCompanion.insert(
          id: exportId,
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
      expect(UuidGenerator.isValid(exports.first.id), isTrue);
      expect(exports.first.format, 'PDF');
      expect(exports.first.sharedVia, 'WHATSAPP');
      expect(exports.first.totalSpentCents, 93500);
    });
  });
}

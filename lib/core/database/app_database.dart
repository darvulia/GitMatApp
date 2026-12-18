import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../constants/app_constants.dart';
import '../utils/uuid_generator.dart';
import 'migrations/app_database_migrations.dart';
import 'tables/legacy/materials_table.dart';
import 'tables/legacy/purchases_table.dart';
import 'tables/legacy/waste_records_table.dart';
import 'tables/mvp_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    // Tablas originales v1
    MaterialsTable,
    PurchasesTable,
    WasteRecordsTable,
    // 17 Tablas oficiales MVP v1.1
    MaterialClassifications,
    CatalogMaterials,
    Sellers,
    Buyers,
    PriceLists,
    PriceListItems,
    PurchaseTickets,
    PurchaseTicketItems,
    InventoryMovements,
    CashRegister,
    CashMovementCategories,
    CashMovements,
    CashCuts,
    DeliveryCutoffs,
    DeliveryPackages,
    BackupHistory,
    ReportExports,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  @override
  int get schemaVersion => AppConstants.dbVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
        onCreate: (m) async {
          await m.createAll();
          await _seedInitialCatalogsAndState();
        },
        onUpgrade: (m, from, to) => AppDatabaseMigrations.onUpgrade(
          db: this,
          m: m,
          from: from,
          to: to,
          seedMvpTablesIfEmpty: _seedMvpTablesIfEmpty,
        ),
      );

  Future<void> _seedInitialCatalogsAndState() async {
    // Catálogo base legado (compatibilidad)
    await into(materialsTable).insert(
      MaterialsTableCompanion.insert(
        name: 'Acero Estructural / Chatarra',
        materialType: 'acero',
        defaultUnit: const Value('kg'),
        defaultPricePerUnit: const Value(6.0),
      ),
    );
    await into(materialsTable).insert(
      MaterialsTableCompanion.insert(
        name: 'Bronce Pieza / Viruta',
        materialType: 'bronce',
        defaultUnit: const Value('kg'),
        defaultPricePerUnit: const Value(90.0),
      ),
    );
    await into(materialsTable).insert(
      MaterialsTableCompanion.insert(
        name: 'Cobre de 1ra (Hilo limpio / Tubo)',
        materialType: 'cobre',
        defaultUnit: const Value('kg'),
        defaultPricePerUnit: const Value(150.0),
      ),
    );
    await into(materialsTable).insert(
      MaterialsTableCompanion.insert(
        name: 'Aluminio Perfil / Grueso',
        materialType: 'aluminio',
        defaultUnit: const Value('kg'),
        defaultPricePerUnit: const Value(30.0),
      ),
    );

    await _seedMvpTablesIfEmpty();
  }

  Future<void> _seedMvpTablesIfEmpty() async {
    final nowIso = DateTime.now().toIso8601String();

    // 1. Clasificaciones (UUID v4)
    var existingClassifications =
        await select(materialClassifications).get();
    if (existingClassifications.isEmpty) {
      await batch((b) {
        b.insertAll(materialClassifications, [
          MaterialClassificationsCompanion.insert(
            id: UuidGenerator.v4(),
            name: 'No Ferrosos',
            description: const Value('Cobre, Bronce, Aluminio'),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          MaterialClassificationsCompanion.insert(
            id: UuidGenerator.v4(),
            name: 'Ferrosos',
            description: const Value('Acero estructural y chatarra'),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          MaterialClassificationsCompanion.insert(
            id: UuidGenerator.v4(),
            name: 'Aleaciones',
            description: const Value('Bronce amarillo, latón y aleaciones'),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
        ]);
      });
      existingClassifications = await select(materialClassifications).get();
    }

    String findClassId(String name) {
      for (final c in existingClassifications) {
        if (c.name.toLowerCase() == name.toLowerCase()) return c.id;
      }
      return existingClassifications.first.id;
    }

    final nonFerrousId = findClassId('No Ferrosos');
    final ferrousId = findClassId('Ferrosos');
    final alloysId = findClassId('Aleaciones');

    // 2. Materiales del catálogo (UUID v4; código de negocio en `code`)
    var existingMats = await select(catalogMaterials).get();
    if (existingMats.isEmpty) {
      await batch((b) {
        b.insertAll(catalogMaterials, [
          CatalogMaterialsCompanion.insert(
            id: UuidGenerator.v4(),
            classificationId: nonFerrousId,
            code: const Value('CU-01'),
            name: 'Cobre de 1ra',
            description: const Value('Hilo limpio, tubo desnudo brillante'),
            qualityLabel: const Value('Primera'),
            iconName: const Value('bolt'),
            defaultShrinkagePct: const Value(0.0),
            salePricePerKgCents: const Value(17000),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          CatalogMaterialsCompanion.insert(
            id: UuidGenerator.v4(),
            classificationId: alloysId,
            code: const Value('BZ-01'),
            name: 'Bronce Pesado',
            description: const Value('Pieza sólida o viruta limpia'),
            qualityLabel: const Value('Calidad A'),
            iconName: const Value('hexagon'),
            defaultShrinkagePct: const Value(1.5),
            salePricePerKgCents: const Value(13000),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          CatalogMaterialsCompanion.insert(
            id: UuidGenerator.v4(),
            classificationId: nonFerrousId,
            code: const Value('AL-01'),
            name: 'Aluminio Perfil',
            description: const Value('Perfil, bote prensado y grueso'),
            qualityLabel: const Value('Limpio'),
            iconName: const Value('view_in_ar'),
            defaultShrinkagePct: const Value(2.0),
            salePricePerKgCents: const Value(5000),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          CatalogMaterialsCompanion.insert(
            id: UuidGenerator.v4(),
            classificationId: ferrousId,
            code: const Value('FE-01'),
            name: 'Acero Estructural',
            description: const Value('Chatarra pesada y acero mixto'),
            qualityLabel: const Value('Estándar'),
            iconName: const Value('precision_manufacturing'),
            defaultShrinkagePct: const Value(3.0),
            salePricePerKgCents: const Value(1200),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
        ]);
      });
      existingMats = await select(catalogMaterials).get();
    }

    String findMatIdByCode(String code) {
      for (final m in existingMats) {
        if ((m.code ?? '').toUpperCase() == code.toUpperCase()) return m.id;
      }
      return existingMats.first.id;
    }

    final cobreId = findMatIdByCode('CU-01');
    final bronceId = findMatIdByCode('BZ-01');
    final aluminioId = findMatIdByCode('AL-01');
    final aceroId = findMatIdByCode('FE-01');

    // 3. Vendedores (UUID v4)
    final existingSellers = await select(sellers).get();
    if (existingSellers.isEmpty) {
      await batch((b) {
        b.insertAll(sellers, [
          SellersCompanion.insert(
            id: UuidGenerator.v4(),
            name: 'Don Pepe - Chatarra',
            phone: const Value('81 1234 5678'),
            notes: const Value('Recolector frecuente de cobre y bronce'),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          SellersCompanion.insert(
            id: UuidGenerator.v4(),
            name: 'Taller Mecánico El Sol',
            phone: const Value('81 8765 4321'),
            notes: const Value('Aluminio perfil, bote y radiadores'),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          SellersCompanion.insert(
            id: UuidGenerator.v4(),
            name: 'Reciclados San Nicolás',
            phone: const Value('81 2233 4455'),
            notes: const Value('Acero estructural y chatarra mixta'),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
        ]);
      });
    }

    // 4. Compradores (UUID v4)
    var existingBuyers = await select(buyers).get();
    if (existingBuyers.isEmpty) {
      await batch((b) {
        b.insertAll(buyers, [
          BuyersCompanion.insert(
            id: UuidGenerator.v4(),
            name: 'Fundición Industrial del Norte',
            phone: const Value('81 9000 1100'),
            notes: const Value(
              'Destino principal de cobre y bronce en pacas/costales',
            ),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          BuyersCompanion.insert(
            id: UuidGenerator.v4(),
            name: 'Siderúrgica Metálica Central',
            phone: const Value('81 9000 2200'),
            notes: const Value(
              'Recepción de acero y aluminio limpio (0% merma)',
            ),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
        ]);
      });
      existingBuyers = await select(buyers).get();
    }

    // 5. Listas de precios y renglones (UUID v4)
    final existingLists = await select(priceLists).get();
    if (existingLists.isEmpty) {
      final pl1Id = UuidGenerator.v4();
      final pl2Id = UuidGenerator.v4();
      await batch((b) {
        b.insertAll(priceLists, [
          PriceListsCompanion.insert(
            id: pl1Id,
            folio: 'LST-0001',
            name: 'Lista General de Patio',
            description: const Value(
              'Tarifario base vigente para mostrador y recolectores',
            ),
            isDefault: const Value(true),
            isActive: const Value(true),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          PriceListsCompanion.insert(
            id: pl2Id,
            folio: 'LST-0002',
            name: 'Lista Mayoristas Limpio',
            description: const Value(
              'Tarifa preferencial para entregas limpias mayores a 200 kg',
            ),
            clonedFromId: Value(pl1Id),
            isDefault: const Value(false),
            isActive: const Value(true),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
        ]);
        b.insertAll(priceListItems, [
          PriceListItemsCompanion.insert(
            id: UuidGenerator.v4(),
            priceListId: pl1Id,
            materialId: cobreId,
            pricePerKgCents: 15000,
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          PriceListItemsCompanion.insert(
            id: UuidGenerator.v4(),
            priceListId: pl1Id,
            materialId: bronceId,
            pricePerKgCents: 9000,
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          PriceListItemsCompanion.insert(
            id: UuidGenerator.v4(),
            priceListId: pl1Id,
            materialId: aluminioId,
            pricePerKgCents: 3000,
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          PriceListItemsCompanion.insert(
            id: UuidGenerator.v4(),
            priceListId: pl1Id,
            materialId: aceroId,
            pricePerKgCents: 600,
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          PriceListItemsCompanion.insert(
            id: UuidGenerator.v4(),
            priceListId: pl2Id,
            materialId: cobreId,
            pricePerKgCents: 15800,
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          PriceListItemsCompanion.insert(
            id: UuidGenerator.v4(),
            priceListId: pl2Id,
            materialId: bronceId,
            pricePerKgCents: 9600,
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          PriceListItemsCompanion.insert(
            id: UuidGenerator.v4(),
            priceListId: pl2Id,
            materialId: aluminioId,
            pricePerKgCents: 3300,
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          PriceListItemsCompanion.insert(
            id: UuidGenerator.v4(),
            priceListId: pl2Id,
            materialId: aceroId,
            pricePerKgCents: 650,
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
        ]);
      });
    }

    // 6. Caja única, categorías y movimientos semilla (UUID v4)
    final existingRegister = await select(cashRegister).get();
    if (existingRegister.isEmpty) {
      final cashRegId = UuidGenerator.v4();
      final catReinforceId = UuidGenerator.v4();
      final catFuelId = UuidGenerator.v4();
      final catOpId = UuidGenerator.v4();

      await into(cashRegister).insert(
        CashRegisterCompanion.insert(
          id: cashRegId,
          openingBalanceCents: 2000000, // $20,000.00 MXN
          openedAt: nowIso,
          createdAt: nowIso,
        ),
      );
      await batch((b) {
        b.insertAll(cashMovementCategories, [
          CashMovementCategoriesCompanion.insert(
            id: catReinforceId,
            name: 'Remesa / Refuerzo',
            direction: 'INFLOW',
          ),
          CashMovementCategoriesCompanion.insert(
            id: catFuelId,
            name: 'Flete / Combustible',
            direction: 'OUTFLOW',
          ),
          CashMovementCategoriesCompanion.insert(
            id: catOpId,
            name: 'Gasto Operativo',
            direction: 'OUTFLOW',
          ),
        ]);
        final now = DateTime.now();
        b.insertAll(cashMovements, [
          CashMovementsCompanion.insert(
            id: UuidGenerator.v4(),
            folio: 'MOV-002',
            cashRegisterId: cashRegId,
            categoryId: Value(catReinforceId),
            direction: 'INFLOW',
            amountCents: 1500000,
            paymentMethod: const Value('CASH'),
            referenceType: const Value('MANUAL_INFLOW'),
            title: 'Inyección Liquidez - Fondo Operativo',
            description: 'Refuerzo de efectivo para compras del día',
            movementAt: DateTime(now.year, now.month, now.day, 9, 45)
                .toIso8601String(),
            createdAt: nowIso,
          ),
          CashMovementsCompanion.insert(
            id: UuidGenerator.v4(),
            folio: 'MOV-001',
            cashRegisterId: cashRegId,
            categoryId: Value(catFuelId),
            direction: 'OUTFLOW',
            amountCents: 65000,
            paymentMethod: const Value('CASH'),
            referenceType: const Value('MANUAL_EXPENSE'),
            title: 'Combustible Camioneta Flete',
            description: 'Vale de Combustible #042 • Recolección',
            movementAt: DateTime(now.year, now.month, now.day, 8, 50)
                .toIso8601String(),
            createdAt: nowIso,
          ),
        ]);
      });
    }

    // 7. Cortes de entrega y paquetes semilla (UUID v4)
    final existingCutoffs = await select(deliveryCutoffs).get();
    if (existingCutoffs.isEmpty) {
      final now = DateTime.now();
      final todayMorning = DateTime(now.year, now.month, now.day, 10, 15);
      final morningIso = todayMorning.toIso8601String();
      final folio =
          'ENT-${todayMorning.year}${todayMorning.month.toString().padLeft(2, '0')}${todayMorning.day.toString().padLeft(2, '0')}-0089';
      final cutoffId = UuidGenerator.v4();
      final firstBuyer =
          existingBuyers.isNotEmpty ? existingBuyers.first : null;

      await into(deliveryCutoffs).insert(
        DeliveryCutoffsCompanion.insert(
          id: cutoffId,
          folio: folio,
          buyerId: Value(firstBuyer?.id),
          buyerName: Value(firstBuyer?.name ?? 'Fundición Industrial del Norte'),
          destinationName: 'Fundidora Metales del Norte S.A.',
          deliveryDate: morningIso,
          status: 'CONFIRMED',
          notes: const Value('Rabón #04 • Operador Roberto Garza'),
          createdAt: morningIso,
          confirmedAt: Value(morningIso),
        ),
      );

      await batch((b) {
        b.insertAll(deliveryPackages, [
          DeliveryPackagesCompanion.insert(
            id: UuidGenerator.v4(),
            deliveryCutoffId: cutoffId,
            materialId: cobreId,
            materialName: 'Cobre de 1ra',
            materialSymbol: 'Cu',
            classificationLabel: const Value('Grado A 99.9%'),
            packageType: 'BALE',
            packageCount: const Value(3),
            netWeightGrams: 1850000,
            shrinkagePctBasisPoints: const Value(0),
            referencePricePerKgCents: const Value(17000),
            salePricePerKgCents: const Value(17000),
            notes: const Value('Brillante / Desnudo • sellados'),
            createdAt: morningIso,
          ),
          DeliveryPackagesCompanion.insert(
            id: UuidGenerator.v4(),
            deliveryCutoffId: cutoffId,
            materialId: aluminioId,
            materialName: 'Aluminio Perfil',
            materialSymbol: 'Al',
            classificationLabel: const Value('6063 T5'),
            packageType: 'BALE',
            packageCount: const Value(8),
            netWeightGrams: 2400000,
            shrinkagePctBasisPoints: const Value(0),
            referencePricePerKgCents: const Value(5000),
            salePricePerKgCents: const Value(5000),
            notes: const Value('Sin impurezas'),
            createdAt: morningIso,
          ),
        ]);
      });
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, AppConstants.dbName));
    return NativeDatabase.createInBackground(file);
  });
}

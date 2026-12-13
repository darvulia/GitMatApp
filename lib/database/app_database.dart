import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../core/constants/app_constants.dart';
import 'tables/materials_table.dart';
import 'tables/mvp_tables.dart';
import 'tables/purchases_table.dart';
import 'tables/waste_records_table.dart';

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
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(materialClassifications);
            await m.createTable(catalogMaterials);
            await m.createTable(sellers);
            await m.createTable(buyers);
            await m.createTable(priceLists);
            await m.createTable(priceListItems);
            await m.createTable(purchaseTickets);
            await m.createTable(purchaseTicketItems);
            await m.createTable(inventoryMovements);
            await m.createTable(cashRegister);
            await m.createTable(cashMovementCategories);
            await m.createTable(cashMovements);
            await m.createTable(cashCuts);
            await m.createTable(deliveryCutoffs);
            await m.createTable(deliveryPackages);
            await m.createTable(backupHistory);
            await m.createTable(reportExports);
            await _seedMvpTablesIfEmpty();
          } else if (from < 3) {
            await m.addColumn(catalogMaterials, catalogMaterials.qualityLabel);
            await m.addColumn(catalogMaterials, catalogMaterials.iconName);
            await m.alterTable(
              TableMigration(
                purchaseTickets,
                newColumns: [
                  purchaseTickets.sellerName,
                  purchaseTickets.totalPaidCents,
                  purchaseTickets.totalGrossWeightGrams,
                  purchaseTickets.totalShrinkageWeightGrams,
                  purchaseTickets.totalNetWeightGrams,
                ],
              ),
            );
            await m.addColumn(
              purchaseTicketItems,
              purchaseTicketItems.materialCode,
            );
            await m.addColumn(
              purchaseTicketItems,
              purchaseTicketItems.materialName,
            );
            await m.addColumn(
              purchaseTicketItems,
              purchaseTicketItems.classificationId,
            );
            await m.addColumn(
              purchaseTicketItems,
              purchaseTicketItems.classificationName,
            );
            await m.addColumn(
              purchaseTicketItems,
              purchaseTicketItems.qualityLabel,
            );
            await m.createTable(reportExports);
          }
        },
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

    final existingClassifications =
        await select(materialClassifications).get();
    if (existingClassifications.isEmpty) {
      await batch((b) {
        b.insertAll(materialClassifications, [
          MaterialClassificationsCompanion.insert(
            id: 'cls-non-ferrous',
            name: 'No Ferrosos',
            description: const Value('Cobre, Bronce, Aluminio'),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          MaterialClassificationsCompanion.insert(
            id: 'cls-ferrous',
            name: 'Ferrosos',
            description: const Value('Acero estructural y chatarra'),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          MaterialClassificationsCompanion.insert(
            id: 'cls-alloys',
            name: 'Aleaciones',
            description: const Value('Bronce amarillo, latón y aleaciones'),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
        ]);
      });
    }

    final existingMats = await select(catalogMaterials).get();
    if (existingMats.isEmpty) {
      await batch((b) {
        b.insertAll(catalogMaterials, [
          CatalogMaterialsCompanion.insert(
            id: 'cobre',
            classificationId: 'cls-non-ferrous',
            code: const Value('CU-01'),
            name: 'Cobre de 1ra',
            description: const Value('Hilo limpio, tubo desnudo brillante'),
            qualityLabel: const Value('Primera'),
            iconName: const Value('bolt'),
            defaultShrinkagePct: const Value(0.0),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          CatalogMaterialsCompanion.insert(
            id: 'bronce',
            classificationId: 'cls-alloys',
            code: const Value('BZ-01'),
            name: 'Bronce Pesado',
            description: const Value('Pieza sólida o viruta limpia'),
            qualityLabel: const Value('Calidad A'),
            iconName: const Value('hexagon'),
            defaultShrinkagePct: const Value(1.5),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          CatalogMaterialsCompanion.insert(
            id: 'aluminio',
            classificationId: 'cls-non-ferrous',
            code: const Value('AL-01'),
            name: 'Aluminio Perfil',
            description: const Value('Perfil, bote prensado y grueso'),
            qualityLabel: const Value('Limpio'),
            iconName: const Value('view_in_ar'),
            defaultShrinkagePct: const Value(2.0),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          CatalogMaterialsCompanion.insert(
            id: 'acero',
            classificationId: 'cls-ferrous',
            code: const Value('FE-01'),
            name: 'Acero Estructural',
            description: const Value('Chatarra pesada y acero mixto'),
            qualityLabel: const Value('Estándar'),
            iconName: const Value('precision_manufacturing'),
            defaultShrinkagePct: const Value(3.0),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
        ]);
      });
    }

    final existingSellers = await select(sellers).get();
    if (existingSellers.isEmpty) {
      await batch((b) {
        b.insertAll(sellers, [
          SellersCompanion.insert(
            id: 'sel-1',
            name: 'Don Pepe - Chatarra',
            phone: const Value('81 1234 5678'),
            notes: const Value('Recolector frecuente de cobre y bronce'),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          SellersCompanion.insert(
            id: 'sel-2',
            name: 'Taller Mecánico El Sol',
            phone: const Value('81 8765 4321'),
            notes: const Value('Aluminio perfil, bote y radiadores'),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          SellersCompanion.insert(
            id: 'sel-3',
            name: 'Reciclados San Nicolás',
            phone: const Value('81 2233 4455'),
            notes: const Value('Acero estructural y chatarra mixta'),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
        ]);
      });
    }

    final existingBuyers = await select(buyers).get();
    if (existingBuyers.isEmpty) {
      await batch((b) {
        b.insertAll(buyers, [
          BuyersCompanion.insert(
            id: 'buy-1',
            name: 'Fundición Industrial del Norte',
            phone: const Value('81 9000 1100'),
            notes: const Value(
              'Destino principal de cobre y bronce en pacas/costales',
            ),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          BuyersCompanion.insert(
            id: 'buy-2',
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
    }

    final existingLists = await select(priceLists).get();
    if (existingLists.isEmpty) {
      await batch((b) {
        b.insertAll(priceLists, [
          PriceListsCompanion.insert(
            id: 'pl-1',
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
            id: 'pl-2',
            folio: 'LST-0002',
            name: 'Lista Mayoristas Limpio',
            description: const Value(
              'Tarifa preferencial para entregas limpias mayores a 200 kg',
            ),
            clonedFromId: const Value('pl-1'),
            isDefault: const Value(false),
            isActive: const Value(true),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
        ]);
        b.insertAll(priceListItems, [
          PriceListItemsCompanion.insert(
            id: 'pli-1-cu',
            priceListId: 'pl-1',
            materialId: 'cobre',
            pricePerKgCents: 15000,
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          PriceListItemsCompanion.insert(
            id: 'pli-1-bz',
            priceListId: 'pl-1',
            materialId: 'bronce',
            pricePerKgCents: 9000,
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          PriceListItemsCompanion.insert(
            id: 'pli-1-al',
            priceListId: 'pl-1',
            materialId: 'aluminio',
            pricePerKgCents: 3000,
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          PriceListItemsCompanion.insert(
            id: 'pli-1-fe',
            priceListId: 'pl-1',
            materialId: 'acero',
            pricePerKgCents: 600,
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          PriceListItemsCompanion.insert(
            id: 'pli-2-cu',
            priceListId: 'pl-2',
            materialId: 'cobre',
            pricePerKgCents: 15800,
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          PriceListItemsCompanion.insert(
            id: 'pli-2-bz',
            priceListId: 'pl-2',
            materialId: 'bronce',
            pricePerKgCents: 9600,
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          PriceListItemsCompanion.insert(
            id: 'pli-2-al',
            priceListId: 'pl-2',
            materialId: 'aluminio',
            pricePerKgCents: 3300,
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          PriceListItemsCompanion.insert(
            id: 'pli-2-fe',
            priceListId: 'pl-2',
            materialId: 'acero',
            pricePerKgCents: 650,
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
        ]);
      });
    }

    final existingRegister = await select(cashRegister).get();
    if (existingRegister.isEmpty) {
      await into(cashRegister).insert(
        CashRegisterCompanion.insert(
          id: 'cash-main',
          openingBalanceCents: 2000000, // $20,000.00 MXN
          openedAt: nowIso,
          createdAt: nowIso,
        ),
      );
      await batch((b) {
        b.insertAll(cashMovementCategories, [
          CashMovementCategoriesCompanion.insert(
            id: 'cat-inflow-reinforce',
            name: 'Remesa / Refuerzo',
            direction: 'INFLOW',
          ),
          CashMovementCategoriesCompanion.insert(
            id: 'cat-outflow-fuel',
            name: 'Flete / Combustible',
            direction: 'OUTFLOW',
          ),
          CashMovementCategoriesCompanion.insert(
            id: 'cat-outflow-op',
            name: 'Gasto Operativo',
            direction: 'OUTFLOW',
          ),
        ]);
        final now = DateTime.now();
        b.insertAll(cashMovements, [
          CashMovementsCompanion.insert(
            id: 'mov-seed-inflow',
            folio: 'MOV-002',
            cashRegisterId: 'cash-main',
            categoryId: const Value('cat-inflow-reinforce'),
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
            id: 'mov-seed-expense',
            folio: 'MOV-001',
            cashRegisterId: 'cash-main',
            categoryId: const Value('cat-outflow-fuel'),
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

    final existingCutoffs = await select(deliveryCutoffs).get();
    if (existingCutoffs.isEmpty) {
      final now = DateTime.now();
      final todayMorning = DateTime(now.year, now.month, now.day, 10, 15);
      final morningIso = todayMorning.toIso8601String();
      final folio =
          'ENT-${todayMorning.year}${todayMorning.month.toString().padLeft(2, '0')}${todayMorning.day.toString().padLeft(2, '0')}-0089';

      await into(deliveryCutoffs).insert(
        DeliveryCutoffsCompanion.insert(
          id: 'ent-seed-89',
          folio: folio,
          buyerId: const Value('buy-1'),
          buyerName: const Value('Fundición Industrial del Norte'),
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
            id: 'pkg-seed-1',
            deliveryCutoffId: 'ent-seed-89',
            materialId: 'cobre',
            materialName: 'Cobre de 1ra',
            materialSymbol: 'Cu',
            classificationLabel: const Value('Grado A 99.9%'),
            packageType: 'BALE',
            packageCount: const Value(3),
            netWeightGrams: 1850000,
            shrinkagePctBasisPoints: const Value(0),
            referencePricePerKgCents: const Value(17000),
            notes: const Value('Brillante / Desnudo • sellados'),
            createdAt: morningIso,
          ),
          DeliveryPackagesCompanion.insert(
            id: 'pkg-seed-2',
            deliveryCutoffId: 'ent-seed-89',
            materialId: 'aluminio',
            materialName: 'Aluminio Perfil',
            materialSymbol: 'Al',
            classificationLabel: const Value('6063 T5'),
            packageType: 'BALE',
            packageCount: const Value(8),
            netWeightGrams: 2400000,
            shrinkagePctBasisPoints: const Value(0),
            referencePricePerKgCents: const Value(5000),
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

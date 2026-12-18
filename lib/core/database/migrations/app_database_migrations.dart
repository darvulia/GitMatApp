import 'package:drift/drift.dart';

import '../../utils/uuid_generator.dart';
import '../app_database.dart';

/// Estrategias de migración incremental del esquema local SQLite/Drift.
class AppDatabaseMigrations {
  AppDatabaseMigrations._();

  static Future<void> onUpgrade({
    required AppDatabase db,
    required Migrator m,
    required int from,
    required int to,
    required Future<void> Function() seedMvpTablesIfEmpty,
  }) async {
    if (from < 2) {
      await m.createTable(db.materialClassifications);
      await m.createTable(db.catalogMaterials);
      await m.createTable(db.sellers);
      await m.createTable(db.buyers);
      await m.createTable(db.priceLists);
      await m.createTable(db.priceListItems);
      await m.createTable(db.purchaseTickets);
      await m.createTable(db.purchaseTicketItems);
      await m.createTable(db.inventoryMovements);
      await m.createTable(db.cashRegister);
      await m.createTable(db.cashMovementCategories);
      await m.createTable(db.cashMovements);
      await m.createTable(db.cashCuts);
      await m.createTable(db.deliveryCutoffs);
      await m.createTable(db.deliveryPackages);
      await m.createTable(db.backupHistory);
      await m.createTable(db.reportExports);
      await seedMvpTablesIfEmpty();
      return;
    }

    if (from < 3) {
      await m.addColumn(db.catalogMaterials, db.catalogMaterials.qualityLabel);
      await m.addColumn(db.catalogMaterials, db.catalogMaterials.iconName);
      await m.alterTable(
        TableMigration(
          db.purchaseTickets,
          newColumns: [
            db.purchaseTickets.sellerName,
            db.purchaseTickets.totalPaidCents,
            db.purchaseTickets.totalGrossWeightGrams,
            db.purchaseTickets.totalShrinkageWeightGrams,
            db.purchaseTickets.totalNetWeightGrams,
          ],
        ),
      );
      await m.addColumn(
        db.purchaseTicketItems,
        db.purchaseTicketItems.materialCode,
      );
      await m.addColumn(
        db.purchaseTicketItems,
        db.purchaseTicketItems.materialName,
      );
      await m.addColumn(
        db.purchaseTicketItems,
        db.purchaseTicketItems.classificationId,
      );
      await m.addColumn(
        db.purchaseTicketItems,
        db.purchaseTicketItems.classificationName,
      );
      await m.addColumn(
        db.purchaseTicketItems,
        db.purchaseTicketItems.qualityLabel,
      );
      await m.createTable(db.reportExports);
    }

    if (from < 4) {
      await _migrateAllMvpPrimaryKeysToUuidV4(db);
    }

    if (from < 5) {
      await m.addColumn(
        db.catalogMaterials,
        db.catalogMaterials.salePricePerKgCents,
      );
      await m.addColumn(
        db.deliveryPackages,
        db.deliveryPackages.salePricePerKgCents,
      );
      await db.customStatement(
        'UPDATE delivery_packages SET sale_price_per_kg_cents = reference_price_per_kg_cents WHERE sale_price_per_kg_cents = 0',
      );
      // Backfill de precios de venta iniciales sugeridos en materiales base si siguen en 0
      await db.customStatement(
        "UPDATE materials SET sale_price_per_kg_cents = 17000 WHERE UPPER(code) = 'CU-01' AND sale_price_per_kg_cents = 0",
      );
      await db.customStatement(
        "UPDATE materials SET sale_price_per_kg_cents = 13000 WHERE UPPER(code) = 'BZ-01' AND sale_price_per_kg_cents = 0",
      );
      await db.customStatement(
        "UPDATE materials SET sale_price_per_kg_cents = 5000 WHERE UPPER(code) = 'AL-01' AND sale_price_per_kg_cents = 0",
      );
      await db.customStatement(
        "UPDATE materials SET sale_price_per_kg_cents = 1200 WHERE UPPER(code) = 'FE-01' AND sale_price_per_kg_cents = 0",
      );
    }
  }

  /// Convierte de forma segura e íntegra todas las llaves primarias y foráneas
  /// de las 17 tablas oficiales del MVP que no tengan formato UUID v4,
  /// dejando intactas las 3 tablas legadas (`materials_table`, `purchases_table`, `waste_records_table`).
  /// También sincroniza materiales faltantes desde `materials_table` hacia `materials` + `price_list_items`.
  static Future<void> _migrateAllMvpPrimaryKeysToUuidV4(AppDatabase db) async {
    final nowIso = DateTime.now().toIso8601String();

    await db.customStatement('PRAGMA foreign_keys = OFF');
    try {
      // 1. Construir mapa global old_id -> new_uuid_v4 para las 17 tablas MVP
      const mvpTables = <String>[
        'material_classifications',
        'materials',
        'sellers',
        'buyers',
        'price_lists',
        'price_list_items',
        'purchase_tickets',
        'purchase_ticket_items',
        'inventory_movements',
        'cash_register',
        'cash_movement_categories',
        'cash_movements',
        'cash_cuts',
        'delivery_cutoffs',
        'delivery_packages',
        'backup_history',
        'report_exports',
      ];

      final idMapByTable = <String, Map<String, String>>{};
      final globalIdMap = <String, String>{};

      for (final table in mvpTables) {
        final rows = await db.customSelect('SELECT id FROM "$table"').get();
        final map = <String, String>{};
        for (final row in rows) {
          final oldId = row.read<String>('id');
          if (!UuidGenerator.isValid(oldId)) {
            final newUuid = UuidGenerator.v4();
            map[oldId] = newUuid;
            globalIdMap[oldId] = newUuid;
          }
        }
        idMapByTable[table] = map;
      }

      Future<void> updateColumn(
        String table,
        String column,
        Map<String, String> mapping,
      ) async {
        for (final entry in mapping.entries) {
          await db.customStatement(
            'UPDATE "$table" SET "$column" = ? WHERE "$column" = ?',
            [entry.value, entry.key],
          );
        }
      }

      // 2. Actualizar todas las PKs
      for (final table in mvpTables) {
        final map = idMapByTable[table] ?? const {};
        if (map.isNotEmpty) {
          await updateColumn(table, 'id', map);
        }
      }

      // 3. Actualizar todas las FKs y referencias polimórficas
      await updateColumn(
        'materials',
        'classification_id',
        idMapByTable['material_classifications'] ?? const {},
      );
      await updateColumn(
        'price_lists',
        'cloned_from_id',
        idMapByTable['price_lists'] ?? const {},
      );
      await updateColumn(
        'price_list_items',
        'price_list_id',
        idMapByTable['price_lists'] ?? const {},
      );
      await updateColumn(
        'price_list_items',
        'material_id',
        idMapByTable['materials'] ?? const {},
      );
      await updateColumn(
        'purchase_tickets',
        'seller_id',
        idMapByTable['sellers'] ?? const {},
      );
      await updateColumn(
        'purchase_tickets',
        'price_list_id',
        idMapByTable['price_lists'] ?? const {},
      );
      await updateColumn(
        'purchase_ticket_items',
        'purchase_ticket_id',
        idMapByTable['purchase_tickets'] ?? const {},
      );
      await updateColumn(
        'purchase_ticket_items',
        'material_id',
        idMapByTable['materials'] ?? const {},
      );
      await updateColumn(
        'purchase_ticket_items',
        'classification_id',
        idMapByTable['material_classifications'] ?? const {},
      );
      await updateColumn(
        'inventory_movements',
        'material_id',
        idMapByTable['materials'] ?? const {},
      );
      await updateColumn(
        'inventory_movements',
        'reference_id',
        globalIdMap,
      );
      await updateColumn(
        'cash_movements',
        'cash_register_id',
        idMapByTable['cash_register'] ?? const {},
      );
      await updateColumn(
        'cash_movements',
        'category_id',
        idMapByTable['cash_movement_categories'] ?? const {},
      );
      await updateColumn(
        'cash_movements',
        'reference_id',
        globalIdMap,
      );
      await updateColumn(
        'cash_cuts',
        'cash_register_id',
        idMapByTable['cash_register'] ?? const {},
      );
      await updateColumn(
        'delivery_cutoffs',
        'buyer_id',
        idMapByTable['buyers'] ?? const {},
      );
      await updateColumn(
        'delivery_packages',
        'delivery_cutoff_id',
        idMapByTable['delivery_cutoffs'] ?? const {},
      );
      await updateColumn(
        'delivery_packages',
        'material_id',
        idMapByTable['materials'] ?? const {},
      );

      // 4. Asegurar clasificación 'Aleaciones' y sincronizar materiales desde tabla legada
      final existingClasses = await db
          .customSelect('SELECT id, name FROM material_classifications')
          .get();
      String? nonFerrousId;
      String? ferrousId;
      String? alloysId;
      for (final c in existingClasses) {
        final name = c.read<String>('name').toLowerCase();
        final cid = c.read<String>('id');
        if (name == 'no ferrosos') nonFerrousId = cid;
        if (name == 'ferrosos') ferrousId = cid;
        if (name == 'aleaciones') alloysId = cid;
      }
      if (alloysId == null) {
        alloysId = UuidGenerator.v4();
        await db.customStatement(
          '''
          INSERT INTO material_classifications
            (id, name, description, is_active, created_at, updated_at)
          VALUES (?, 'Aleaciones', 'Bronce amarillo, latón y aleaciones', 1, ?, ?)
          ''',
          [alloysId, nowIso, nowIso],
        );
      }
      nonFerrousId ??= alloysId;
      ferrousId ??= alloysId;

      // Sincronizar cualquier fila en `materials_table` (legada) que falte en `materials`
      // (por ejemplo, si un alta nueva pisó a 'Cobre de 1ra' en v3).
      final legacyMats = await db
          .customSelect(
            'SELECT id, name, material_type, default_price_per_unit, is_active FROM materials_table',
          )
          .get();
      final currentMats = await db
          .customSelect('SELECT id, name, code FROM materials')
          .get();
      final existingNames = currentMats
          .map((r) => r.read<String>('name').trim().toLowerCase())
          .toSet();
      final existingCodes = currentMats
          .map((r) => (r.readNullable<String>('code') ?? '').trim().toUpperCase())
          .where((c) => c.isNotEmpty)
          .toSet();

      final activePriceLists = await db
          .customSelect('SELECT id FROM price_lists WHERE is_active = 1')
          .get();

      for (final legacy in legacyMats) {
        final legacyName = legacy.read<String>('name').trim();
        final legacyType = legacy.read<String>('material_type').toLowerCase();
        final priceCents =
            (legacy.read<double>('default_price_per_unit') * 100).round();
        final isActive = legacy.read<int>('is_active');

        // Verificar si ya existe un material equivalente en `materials`
        final alreadyPresent = existingNames.any((n) {
          if (n == legacyName.toLowerCase()) return true;
          if (legacyName.toLowerCase().contains('acero') &&
              n.contains('acero')) {
            return true;
          }
          if (legacyName.toLowerCase().contains('bronce') &&
              n.contains('bronce')) {
            return true;
          }
          if (legacyName.toLowerCase().contains('aluminio') &&
              n.contains('aluminio')) {
            return true;
          }
          if (legacyName.toLowerCase().contains('cobre') &&
              n.contains('cobre')) {
            return true;
          }
          return false;
        });

        if (!alreadyPresent) {
          final newMatId = UuidGenerator.v4();
          final classId = legacyType == 'acero'
              ? ferrousId
              : legacyType == 'bronce'
                  ? alloysId
                  : nonFerrousId;
          final icon = switch (legacyType) {
            'cobre' => 'bolt',
            'bronce' => 'hexagon',
            'aluminio' => 'view_in_ar',
            'acero' => 'precision_manufacturing',
            _ => 'category',
          };
          String code = legacyType == 'cobre' && !existingCodes.contains('CU-01')
              ? 'CU-01'
              : 'MAT-${legacy.read<int>('id').toString().padLeft(2, '0')}';
          if (existingCodes.contains(code)) {
            code = 'MAT-${newMatId.substring(0, 6).toUpperCase()}';
          }
          existingCodes.add(code);
          existingNames.add(legacyName.toLowerCase());

          await db.customStatement(
            '''
            INSERT INTO materials
              (id, classification_id, code, name, description, quality_label, icon_name, default_shrinkage_pct, is_active, created_at, updated_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, 0.0, ?, ?, ?)
            ''',
            [
              newMatId,
              classId,
              code,
              legacyName,
              'Material sincronizado del catálogo',
              legacyType == 'cobre' ? 'Primera' : 'Estándar',
              icon,
              isActive,
              nowIso,
              nowIso,
            ],
          );

          for (final pl in activePriceLists) {
            await db.customStatement(
              '''
              INSERT OR IGNORE INTO price_list_items
                (id, price_list_id, material_id, price_per_kg_cents, created_at, updated_at)
              VALUES (?, ?, ?, ?, ?, ?)
              ''',
              [
                UuidGenerator.v4(),
                pl.read<String>('id'),
                newMatId,
                priceCents > 0 ? priceCents : 1000,
                nowIso,
                nowIso,
              ],
            );
          }
        }
      }
    } finally {
      await db.customStatement('PRAGMA foreign_keys = ON');
    }

    // 5. Verificar integridad referencial estricta tras la migración
    final fkIssues = await db.customSelect('PRAGMA foreign_key_check;').get();
    if (fkIssues.isNotEmpty) {
      throw StateError(
        'Error de integridad referencial tras migración UUID v4: ${fkIssues.length} violaciones.',
      );
    }
  }
}

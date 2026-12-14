import 'package:drift/drift.dart';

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
    } else if (from < 3) {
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

      // Backfill de datos semilla v1.1 (Aleaciones + etiquetas/íconos de catálogo)
      final nowIso = DateTime.now().toIso8601String();
      await db.customStatement(
        '''
        INSERT OR IGNORE INTO material_classifications
          (id, name, description, is_active, created_at, updated_at)
        VALUES
          ('cls-alloys', 'Aleaciones', 'Bronce amarillo, latón y aleaciones', 1, ?, ?)
        ''',
        [nowIso, nowIso],
      );
      await db.customStatement(
        "UPDATE materials SET quality_label = COALESCE(quality_label, 'Primera'), icon_name = COALESCE(icon_name, 'bolt') WHERE id = 'cobre'",
      );
      await db.customStatement(
        "UPDATE materials SET classification_id = 'cls-alloys', quality_label = COALESCE(quality_label, 'Calidad A'), icon_name = COALESCE(icon_name, 'hexagon') WHERE id = 'bronce'",
      );
      await db.customStatement(
        "UPDATE materials SET quality_label = COALESCE(quality_label, 'Limpio'), icon_name = COALESCE(icon_name, 'view_in_ar') WHERE id = 'aluminio'",
      );
      await db.customStatement(
        "UPDATE materials SET quality_label = COALESCE(quality_label, 'Estándar'), icon_name = COALESCE(icon_name, 'precision_manufacturing') WHERE id = 'acero'",
      );
    }
  }
}

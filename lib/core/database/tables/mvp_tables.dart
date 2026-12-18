import 'package:drift/drift.dart';

/// 1. Clasificaciones de materiales (`material_classifications` MVP v1.0)
class MaterialClassifications extends Table {
  @override
  String get tableName => 'material_classifications';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 2. Catálogo de materiales (`materials` MVP v1.1)
class CatalogMaterials extends Table {
  @override
  String get tableName => 'materials';

  TextColumn get id => text()();
  TextColumn get classificationId =>
      text().references(MaterialClassifications, #id)();
  TextColumn get code => text().nullable().unique()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get qualityLabel => text().nullable()();
  TextColumn get iconName => text().nullable()();
  RealColumn get defaultShrinkagePct =>
      real().withDefault(const Constant(0.0))();
  IntColumn get salePricePerKgCents =>
      integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 3. Catálogo de vendedores (`sellers` MVP v1.0)
class Sellers extends Table {
  @override
  String get tableName => 'sellers';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 4. Catálogo de compradores (`buyers` MVP v1.0)
class Buyers extends Table {
  @override
  String get tableName => 'buyers';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 5. Listas de precios (`price_lists` MVP v1.0)
class PriceLists extends Table {
  @override
  String get tableName => 'price_lists';

  TextColumn get id => text()();
  TextColumn get folio => text().unique()(); // LST-####
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get clonedFromId =>
      text().nullable().references(PriceLists, #id)();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 6. Renglones de listas de precios (`price_list_items` MVP v1.0)
class PriceListItems extends Table {
  @override
  String get tableName => 'price_list_items';

  TextColumn get id => text()();
  TextColumn get priceListId => text().references(PriceLists, #id)();
  TextColumn get materialId => text().references(CatalogMaterials, #id)();
  IntColumn get pricePerKgCents => integer()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {priceListId, materialId},
      ];
}

/// 7. Tickets de compra (`purchase_tickets` MVP v1.1)
class PurchaseTickets extends Table {
  @override
  String get tableName => 'purchase_tickets';

  TextColumn get id => text()();
  TextColumn get folio => text().unique()(); // CMP-YYYYMMDD-####
  TextColumn get sellerId => text().nullable().references(Sellers, #id)();
  TextColumn get sellerName => text().nullable()();
  TextColumn get priceListId =>
      text().nullable().references(PriceLists, #id)();
  TextColumn get purchaseDate => text()();
  IntColumn get subtotalCents => integer()();
  IntColumn get totalPayableCents => integer()();
  IntColumn get totalPaidCents => integer().withDefault(const Constant(0))();
  IntColumn get totalGrossWeightGrams =>
      integer().withDefault(const Constant(0))();
  IntColumn get totalShrinkageWeightGrams =>
      integer().withDefault(const Constant(0))();
  IntColumn get totalNetWeightGrams =>
      integer().withDefault(const Constant(0))();
  TextColumn get paymentMethod => text()(); // CASH | SPEI_TRANSFER
  TextColumn get paymentReference => text().nullable()();
  TextColumn get status => text()(); // DRAFT | PAID | CANCELLED
  TextColumn get notes => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get paidAt => text().nullable()();
  TextColumn get cancelledAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 8. Detalle de tickets de compra (`purchase_ticket_items` MVP v1.1)
class PurchaseTicketItems extends Table {
  @override
  String get tableName => 'purchase_ticket_items';

  TextColumn get id => text()();
  TextColumn get purchaseTicketId =>
      text().references(PurchaseTickets, #id)();
  TextColumn get materialId => text().references(CatalogMaterials, #id)();
  TextColumn get materialCode => text().nullable()();
  TextColumn get materialName => text().withDefault(const Constant(''))();
  TextColumn get classificationId => text().nullable()();
  TextColumn get classificationName => text().nullable()();
  TextColumn get qualityLabel => text().nullable()();
  IntColumn get grossWeightGrams => integer()();
  IntColumn get tareWeightGrams => integer().withDefault(const Constant(0))();
  TextColumn get shrinkageType => text()(); // PERCENT | FIXED
  IntColumn get shrinkagePctBasisPoints => integer().nullable()();
  IntColumn get shrinkageWeightGrams =>
      integer().withDefault(const Constant(0))();
  IntColumn get netWeightGrams => integer()();
  IntColumn get pricePerKgCents => integer()();
  IntColumn get lineTotalCents => integer()();
  TextColumn get qualityNotes => text().nullable()();
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 9. Movimientos de inventario (`inventory_movements` MVP v1.0)
class InventoryMovements extends Table {
  @override
  String get tableName => 'inventory_movements';

  TextColumn get id => text()();
  TextColumn get materialId => text().references(CatalogMaterials, #id)();
  TextColumn get movementType =>
      text()(); // PURCHASE_IN | DELIVERY_OUT | ADJUSTMENT_IN | ADJUSTMENT_OUT | CANCELLATION_IN | CANCELLATION_OUT
  IntColumn get quantityGrams => integer()();
  TextColumn get referenceType => text()();
  TextColumn get referenceId => text()();
  TextColumn get notes => text().nullable()();
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 10. Caja única (`cash_register` MVP v1.0)
class CashRegister extends Table {
  @override
  String get tableName => 'cash_register';

  TextColumn get id => text()();
  IntColumn get openingBalanceCents => integer()();
  TextColumn get openedAt => text()();
  BoolColumn get isOpen => boolean().withDefault(const Constant(true))();
  TextColumn get closedAt => text().nullable()();
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 11. Categorías de movimientos de caja (`cash_movement_categories` MVP v1.0)
class CashMovementCategories extends Table {
  @override
  String get tableName => 'cash_movement_categories';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get direction => text()(); // INFLOW | OUTFLOW
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// 12. Movimientos de caja única (`cash_movements` MVP v1.0)
class CashMovements extends Table {
  @override
  String get tableName => 'cash_movements';

  TextColumn get id => text()();
  TextColumn get folio => text()();
  TextColumn get cashRegisterId => text().references(CashRegister, #id)();
  TextColumn get categoryId =>
      text().nullable().references(CashMovementCategories, #id)();
  TextColumn get direction => text()(); // INFLOW | OUTFLOW
  IntColumn get amountCents => integer()();
  TextColumn get paymentMethod => text().nullable()(); // CASH | SPEI_TRANSFER
  TextColumn get referenceType => text().nullable()();
  TextColumn get referenceId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get movementAt => text()();
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 13. Cortes de caja (`cash_cuts` MVP v1.0)
class CashCuts extends Table {
  @override
  String get tableName => 'cash_cuts';

  TextColumn get id => text()();
  TextColumn get folio => text().unique()(); // CAJ-YYYYMMDD-####
  TextColumn get cashRegisterId => text().references(CashRegister, #id)();
  TextColumn get cutDate => text()();
  IntColumn get openingBalanceCents => integer()();
  IntColumn get totalInflowsCents => integer()();
  IntColumn get totalOutflowsCents => integer()();
  IntColumn get expectedBalanceCents => integer()();
  IntColumn get countedCashCents => integer().nullable()();
  IntColumn get differenceCents => integer().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 14. Cortes de entrega a fundición (`delivery_cutoffs` MVP v1.0)
class DeliveryCutoffs extends Table {
  @override
  String get tableName => 'delivery_cutoffs';

  TextColumn get id => text()();
  TextColumn get folio => text().unique()(); // ENT-YYYYMMDD-####
  TextColumn get buyerId => text().nullable().references(Buyers, #id)();
  TextColumn get buyerName => text().nullable()();
  TextColumn get destinationName => text()();
  TextColumn get deliveryDate => text()();
  TextColumn get status => text()(); // DRAFT | CONFIRMED | CANCELLED
  TextColumn get notes => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get confirmedAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 15. Paquetes de cortes de entrega (`delivery_packages` MVP v1.0)
class DeliveryPackages extends Table {
  @override
  String get tableName => 'delivery_packages';

  TextColumn get id => text()();
  TextColumn get deliveryCutoffId =>
      text().references(DeliveryCutoffs, #id)();
  TextColumn get materialId => text().references(CatalogMaterials, #id)();
  TextColumn get materialName => text()();
  TextColumn get materialSymbol => text()();
  TextColumn get classificationLabel =>
      text().withDefault(const Constant('Limpio'))();
  TextColumn get packageType => text()(); // SACK | BALE | DRUM | CUBE
  IntColumn get packageCount => integer().withDefault(const Constant(1))();
  IntColumn get netWeightGrams => integer()();
  IntColumn get shrinkagePctBasisPoints =>
      integer().withDefault(const Constant(0))();
  IntColumn get referencePricePerKgCents =>
      integer().withDefault(const Constant(0))();
  IntColumn get salePricePerKgCents =>
      integer().withDefault(const Constant(0))();
  TextColumn get notes => text().nullable()();
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 16. Historial de respaldos locales (`backup_history` MVP v1.0)
class BackupHistory extends Table {
  @override
  String get tableName => 'backup_history';

  TextColumn get id => text()();
  TextColumn get code => text()(); // BKP-YYYYMMDD-##
  TextColumn get fileName => text()();
  TextColumn get filePath => text()();
  TextColumn get createdAt => text()();
  IntColumn get fileSizeBytes => integer().nullable()();
  TextColumn get status => text()(); // SUCCESS | FAILED
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 17. Historial de exportaciones de reportes PDF/Excel (`report_exports` MVP v1.1)
class ReportExports extends Table {
  @override
  String get tableName => 'report_exports';

  TextColumn get id => text()();
  TextColumn get format => text()(); // PDF | XLSX
  TextColumn get periodType => text()(); // DAY | WEEK | MONTH | RANGE
  TextColumn get startDate => text().nullable()();
  TextColumn get endDate => text().nullable()();
  TextColumn get classificationFilter => text().nullable()();
  TextColumn get materialFilter => text().nullable()();
  BoolColumn get includeFinancialSummary =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get includeSellerAndRateDetail =>
      boolean().withDefault(const Constant(true))();
  IntColumn get recordCount => integer().withDefault(const Constant(0))();
  IntColumn get totalSpentCents => integer().withDefault(const Constant(0))();
  TextColumn get fileName => text()();
  TextColumn get filePath => text()();
  TextColumn get sharedVia => text().nullable()(); // DOWNLOAD | WHATSAPP | EMAIL
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

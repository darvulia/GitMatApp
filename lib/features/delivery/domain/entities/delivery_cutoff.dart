/// Tipos de empaque válidos para entregas a fundición (`delivery_packages.package_type` MVP v1.0).
enum DeliveryPackageType {
  sack('SACK', 'Costal', 'costales'),
  bale('BALE', 'Atado / Paca', 'atados'),
  drum('DRUM', 'Tambor', 'tambores'),
  cube('CUBE', 'Cubo', 'cubos');

  final String code;
  final String displayName;
  final String pluralLabel;

  const DeliveryPackageType(this.code, this.displayName, this.pluralLabel);

  static DeliveryPackageType fromCode(String? code) {
    for (final value in DeliveryPackageType.values) {
      if (value.code == code) return value;
    }
    return DeliveryPackageType.bale;
  }
}

/// Estados válidos del corte de entrega (`delivery_cutoffs.status` MVP v1.0).
/// Prohibido el borrado físico: solo transiciones `DRAFT` -> `CONFIRMED` -> `CANCELLED`.
enum DeliveryCutoffStatus {
  draft('DRAFT', 'Borrador'),
  confirmed('CONFIRMED', 'Confirmado'),
  cancelled('CANCELLED', 'Cancelado');

  final String code;
  final String displayName;

  const DeliveryCutoffStatus(this.code, this.displayName);

  static DeliveryCutoffStatus fromCode(String? code) {
    for (final value in DeliveryCutoffStatus.values) {
      if (value.code == code) return value;
    }
    return DeliveryCutoffStatus.draft;
  }
}

/// Paquete individual de material limpio (`delivery_packages` MVP v1.0).
/// Almacena peso estrictamente en gramos enteros (`netWeightGrams`) y 0% merma (`shrinkagePctBasisPoints = 0`).
class DeliveryPackageRecord {
  final String id;
  final String materialId;
  final String materialName;
  final String materialSymbol;
  final String classificationLabel;
  final DeliveryPackageType packageType;
  final int packageCount;
  final int netWeightGrams;
  final int shrinkagePctBasisPoints; // Siempre 0 en entregas limpias MVP v1.0
  final int referencePricePerKgCents; // Precio de referencia exacto en centavos/kg
  final int salePricePerKgCents; // Precio de venta exacto en centavos/kg (fotografía histórica)
  final String notes;
  final DateTime createdAt;

  const DeliveryPackageRecord({
    required this.id,
    required this.materialId,
    required this.materialName,
    required this.materialSymbol,
    this.classificationLabel = 'Limpio',
    required this.packageType,
    this.packageCount = 1,
    required this.netWeightGrams,
    this.shrinkagePctBasisPoints = 0,
    required this.referencePricePerKgCents,
    int? salePricePerKgCents,
    this.notes = '',
    required this.createdAt,
  }) : salePricePerKgCents = salePricePerKgCents ?? referencePricePerKgCents;

  /// Importe de venta exacto en centavos (`rounding = none`, sin redondeo comercial).
  int get estimatedValueCents =>
      ((netWeightGrams * salePricePerKgCents) / 1000).round();

  double get netWeightKg => netWeightGrams / 1000.0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'material_id': materialId,
        'material_name': materialName,
        'material_symbol': materialSymbol,
        'classification_label': classificationLabel,
        'package_type': packageType.code,
        'package_count': packageCount,
        'net_weight_grams': netWeightGrams,
        'shrinkage_pct_basis_points': shrinkagePctBasisPoints,
        'reference_price_per_kg_cents': referencePricePerKgCents,
        'sale_price_per_kg_cents': salePricePerKgCents,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
      };

  factory DeliveryPackageRecord.fromJson(Map<String, dynamic> json) {
    return DeliveryPackageRecord(
      id: json['id'] as String? ?? '',
      materialId: json['material_id'] as String? ?? 'cobre',
      materialName: json['material_name'] as String? ?? 'Cobre de 1ra',
      materialSymbol: json['material_symbol'] as String? ?? 'Cu',
      classificationLabel: json['classification_label'] as String? ?? 'Limpio',
      packageType: DeliveryPackageType.fromCode(json['package_type'] as String?),
      packageCount: (json['package_count'] as num?)?.toInt() ?? 1,
      netWeightGrams: (json['net_weight_grams'] as num?)?.toInt() ?? 0,
      shrinkagePctBasisPoints:
          (json['shrinkage_pct_basis_points'] as num?)?.toInt() ?? 0,
      referencePricePerKgCents:
          (json['reference_price_per_kg_cents'] as num?)?.toInt() ?? 0,
      salePricePerKgCents:
          (json['sale_price_per_kg_cents'] as num?)?.toInt(),
      notes: json['notes'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

/// Corte de entrega consolidado a fundición (`delivery_cutoffs` MVP v1.0).
class DeliveryCutoffRecord {
  final String id;
  final String folio; // ENT-YYYYMMDD-####
  final String? buyerId;
  final String? buyerName;
  final String destinationName; // Texto libre obligatorio
  final DateTime deliveryDate;
  final DeliveryCutoffStatus status;
  final String notes;
  final List<DeliveryPackageRecord> packages;
  final DateTime createdAt;
  final DateTime? confirmedAt;

  const DeliveryCutoffRecord({
    required this.id,
    required this.folio,
    this.buyerId,
    this.buyerName,
    required this.destinationName,
    required this.deliveryDate,
    required this.status,
    this.notes = '',
    required this.packages,
    required this.createdAt,
    this.confirmedAt,
  });

  int get totalNetWeightGrams =>
      packages.fold<int>(0, (sum, item) => sum + item.netWeightGrams);

  int get totalPackageUnits =>
      packages.fold<int>(0, (sum, item) => sum + item.packageCount);

  int get totalEstimatedValueCents =>
      packages.fold<int>(0, (sum, item) => sum + item.estimatedValueCents);

  int get distinctMaterialsCount =>
      packages.map((p) => p.materialId).toSet().length;

  /// Código corto legible del folio (`ENT-0089`).
  String get shortCode {
    final parts = folio.split('-');
    if (parts.length >= 3) {
      return '${parts.first}-${parts.last}';
    }
    return folio;
  }

  DeliveryCutoffRecord copyWith({
    String? buyerId,
    String? buyerName,
    String? destinationName,
    DateTime? deliveryDate,
    DeliveryCutoffStatus? status,
    String? notes,
    List<DeliveryPackageRecord>? packages,
    DateTime? confirmedAt,
  }) {
    return DeliveryCutoffRecord(
      id: id,
      folio: folio,
      buyerId: buyerId ?? this.buyerId,
      buyerName: buyerName ?? this.buyerName,
      destinationName: destinationName ?? this.destinationName,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      packages: packages ?? this.packages,
      createdAt: createdAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'folio': folio,
        'buyer_id': buyerId,
        'buyer_name': buyerName,
        'destination_name': destinationName,
        'delivery_date': deliveryDate.toIso8601String(),
        'status': status.code,
        'notes': notes,
        'packages': packages.map((e) => e.toJson()).toList(),
        'created_at': createdAt.toIso8601String(),
        'confirmed_at': confirmedAt?.toIso8601String(),
      };

  factory DeliveryCutoffRecord.fromJson(Map<String, dynamic> json) {
    final rawPackages = (json['packages'] as List<dynamic>?) ?? const [];
    return DeliveryCutoffRecord(
      id: json['id'] as String? ?? '',
      folio: json['folio'] as String? ?? 'ENT-20261208-0001',
      buyerId: json['buyer_id'] as String?,
      buyerName: json['buyer_name'] as String?,
      destinationName: json['destination_name'] as String? ?? '',
      deliveryDate: DateTime.tryParse(json['delivery_date'] as String? ?? '') ??
          DateTime.now(),
      status: DeliveryCutoffStatus.fromCode(json['status'] as String?),
      notes: json['notes'] as String? ?? '',
      packages: rawPackages
          .map((e) => DeliveryPackageRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      confirmedAt: json['confirmed_at'] != null
          ? DateTime.tryParse(json['confirmed_at'] as String)
          : null,
    );
  }
}

/// Advertencia no bloqueante de inventario insuficiente (`warning` MVP v1.0).
class InventoryShortageWarning {
  final String materialId;
  final String materialName;
  final int currentStockGrams;
  final int requestedGrams;
  final int resultingBalanceGrams;

  const InventoryShortageWarning({
    required this.materialId,
    required this.materialName,
    required this.currentStockGrams,
    required this.requestedGrams,
    required this.resultingBalanceGrams,
  });
}

/// Reglas de dominio puras para Cortes de Entrega a Fundición (MVP v1.0).
class DeliveryCutoffDomain {
  const DeliveryCutoffDomain._();

  /// Genera folio oficial `ENT-YYYYMMDD-####`.
  static String generateFolio(DateTime date, int sequenceNumber) {
    final yyyy = date.year.toString().padLeft(4, '0');
    final mm = date.month.toString().padLeft(2, '0');
    final dd = date.day.toString().padLeft(2, '0');
    final seq = sequenceNumber.toString().padLeft(4, '0');
    return 'ENT-$yyyy$mm$dd-$seq';
  }

  /// Evalúa qué materiales quedarían con existencia negativa al confirmar los [packages].
  /// Regla MVP (`warning`): nunca bloquea; devuelve lista de alertas informativas.
  static List<InventoryShortageWarning> evaluateInventoryShortages({
    required Map<String, int> currentStockByMaterialGrams,
    required List<DeliveryPackageRecord> packages,
  }) {
    final requestedByMaterial = <String, int>{};
    final materialNames = <String, String>{};

    for (final pkg in packages) {
      requestedByMaterial[pkg.materialId] =
          (requestedByMaterial[pkg.materialId] ?? 0) + pkg.netWeightGrams;
      materialNames[pkg.materialId] = pkg.materialName;
    }

    final warnings = <InventoryShortageWarning>[];
    for (final entry in requestedByMaterial.entries) {
      final currentGrams = currentStockByMaterialGrams[entry.key] ?? 0;
      final resultingGrams = currentGrams - entry.value;
      if (resultingGrams < 0) {
        warnings.add(
          InventoryShortageWarning(
            materialId: entry.key,
            materialName: materialNames[entry.key] ?? entry.key,
            currentStockGrams: currentGrams,
            requestedGrams: entry.value,
            resultingBalanceGrams: resultingGrams,
          ),
        );
      }
    }
    return warnings;
  }
}

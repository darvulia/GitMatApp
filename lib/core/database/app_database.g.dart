// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $MaterialsTableTable extends MaterialsTable
    with TableInfo<$MaterialsTableTable, MaterialsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaterialsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _materialTypeMeta = const VerificationMeta(
    'materialType',
  );
  @override
  late final GeneratedColumn<String> materialType = GeneratedColumn<String>(
    'material_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultUnitMeta = const VerificationMeta(
    'defaultUnit',
  );
  @override
  late final GeneratedColumn<String> defaultUnit = GeneratedColumn<String>(
    'default_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('kg'),
  );
  static const VerificationMeta _defaultPricePerUnitMeta =
      const VerificationMeta('defaultPricePerUnit');
  @override
  late final GeneratedColumn<double> defaultPricePerUnit =
      GeneratedColumn<double>(
        'default_price_per_unit',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    materialType,
    defaultUnit,
    defaultPricePerUnit,
    isActive,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'materials_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<MaterialsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('material_type')) {
      context.handle(
        _materialTypeMeta,
        materialType.isAcceptableOrUnknown(
          data['material_type']!,
          _materialTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_materialTypeMeta);
    }
    if (data.containsKey('default_unit')) {
      context.handle(
        _defaultUnitMeta,
        defaultUnit.isAcceptableOrUnknown(
          data['default_unit']!,
          _defaultUnitMeta,
        ),
      );
    }
    if (data.containsKey('default_price_per_unit')) {
      context.handle(
        _defaultPricePerUnitMeta,
        defaultPricePerUnit.isAcceptableOrUnknown(
          data['default_price_per_unit']!,
          _defaultPricePerUnitMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MaterialsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaterialsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      materialType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material_type'],
      )!,
      defaultUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_unit'],
      )!,
      defaultPricePerUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_price_per_unit'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MaterialsTableTable createAlias(String alias) {
    return $MaterialsTableTable(attachedDatabase, alias);
  }
}

class MaterialsTableData extends DataClass
    implements Insertable<MaterialsTableData> {
  final int id;
  final String name;
  final String materialType;
  final String defaultUnit;
  final double defaultPricePerUnit;
  final bool isActive;
  final DateTime createdAt;
  const MaterialsTableData({
    required this.id,
    required this.name,
    required this.materialType,
    required this.defaultUnit,
    required this.defaultPricePerUnit,
    required this.isActive,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['material_type'] = Variable<String>(materialType);
    map['default_unit'] = Variable<String>(defaultUnit);
    map['default_price_per_unit'] = Variable<double>(defaultPricePerUnit);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MaterialsTableCompanion toCompanion(bool nullToAbsent) {
    return MaterialsTableCompanion(
      id: Value(id),
      name: Value(name),
      materialType: Value(materialType),
      defaultUnit: Value(defaultUnit),
      defaultPricePerUnit: Value(defaultPricePerUnit),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
    );
  }

  factory MaterialsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaterialsTableData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      materialType: serializer.fromJson<String>(json['materialType']),
      defaultUnit: serializer.fromJson<String>(json['defaultUnit']),
      defaultPricePerUnit: serializer.fromJson<double>(
        json['defaultPricePerUnit'],
      ),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'materialType': serializer.toJson<String>(materialType),
      'defaultUnit': serializer.toJson<String>(defaultUnit),
      'defaultPricePerUnit': serializer.toJson<double>(defaultPricePerUnit),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MaterialsTableData copyWith({
    int? id,
    String? name,
    String? materialType,
    String? defaultUnit,
    double? defaultPricePerUnit,
    bool? isActive,
    DateTime? createdAt,
  }) => MaterialsTableData(
    id: id ?? this.id,
    name: name ?? this.name,
    materialType: materialType ?? this.materialType,
    defaultUnit: defaultUnit ?? this.defaultUnit,
    defaultPricePerUnit: defaultPricePerUnit ?? this.defaultPricePerUnit,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
  );
  MaterialsTableData copyWithCompanion(MaterialsTableCompanion data) {
    return MaterialsTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      materialType: data.materialType.present
          ? data.materialType.value
          : this.materialType,
      defaultUnit: data.defaultUnit.present
          ? data.defaultUnit.value
          : this.defaultUnit,
      defaultPricePerUnit: data.defaultPricePerUnit.present
          ? data.defaultPricePerUnit.value
          : this.defaultPricePerUnit,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaterialsTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('materialType: $materialType, ')
          ..write('defaultUnit: $defaultUnit, ')
          ..write('defaultPricePerUnit: $defaultPricePerUnit, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    materialType,
    defaultUnit,
    defaultPricePerUnit,
    isActive,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaterialsTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.materialType == this.materialType &&
          other.defaultUnit == this.defaultUnit &&
          other.defaultPricePerUnit == this.defaultPricePerUnit &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt);
}

class MaterialsTableCompanion extends UpdateCompanion<MaterialsTableData> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> materialType;
  final Value<String> defaultUnit;
  final Value<double> defaultPricePerUnit;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  const MaterialsTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.materialType = const Value.absent(),
    this.defaultUnit = const Value.absent(),
    this.defaultPricePerUnit = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  MaterialsTableCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String materialType,
    this.defaultUnit = const Value.absent(),
    this.defaultPricePerUnit = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       materialType = Value(materialType);
  static Insertable<MaterialsTableData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? materialType,
    Expression<String>? defaultUnit,
    Expression<double>? defaultPricePerUnit,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (materialType != null) 'material_type': materialType,
      if (defaultUnit != null) 'default_unit': defaultUnit,
      if (defaultPricePerUnit != null)
        'default_price_per_unit': defaultPricePerUnit,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  MaterialsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? materialType,
    Value<String>? defaultUnit,
    Value<double>? defaultPricePerUnit,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
  }) {
    return MaterialsTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      materialType: materialType ?? this.materialType,
      defaultUnit: defaultUnit ?? this.defaultUnit,
      defaultPricePerUnit: defaultPricePerUnit ?? this.defaultPricePerUnit,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (materialType.present) {
      map['material_type'] = Variable<String>(materialType.value);
    }
    if (defaultUnit.present) {
      map['default_unit'] = Variable<String>(defaultUnit.value);
    }
    if (defaultPricePerUnit.present) {
      map['default_price_per_unit'] = Variable<double>(
        defaultPricePerUnit.value,
      );
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaterialsTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('materialType: $materialType, ')
          ..write('defaultUnit: $defaultUnit, ')
          ..write('defaultPricePerUnit: $defaultPricePerUnit, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PurchasesTableTable extends PurchasesTable
    with TableInfo<$PurchasesTableTable, PurchasesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchasesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _materialTypeMeta = const VerificationMeta(
    'materialType',
  );
  @override
  late final GeneratedColumn<String> materialType = GeneratedColumn<String>(
    'material_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qualityMeta = const VerificationMeta(
    'quality',
  );
  @override
  late final GeneratedColumn<String> quality = GeneratedColumn<String>(
    'quality',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('kg'),
  );
  static const VerificationMeta _grossQuantityMeta = const VerificationMeta(
    'grossQuantity',
  );
  @override
  late final GeneratedColumn<double> grossQuantity = GeneratedColumn<double>(
    'gross_quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wasteQuantityMeta = const VerificationMeta(
    'wasteQuantity',
  );
  @override
  late final GeneratedColumn<double> wasteQuantity = GeneratedColumn<double>(
    'waste_quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _netQuantityMeta = const VerificationMeta(
    'netQuantity',
  );
  @override
  late final GeneratedColumn<double> netQuantity = GeneratedColumn<double>(
    'net_quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wastePercentageMeta = const VerificationMeta(
    'wastePercentage',
  );
  @override
  late final GeneratedColumn<double> wastePercentage = GeneratedColumn<double>(
    'waste_percentage',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _unitPriceMeta = const VerificationMeta(
    'unitPrice',
  );
  @override
  late final GeneratedColumn<double> unitPrice = GeneratedColumn<double>(
    'unit_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalCostMeta = const VerificationMeta(
    'totalCost',
  );
  @override
  late final GeneratedColumn<double> totalCost = GeneratedColumn<double>(
    'total_cost',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supplierNameMeta = const VerificationMeta(
    'supplierName',
  );
  @override
  late final GeneratedColumn<String> supplierName = GeneratedColumn<String>(
    'supplier_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchaseDateMeta = const VerificationMeta(
    'purchaseDate',
  );
  @override
  late final GeneratedColumn<DateTime> purchaseDate = GeneratedColumn<DateTime>(
    'purchase_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    materialType,
    quality,
    unit,
    grossQuantity,
    wasteQuantity,
    netQuantity,
    wastePercentage,
    unitPrice,
    totalCost,
    supplierName,
    notes,
    purchaseDate,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchases_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<PurchasesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('material_type')) {
      context.handle(
        _materialTypeMeta,
        materialType.isAcceptableOrUnknown(
          data['material_type']!,
          _materialTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_materialTypeMeta);
    }
    if (data.containsKey('quality')) {
      context.handle(
        _qualityMeta,
        quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta),
      );
    } else if (isInserting) {
      context.missing(_qualityMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('gross_quantity')) {
      context.handle(
        _grossQuantityMeta,
        grossQuantity.isAcceptableOrUnknown(
          data['gross_quantity']!,
          _grossQuantityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_grossQuantityMeta);
    }
    if (data.containsKey('waste_quantity')) {
      context.handle(
        _wasteQuantityMeta,
        wasteQuantity.isAcceptableOrUnknown(
          data['waste_quantity']!,
          _wasteQuantityMeta,
        ),
      );
    }
    if (data.containsKey('net_quantity')) {
      context.handle(
        _netQuantityMeta,
        netQuantity.isAcceptableOrUnknown(
          data['net_quantity']!,
          _netQuantityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_netQuantityMeta);
    }
    if (data.containsKey('waste_percentage')) {
      context.handle(
        _wastePercentageMeta,
        wastePercentage.isAcceptableOrUnknown(
          data['waste_percentage']!,
          _wastePercentageMeta,
        ),
      );
    }
    if (data.containsKey('unit_price')) {
      context.handle(
        _unitPriceMeta,
        unitPrice.isAcceptableOrUnknown(data['unit_price']!, _unitPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_unitPriceMeta);
    }
    if (data.containsKey('total_cost')) {
      context.handle(
        _totalCostMeta,
        totalCost.isAcceptableOrUnknown(data['total_cost']!, _totalCostMeta),
      );
    } else if (isInserting) {
      context.missing(_totalCostMeta);
    }
    if (data.containsKey('supplier_name')) {
      context.handle(
        _supplierNameMeta,
        supplierName.isAcceptableOrUnknown(
          data['supplier_name']!,
          _supplierNameMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('purchase_date')) {
      context.handle(
        _purchaseDateMeta,
        purchaseDate.isAcceptableOrUnknown(
          data['purchase_date']!,
          _purchaseDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_purchaseDateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PurchasesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PurchasesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      materialType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material_type'],
      )!,
      quality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quality'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      grossQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gross_quantity'],
      )!,
      wasteQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}waste_quantity'],
      )!,
      netQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}net_quantity'],
      )!,
      wastePercentage: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}waste_percentage'],
      )!,
      unitPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unit_price'],
      )!,
      totalCost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_cost'],
      )!,
      supplierName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_name'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      purchaseDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}purchase_date'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PurchasesTableTable createAlias(String alias) {
    return $PurchasesTableTable(attachedDatabase, alias);
  }
}

class PurchasesTableData extends DataClass
    implements Insertable<PurchasesTableData> {
  final int id;
  final String materialType;
  final String quality;
  final String unit;
  final double grossQuantity;
  final double wasteQuantity;
  final double netQuantity;
  final double wastePercentage;
  final double unitPrice;
  final double totalCost;
  final String? supplierName;
  final String? notes;
  final DateTime purchaseDate;
  final DateTime createdAt;
  const PurchasesTableData({
    required this.id,
    required this.materialType,
    required this.quality,
    required this.unit,
    required this.grossQuantity,
    required this.wasteQuantity,
    required this.netQuantity,
    required this.wastePercentage,
    required this.unitPrice,
    required this.totalCost,
    this.supplierName,
    this.notes,
    required this.purchaseDate,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['material_type'] = Variable<String>(materialType);
    map['quality'] = Variable<String>(quality);
    map['unit'] = Variable<String>(unit);
    map['gross_quantity'] = Variable<double>(grossQuantity);
    map['waste_quantity'] = Variable<double>(wasteQuantity);
    map['net_quantity'] = Variable<double>(netQuantity);
    map['waste_percentage'] = Variable<double>(wastePercentage);
    map['unit_price'] = Variable<double>(unitPrice);
    map['total_cost'] = Variable<double>(totalCost);
    if (!nullToAbsent || supplierName != null) {
      map['supplier_name'] = Variable<String>(supplierName);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['purchase_date'] = Variable<DateTime>(purchaseDate);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PurchasesTableCompanion toCompanion(bool nullToAbsent) {
    return PurchasesTableCompanion(
      id: Value(id),
      materialType: Value(materialType),
      quality: Value(quality),
      unit: Value(unit),
      grossQuantity: Value(grossQuantity),
      wasteQuantity: Value(wasteQuantity),
      netQuantity: Value(netQuantity),
      wastePercentage: Value(wastePercentage),
      unitPrice: Value(unitPrice),
      totalCost: Value(totalCost),
      supplierName: supplierName == null && nullToAbsent
          ? const Value.absent()
          : Value(supplierName),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      purchaseDate: Value(purchaseDate),
      createdAt: Value(createdAt),
    );
  }

  factory PurchasesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PurchasesTableData(
      id: serializer.fromJson<int>(json['id']),
      materialType: serializer.fromJson<String>(json['materialType']),
      quality: serializer.fromJson<String>(json['quality']),
      unit: serializer.fromJson<String>(json['unit']),
      grossQuantity: serializer.fromJson<double>(json['grossQuantity']),
      wasteQuantity: serializer.fromJson<double>(json['wasteQuantity']),
      netQuantity: serializer.fromJson<double>(json['netQuantity']),
      wastePercentage: serializer.fromJson<double>(json['wastePercentage']),
      unitPrice: serializer.fromJson<double>(json['unitPrice']),
      totalCost: serializer.fromJson<double>(json['totalCost']),
      supplierName: serializer.fromJson<String?>(json['supplierName']),
      notes: serializer.fromJson<String?>(json['notes']),
      purchaseDate: serializer.fromJson<DateTime>(json['purchaseDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'materialType': serializer.toJson<String>(materialType),
      'quality': serializer.toJson<String>(quality),
      'unit': serializer.toJson<String>(unit),
      'grossQuantity': serializer.toJson<double>(grossQuantity),
      'wasteQuantity': serializer.toJson<double>(wasteQuantity),
      'netQuantity': serializer.toJson<double>(netQuantity),
      'wastePercentage': serializer.toJson<double>(wastePercentage),
      'unitPrice': serializer.toJson<double>(unitPrice),
      'totalCost': serializer.toJson<double>(totalCost),
      'supplierName': serializer.toJson<String?>(supplierName),
      'notes': serializer.toJson<String?>(notes),
      'purchaseDate': serializer.toJson<DateTime>(purchaseDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PurchasesTableData copyWith({
    int? id,
    String? materialType,
    String? quality,
    String? unit,
    double? grossQuantity,
    double? wasteQuantity,
    double? netQuantity,
    double? wastePercentage,
    double? unitPrice,
    double? totalCost,
    Value<String?> supplierName = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    DateTime? purchaseDate,
    DateTime? createdAt,
  }) => PurchasesTableData(
    id: id ?? this.id,
    materialType: materialType ?? this.materialType,
    quality: quality ?? this.quality,
    unit: unit ?? this.unit,
    grossQuantity: grossQuantity ?? this.grossQuantity,
    wasteQuantity: wasteQuantity ?? this.wasteQuantity,
    netQuantity: netQuantity ?? this.netQuantity,
    wastePercentage: wastePercentage ?? this.wastePercentage,
    unitPrice: unitPrice ?? this.unitPrice,
    totalCost: totalCost ?? this.totalCost,
    supplierName: supplierName.present ? supplierName.value : this.supplierName,
    notes: notes.present ? notes.value : this.notes,
    purchaseDate: purchaseDate ?? this.purchaseDate,
    createdAt: createdAt ?? this.createdAt,
  );
  PurchasesTableData copyWithCompanion(PurchasesTableCompanion data) {
    return PurchasesTableData(
      id: data.id.present ? data.id.value : this.id,
      materialType: data.materialType.present
          ? data.materialType.value
          : this.materialType,
      quality: data.quality.present ? data.quality.value : this.quality,
      unit: data.unit.present ? data.unit.value : this.unit,
      grossQuantity: data.grossQuantity.present
          ? data.grossQuantity.value
          : this.grossQuantity,
      wasteQuantity: data.wasteQuantity.present
          ? data.wasteQuantity.value
          : this.wasteQuantity,
      netQuantity: data.netQuantity.present
          ? data.netQuantity.value
          : this.netQuantity,
      wastePercentage: data.wastePercentage.present
          ? data.wastePercentage.value
          : this.wastePercentage,
      unitPrice: data.unitPrice.present ? data.unitPrice.value : this.unitPrice,
      totalCost: data.totalCost.present ? data.totalCost.value : this.totalCost,
      supplierName: data.supplierName.present
          ? data.supplierName.value
          : this.supplierName,
      notes: data.notes.present ? data.notes.value : this.notes,
      purchaseDate: data.purchaseDate.present
          ? data.purchaseDate.value
          : this.purchaseDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PurchasesTableData(')
          ..write('id: $id, ')
          ..write('materialType: $materialType, ')
          ..write('quality: $quality, ')
          ..write('unit: $unit, ')
          ..write('grossQuantity: $grossQuantity, ')
          ..write('wasteQuantity: $wasteQuantity, ')
          ..write('netQuantity: $netQuantity, ')
          ..write('wastePercentage: $wastePercentage, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('totalCost: $totalCost, ')
          ..write('supplierName: $supplierName, ')
          ..write('notes: $notes, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    materialType,
    quality,
    unit,
    grossQuantity,
    wasteQuantity,
    netQuantity,
    wastePercentage,
    unitPrice,
    totalCost,
    supplierName,
    notes,
    purchaseDate,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchasesTableData &&
          other.id == this.id &&
          other.materialType == this.materialType &&
          other.quality == this.quality &&
          other.unit == this.unit &&
          other.grossQuantity == this.grossQuantity &&
          other.wasteQuantity == this.wasteQuantity &&
          other.netQuantity == this.netQuantity &&
          other.wastePercentage == this.wastePercentage &&
          other.unitPrice == this.unitPrice &&
          other.totalCost == this.totalCost &&
          other.supplierName == this.supplierName &&
          other.notes == this.notes &&
          other.purchaseDate == this.purchaseDate &&
          other.createdAt == this.createdAt);
}

class PurchasesTableCompanion extends UpdateCompanion<PurchasesTableData> {
  final Value<int> id;
  final Value<String> materialType;
  final Value<String> quality;
  final Value<String> unit;
  final Value<double> grossQuantity;
  final Value<double> wasteQuantity;
  final Value<double> netQuantity;
  final Value<double> wastePercentage;
  final Value<double> unitPrice;
  final Value<double> totalCost;
  final Value<String?> supplierName;
  final Value<String?> notes;
  final Value<DateTime> purchaseDate;
  final Value<DateTime> createdAt;
  const PurchasesTableCompanion({
    this.id = const Value.absent(),
    this.materialType = const Value.absent(),
    this.quality = const Value.absent(),
    this.unit = const Value.absent(),
    this.grossQuantity = const Value.absent(),
    this.wasteQuantity = const Value.absent(),
    this.netQuantity = const Value.absent(),
    this.wastePercentage = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.totalCost = const Value.absent(),
    this.supplierName = const Value.absent(),
    this.notes = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PurchasesTableCompanion.insert({
    this.id = const Value.absent(),
    required String materialType,
    required String quality,
    this.unit = const Value.absent(),
    required double grossQuantity,
    this.wasteQuantity = const Value.absent(),
    required double netQuantity,
    this.wastePercentage = const Value.absent(),
    required double unitPrice,
    required double totalCost,
    this.supplierName = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime purchaseDate,
    this.createdAt = const Value.absent(),
  }) : materialType = Value(materialType),
       quality = Value(quality),
       grossQuantity = Value(grossQuantity),
       netQuantity = Value(netQuantity),
       unitPrice = Value(unitPrice),
       totalCost = Value(totalCost),
       purchaseDate = Value(purchaseDate);
  static Insertable<PurchasesTableData> custom({
    Expression<int>? id,
    Expression<String>? materialType,
    Expression<String>? quality,
    Expression<String>? unit,
    Expression<double>? grossQuantity,
    Expression<double>? wasteQuantity,
    Expression<double>? netQuantity,
    Expression<double>? wastePercentage,
    Expression<double>? unitPrice,
    Expression<double>? totalCost,
    Expression<String>? supplierName,
    Expression<String>? notes,
    Expression<DateTime>? purchaseDate,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (materialType != null) 'material_type': materialType,
      if (quality != null) 'quality': quality,
      if (unit != null) 'unit': unit,
      if (grossQuantity != null) 'gross_quantity': grossQuantity,
      if (wasteQuantity != null) 'waste_quantity': wasteQuantity,
      if (netQuantity != null) 'net_quantity': netQuantity,
      if (wastePercentage != null) 'waste_percentage': wastePercentage,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (totalCost != null) 'total_cost': totalCost,
      if (supplierName != null) 'supplier_name': supplierName,
      if (notes != null) 'notes': notes,
      if (purchaseDate != null) 'purchase_date': purchaseDate,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PurchasesTableCompanion copyWith({
    Value<int>? id,
    Value<String>? materialType,
    Value<String>? quality,
    Value<String>? unit,
    Value<double>? grossQuantity,
    Value<double>? wasteQuantity,
    Value<double>? netQuantity,
    Value<double>? wastePercentage,
    Value<double>? unitPrice,
    Value<double>? totalCost,
    Value<String?>? supplierName,
    Value<String?>? notes,
    Value<DateTime>? purchaseDate,
    Value<DateTime>? createdAt,
  }) {
    return PurchasesTableCompanion(
      id: id ?? this.id,
      materialType: materialType ?? this.materialType,
      quality: quality ?? this.quality,
      unit: unit ?? this.unit,
      grossQuantity: grossQuantity ?? this.grossQuantity,
      wasteQuantity: wasteQuantity ?? this.wasteQuantity,
      netQuantity: netQuantity ?? this.netQuantity,
      wastePercentage: wastePercentage ?? this.wastePercentage,
      unitPrice: unitPrice ?? this.unitPrice,
      totalCost: totalCost ?? this.totalCost,
      supplierName: supplierName ?? this.supplierName,
      notes: notes ?? this.notes,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (materialType.present) {
      map['material_type'] = Variable<String>(materialType.value);
    }
    if (quality.present) {
      map['quality'] = Variable<String>(quality.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (grossQuantity.present) {
      map['gross_quantity'] = Variable<double>(grossQuantity.value);
    }
    if (wasteQuantity.present) {
      map['waste_quantity'] = Variable<double>(wasteQuantity.value);
    }
    if (netQuantity.present) {
      map['net_quantity'] = Variable<double>(netQuantity.value);
    }
    if (wastePercentage.present) {
      map['waste_percentage'] = Variable<double>(wastePercentage.value);
    }
    if (unitPrice.present) {
      map['unit_price'] = Variable<double>(unitPrice.value);
    }
    if (totalCost.present) {
      map['total_cost'] = Variable<double>(totalCost.value);
    }
    if (supplierName.present) {
      map['supplier_name'] = Variable<String>(supplierName.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (purchaseDate.present) {
      map['purchase_date'] = Variable<DateTime>(purchaseDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchasesTableCompanion(')
          ..write('id: $id, ')
          ..write('materialType: $materialType, ')
          ..write('quality: $quality, ')
          ..write('unit: $unit, ')
          ..write('grossQuantity: $grossQuantity, ')
          ..write('wasteQuantity: $wasteQuantity, ')
          ..write('netQuantity: $netQuantity, ')
          ..write('wastePercentage: $wastePercentage, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('totalCost: $totalCost, ')
          ..write('supplierName: $supplierName, ')
          ..write('notes: $notes, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $WasteRecordsTableTable extends WasteRecordsTable
    with TableInfo<$WasteRecordsTableTable, WasteRecordsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WasteRecordsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _purchaseIdMeta = const VerificationMeta(
    'purchaseId',
  );
  @override
  late final GeneratedColumn<int> purchaseId = GeneratedColumn<int>(
    'purchase_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES purchases_table (id)',
    ),
  );
  static const VerificationMeta _materialTypeMeta = const VerificationMeta(
    'materialType',
  );
  @override
  late final GeneratedColumn<String> materialType = GeneratedColumn<String>(
    'material_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wasteAmountMeta = const VerificationMeta(
    'wasteAmount',
  );
  @override
  late final GeneratedColumn<double> wasteAmount = GeneratedColumn<double>(
    'waste_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('kg'),
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    purchaseId,
    materialType,
    wasteAmount,
    unit,
    reason,
    notes,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'waste_records_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<WasteRecordsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('purchase_id')) {
      context.handle(
        _purchaseIdMeta,
        purchaseId.isAcceptableOrUnknown(data['purchase_id']!, _purchaseIdMeta),
      );
    }
    if (data.containsKey('material_type')) {
      context.handle(
        _materialTypeMeta,
        materialType.isAcceptableOrUnknown(
          data['material_type']!,
          _materialTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_materialTypeMeta);
    }
    if (data.containsKey('waste_amount')) {
      context.handle(
        _wasteAmountMeta,
        wasteAmount.isAcceptableOrUnknown(
          data['waste_amount']!,
          _wasteAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_wasteAmountMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WasteRecordsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WasteRecordsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      purchaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purchase_id'],
      ),
      materialType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material_type'],
      )!,
      wasteAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}waste_amount'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $WasteRecordsTableTable createAlias(String alias) {
    return $WasteRecordsTableTable(attachedDatabase, alias);
  }
}

class WasteRecordsTableData extends DataClass
    implements Insertable<WasteRecordsTableData> {
  final int id;
  final int? purchaseId;
  final String materialType;
  final double wasteAmount;
  final String unit;
  final String reason;
  final String? notes;
  final DateTime recordedAt;
  const WasteRecordsTableData({
    required this.id,
    this.purchaseId,
    required this.materialType,
    required this.wasteAmount,
    required this.unit,
    required this.reason,
    this.notes,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || purchaseId != null) {
      map['purchase_id'] = Variable<int>(purchaseId);
    }
    map['material_type'] = Variable<String>(materialType);
    map['waste_amount'] = Variable<double>(wasteAmount);
    map['unit'] = Variable<String>(unit);
    map['reason'] = Variable<String>(reason);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  WasteRecordsTableCompanion toCompanion(bool nullToAbsent) {
    return WasteRecordsTableCompanion(
      id: Value(id),
      purchaseId: purchaseId == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseId),
      materialType: Value(materialType),
      wasteAmount: Value(wasteAmount),
      unit: Value(unit),
      reason: Value(reason),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      recordedAt: Value(recordedAt),
    );
  }

  factory WasteRecordsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WasteRecordsTableData(
      id: serializer.fromJson<int>(json['id']),
      purchaseId: serializer.fromJson<int?>(json['purchaseId']),
      materialType: serializer.fromJson<String>(json['materialType']),
      wasteAmount: serializer.fromJson<double>(json['wasteAmount']),
      unit: serializer.fromJson<String>(json['unit']),
      reason: serializer.fromJson<String>(json['reason']),
      notes: serializer.fromJson<String?>(json['notes']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'purchaseId': serializer.toJson<int?>(purchaseId),
      'materialType': serializer.toJson<String>(materialType),
      'wasteAmount': serializer.toJson<double>(wasteAmount),
      'unit': serializer.toJson<String>(unit),
      'reason': serializer.toJson<String>(reason),
      'notes': serializer.toJson<String?>(notes),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  WasteRecordsTableData copyWith({
    int? id,
    Value<int?> purchaseId = const Value.absent(),
    String? materialType,
    double? wasteAmount,
    String? unit,
    String? reason,
    Value<String?> notes = const Value.absent(),
    DateTime? recordedAt,
  }) => WasteRecordsTableData(
    id: id ?? this.id,
    purchaseId: purchaseId.present ? purchaseId.value : this.purchaseId,
    materialType: materialType ?? this.materialType,
    wasteAmount: wasteAmount ?? this.wasteAmount,
    unit: unit ?? this.unit,
    reason: reason ?? this.reason,
    notes: notes.present ? notes.value : this.notes,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  WasteRecordsTableData copyWithCompanion(WasteRecordsTableCompanion data) {
    return WasteRecordsTableData(
      id: data.id.present ? data.id.value : this.id,
      purchaseId: data.purchaseId.present
          ? data.purchaseId.value
          : this.purchaseId,
      materialType: data.materialType.present
          ? data.materialType.value
          : this.materialType,
      wasteAmount: data.wasteAmount.present
          ? data.wasteAmount.value
          : this.wasteAmount,
      unit: data.unit.present ? data.unit.value : this.unit,
      reason: data.reason.present ? data.reason.value : this.reason,
      notes: data.notes.present ? data.notes.value : this.notes,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WasteRecordsTableData(')
          ..write('id: $id, ')
          ..write('purchaseId: $purchaseId, ')
          ..write('materialType: $materialType, ')
          ..write('wasteAmount: $wasteAmount, ')
          ..write('unit: $unit, ')
          ..write('reason: $reason, ')
          ..write('notes: $notes, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    purchaseId,
    materialType,
    wasteAmount,
    unit,
    reason,
    notes,
    recordedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WasteRecordsTableData &&
          other.id == this.id &&
          other.purchaseId == this.purchaseId &&
          other.materialType == this.materialType &&
          other.wasteAmount == this.wasteAmount &&
          other.unit == this.unit &&
          other.reason == this.reason &&
          other.notes == this.notes &&
          other.recordedAt == this.recordedAt);
}

class WasteRecordsTableCompanion
    extends UpdateCompanion<WasteRecordsTableData> {
  final Value<int> id;
  final Value<int?> purchaseId;
  final Value<String> materialType;
  final Value<double> wasteAmount;
  final Value<String> unit;
  final Value<String> reason;
  final Value<String?> notes;
  final Value<DateTime> recordedAt;
  const WasteRecordsTableCompanion({
    this.id = const Value.absent(),
    this.purchaseId = const Value.absent(),
    this.materialType = const Value.absent(),
    this.wasteAmount = const Value.absent(),
    this.unit = const Value.absent(),
    this.reason = const Value.absent(),
    this.notes = const Value.absent(),
    this.recordedAt = const Value.absent(),
  });
  WasteRecordsTableCompanion.insert({
    this.id = const Value.absent(),
    this.purchaseId = const Value.absent(),
    required String materialType,
    required double wasteAmount,
    this.unit = const Value.absent(),
    required String reason,
    this.notes = const Value.absent(),
    this.recordedAt = const Value.absent(),
  }) : materialType = Value(materialType),
       wasteAmount = Value(wasteAmount),
       reason = Value(reason);
  static Insertable<WasteRecordsTableData> custom({
    Expression<int>? id,
    Expression<int>? purchaseId,
    Expression<String>? materialType,
    Expression<double>? wasteAmount,
    Expression<String>? unit,
    Expression<String>? reason,
    Expression<String>? notes,
    Expression<DateTime>? recordedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (purchaseId != null) 'purchase_id': purchaseId,
      if (materialType != null) 'material_type': materialType,
      if (wasteAmount != null) 'waste_amount': wasteAmount,
      if (unit != null) 'unit': unit,
      if (reason != null) 'reason': reason,
      if (notes != null) 'notes': notes,
      if (recordedAt != null) 'recorded_at': recordedAt,
    });
  }

  WasteRecordsTableCompanion copyWith({
    Value<int>? id,
    Value<int?>? purchaseId,
    Value<String>? materialType,
    Value<double>? wasteAmount,
    Value<String>? unit,
    Value<String>? reason,
    Value<String?>? notes,
    Value<DateTime>? recordedAt,
  }) {
    return WasteRecordsTableCompanion(
      id: id ?? this.id,
      purchaseId: purchaseId ?? this.purchaseId,
      materialType: materialType ?? this.materialType,
      wasteAmount: wasteAmount ?? this.wasteAmount,
      unit: unit ?? this.unit,
      reason: reason ?? this.reason,
      notes: notes ?? this.notes,
      recordedAt: recordedAt ?? this.recordedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (purchaseId.present) {
      map['purchase_id'] = Variable<int>(purchaseId.value);
    }
    if (materialType.present) {
      map['material_type'] = Variable<String>(materialType.value);
    }
    if (wasteAmount.present) {
      map['waste_amount'] = Variable<double>(wasteAmount.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WasteRecordsTableCompanion(')
          ..write('id: $id, ')
          ..write('purchaseId: $purchaseId, ')
          ..write('materialType: $materialType, ')
          ..write('wasteAmount: $wasteAmount, ')
          ..write('unit: $unit, ')
          ..write('reason: $reason, ')
          ..write('notes: $notes, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }
}

class $MaterialClassificationsTable extends MaterialClassifications
    with TableInfo<$MaterialClassificationsTable, MaterialClassification> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaterialClassificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'material_classifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<MaterialClassification> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MaterialClassification map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaterialClassification(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MaterialClassificationsTable createAlias(String alias) {
    return $MaterialClassificationsTable(attachedDatabase, alias);
  }
}

class MaterialClassification extends DataClass
    implements Insertable<MaterialClassification> {
  final String id;
  final String name;
  final String? description;
  final bool isActive;
  final String createdAt;
  final String updatedAt;
  const MaterialClassification({
    required this.id,
    required this.name,
    this.description,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  MaterialClassificationsCompanion toCompanion(bool nullToAbsent) {
    return MaterialClassificationsCompanion(
      id: Value(id),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MaterialClassification.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaterialClassification(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  MaterialClassification copyWith({
    String? id,
    String? name,
    Value<String?> description = const Value.absent(),
    bool? isActive,
    String? createdAt,
    String? updatedAt,
  }) => MaterialClassification(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MaterialClassification copyWithCompanion(
    MaterialClassificationsCompanion data,
  ) {
    return MaterialClassification(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaterialClassification(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, description, isActive, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaterialClassification &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MaterialClassificationsCompanion
    extends UpdateCompanion<MaterialClassification> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> description;
  final Value<bool> isActive;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const MaterialClassificationsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MaterialClassificationsCompanion.insert({
    required String id,
    required String name,
    this.description = const Value.absent(),
    this.isActive = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<MaterialClassification> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<bool>? isActive,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MaterialClassificationsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? description,
    Value<bool>? isActive,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return MaterialClassificationsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaterialClassificationsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CatalogMaterialsTable extends CatalogMaterials
    with TableInfo<$CatalogMaterialsTable, CatalogMaterial> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CatalogMaterialsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _classificationIdMeta = const VerificationMeta(
    'classificationId',
  );
  @override
  late final GeneratedColumn<String> classificationId = GeneratedColumn<String>(
    'classification_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES material_classifications (id)',
    ),
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _qualityLabelMeta = const VerificationMeta(
    'qualityLabel',
  );
  @override
  late final GeneratedColumn<String> qualityLabel = GeneratedColumn<String>(
    'quality_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconNameMeta = const VerificationMeta(
    'iconName',
  );
  @override
  late final GeneratedColumn<String> iconName = GeneratedColumn<String>(
    'icon_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultShrinkagePctMeta =
      const VerificationMeta('defaultShrinkagePct');
  @override
  late final GeneratedColumn<double> defaultShrinkagePct =
      GeneratedColumn<double>(
        'default_shrinkage_pct',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _salePricePerKgCentsMeta =
      const VerificationMeta('salePricePerKgCents');
  @override
  late final GeneratedColumn<int> salePricePerKgCents = GeneratedColumn<int>(
    'sale_price_per_kg_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    classificationId,
    code,
    name,
    description,
    qualityLabel,
    iconName,
    defaultShrinkagePct,
    salePricePerKgCents,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'materials';
  @override
  VerificationContext validateIntegrity(
    Insertable<CatalogMaterial> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('classification_id')) {
      context.handle(
        _classificationIdMeta,
        classificationId.isAcceptableOrUnknown(
          data['classification_id']!,
          _classificationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_classificationIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('quality_label')) {
      context.handle(
        _qualityLabelMeta,
        qualityLabel.isAcceptableOrUnknown(
          data['quality_label']!,
          _qualityLabelMeta,
        ),
      );
    }
    if (data.containsKey('icon_name')) {
      context.handle(
        _iconNameMeta,
        iconName.isAcceptableOrUnknown(data['icon_name']!, _iconNameMeta),
      );
    }
    if (data.containsKey('default_shrinkage_pct')) {
      context.handle(
        _defaultShrinkagePctMeta,
        defaultShrinkagePct.isAcceptableOrUnknown(
          data['default_shrinkage_pct']!,
          _defaultShrinkagePctMeta,
        ),
      );
    }
    if (data.containsKey('sale_price_per_kg_cents')) {
      context.handle(
        _salePricePerKgCentsMeta,
        salePricePerKgCents.isAcceptableOrUnknown(
          data['sale_price_per_kg_cents']!,
          _salePricePerKgCentsMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CatalogMaterial map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CatalogMaterial(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      classificationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}classification_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      qualityLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quality_label'],
      ),
      iconName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_name'],
      ),
      defaultShrinkagePct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_shrinkage_pct'],
      )!,
      salePricePerKgCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sale_price_per_kg_cents'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CatalogMaterialsTable createAlias(String alias) {
    return $CatalogMaterialsTable(attachedDatabase, alias);
  }
}

class CatalogMaterial extends DataClass implements Insertable<CatalogMaterial> {
  final String id;
  final String classificationId;
  final String? code;
  final String name;
  final String? description;
  final String? qualityLabel;
  final String? iconName;
  final double defaultShrinkagePct;
  final int salePricePerKgCents;
  final bool isActive;
  final String createdAt;
  final String updatedAt;
  const CatalogMaterial({
    required this.id,
    required this.classificationId,
    this.code,
    required this.name,
    this.description,
    this.qualityLabel,
    this.iconName,
    required this.defaultShrinkagePct,
    required this.salePricePerKgCents,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['classification_id'] = Variable<String>(classificationId);
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || qualityLabel != null) {
      map['quality_label'] = Variable<String>(qualityLabel);
    }
    if (!nullToAbsent || iconName != null) {
      map['icon_name'] = Variable<String>(iconName);
    }
    map['default_shrinkage_pct'] = Variable<double>(defaultShrinkagePct);
    map['sale_price_per_kg_cents'] = Variable<int>(salePricePerKgCents);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  CatalogMaterialsCompanion toCompanion(bool nullToAbsent) {
    return CatalogMaterialsCompanion(
      id: Value(id),
      classificationId: Value(classificationId),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      qualityLabel: qualityLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(qualityLabel),
      iconName: iconName == null && nullToAbsent
          ? const Value.absent()
          : Value(iconName),
      defaultShrinkagePct: Value(defaultShrinkagePct),
      salePricePerKgCents: Value(salePricePerKgCents),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CatalogMaterial.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CatalogMaterial(
      id: serializer.fromJson<String>(json['id']),
      classificationId: serializer.fromJson<String>(json['classificationId']),
      code: serializer.fromJson<String?>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      qualityLabel: serializer.fromJson<String?>(json['qualityLabel']),
      iconName: serializer.fromJson<String?>(json['iconName']),
      defaultShrinkagePct: serializer.fromJson<double>(
        json['defaultShrinkagePct'],
      ),
      salePricePerKgCents: serializer.fromJson<int>(
        json['salePricePerKgCents'],
      ),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'classificationId': serializer.toJson<String>(classificationId),
      'code': serializer.toJson<String?>(code),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'qualityLabel': serializer.toJson<String?>(qualityLabel),
      'iconName': serializer.toJson<String?>(iconName),
      'defaultShrinkagePct': serializer.toJson<double>(defaultShrinkagePct),
      'salePricePerKgCents': serializer.toJson<int>(salePricePerKgCents),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  CatalogMaterial copyWith({
    String? id,
    String? classificationId,
    Value<String?> code = const Value.absent(),
    String? name,
    Value<String?> description = const Value.absent(),
    Value<String?> qualityLabel = const Value.absent(),
    Value<String?> iconName = const Value.absent(),
    double? defaultShrinkagePct,
    int? salePricePerKgCents,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
  }) => CatalogMaterial(
    id: id ?? this.id,
    classificationId: classificationId ?? this.classificationId,
    code: code.present ? code.value : this.code,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    qualityLabel: qualityLabel.present ? qualityLabel.value : this.qualityLabel,
    iconName: iconName.present ? iconName.value : this.iconName,
    defaultShrinkagePct: defaultShrinkagePct ?? this.defaultShrinkagePct,
    salePricePerKgCents: salePricePerKgCents ?? this.salePricePerKgCents,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CatalogMaterial copyWithCompanion(CatalogMaterialsCompanion data) {
    return CatalogMaterial(
      id: data.id.present ? data.id.value : this.id,
      classificationId: data.classificationId.present
          ? data.classificationId.value
          : this.classificationId,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      qualityLabel: data.qualityLabel.present
          ? data.qualityLabel.value
          : this.qualityLabel,
      iconName: data.iconName.present ? data.iconName.value : this.iconName,
      defaultShrinkagePct: data.defaultShrinkagePct.present
          ? data.defaultShrinkagePct.value
          : this.defaultShrinkagePct,
      salePricePerKgCents: data.salePricePerKgCents.present
          ? data.salePricePerKgCents.value
          : this.salePricePerKgCents,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CatalogMaterial(')
          ..write('id: $id, ')
          ..write('classificationId: $classificationId, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('qualityLabel: $qualityLabel, ')
          ..write('iconName: $iconName, ')
          ..write('defaultShrinkagePct: $defaultShrinkagePct, ')
          ..write('salePricePerKgCents: $salePricePerKgCents, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    classificationId,
    code,
    name,
    description,
    qualityLabel,
    iconName,
    defaultShrinkagePct,
    salePricePerKgCents,
    isActive,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CatalogMaterial &&
          other.id == this.id &&
          other.classificationId == this.classificationId &&
          other.code == this.code &&
          other.name == this.name &&
          other.description == this.description &&
          other.qualityLabel == this.qualityLabel &&
          other.iconName == this.iconName &&
          other.defaultShrinkagePct == this.defaultShrinkagePct &&
          other.salePricePerKgCents == this.salePricePerKgCents &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CatalogMaterialsCompanion extends UpdateCompanion<CatalogMaterial> {
  final Value<String> id;
  final Value<String> classificationId;
  final Value<String?> code;
  final Value<String> name;
  final Value<String?> description;
  final Value<String?> qualityLabel;
  final Value<String?> iconName;
  final Value<double> defaultShrinkagePct;
  final Value<int> salePricePerKgCents;
  final Value<bool> isActive;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const CatalogMaterialsCompanion({
    this.id = const Value.absent(),
    this.classificationId = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.qualityLabel = const Value.absent(),
    this.iconName = const Value.absent(),
    this.defaultShrinkagePct = const Value.absent(),
    this.salePricePerKgCents = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CatalogMaterialsCompanion.insert({
    required String id,
    required String classificationId,
    this.code = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.qualityLabel = const Value.absent(),
    this.iconName = const Value.absent(),
    this.defaultShrinkagePct = const Value.absent(),
    this.salePricePerKgCents = const Value.absent(),
    this.isActive = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       classificationId = Value(classificationId),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CatalogMaterial> custom({
    Expression<String>? id,
    Expression<String>? classificationId,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? qualityLabel,
    Expression<String>? iconName,
    Expression<double>? defaultShrinkagePct,
    Expression<int>? salePricePerKgCents,
    Expression<bool>? isActive,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (classificationId != null) 'classification_id': classificationId,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (qualityLabel != null) 'quality_label': qualityLabel,
      if (iconName != null) 'icon_name': iconName,
      if (defaultShrinkagePct != null)
        'default_shrinkage_pct': defaultShrinkagePct,
      if (salePricePerKgCents != null)
        'sale_price_per_kg_cents': salePricePerKgCents,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CatalogMaterialsCompanion copyWith({
    Value<String>? id,
    Value<String>? classificationId,
    Value<String?>? code,
    Value<String>? name,
    Value<String?>? description,
    Value<String?>? qualityLabel,
    Value<String?>? iconName,
    Value<double>? defaultShrinkagePct,
    Value<int>? salePricePerKgCents,
    Value<bool>? isActive,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return CatalogMaterialsCompanion(
      id: id ?? this.id,
      classificationId: classificationId ?? this.classificationId,
      code: code ?? this.code,
      name: name ?? this.name,
      description: description ?? this.description,
      qualityLabel: qualityLabel ?? this.qualityLabel,
      iconName: iconName ?? this.iconName,
      defaultShrinkagePct: defaultShrinkagePct ?? this.defaultShrinkagePct,
      salePricePerKgCents: salePricePerKgCents ?? this.salePricePerKgCents,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (classificationId.present) {
      map['classification_id'] = Variable<String>(classificationId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (qualityLabel.present) {
      map['quality_label'] = Variable<String>(qualityLabel.value);
    }
    if (iconName.present) {
      map['icon_name'] = Variable<String>(iconName.value);
    }
    if (defaultShrinkagePct.present) {
      map['default_shrinkage_pct'] = Variable<double>(
        defaultShrinkagePct.value,
      );
    }
    if (salePricePerKgCents.present) {
      map['sale_price_per_kg_cents'] = Variable<int>(salePricePerKgCents.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CatalogMaterialsCompanion(')
          ..write('id: $id, ')
          ..write('classificationId: $classificationId, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('qualityLabel: $qualityLabel, ')
          ..write('iconName: $iconName, ')
          ..write('defaultShrinkagePct: $defaultShrinkagePct, ')
          ..write('salePricePerKgCents: $salePricePerKgCents, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SellersTable extends Sellers with TableInfo<$SellersTable, Seller> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SellersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    phone,
    notes,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sellers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Seller> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Seller map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Seller(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SellersTable createAlias(String alias) {
    return $SellersTable(attachedDatabase, alias);
  }
}

class Seller extends DataClass implements Insertable<Seller> {
  final String id;
  final String name;
  final String? phone;
  final String? notes;
  final bool isActive;
  final String createdAt;
  final String updatedAt;
  const Seller({
    required this.id,
    required this.name,
    this.phone,
    this.notes,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  SellersCompanion toCompanion(bool nullToAbsent) {
    return SellersCompanion(
      id: Value(id),
      name: Value(name),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Seller.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Seller(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String?>(json['phone']),
      notes: serializer.fromJson<String?>(json['notes']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String?>(phone),
      'notes': serializer.toJson<String?>(notes),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  Seller copyWith({
    String? id,
    String? name,
    Value<String?> phone = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    bool? isActive,
    String? createdAt,
    String? updatedAt,
  }) => Seller(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone.present ? phone.value : this.phone,
    notes: notes.present ? notes.value : this.notes,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Seller copyWithCompanion(SellersCompanion data) {
    return Seller(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      notes: data.notes.present ? data.notes.value : this.notes,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Seller(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('notes: $notes, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, phone, notes, isActive, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Seller &&
          other.id == this.id &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.notes == this.notes &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SellersCompanion extends UpdateCompanion<Seller> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> phone;
  final Value<String?> notes;
  final Value<bool> isActive;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const SellersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.notes = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SellersCompanion.insert({
    required String id,
    required String name,
    this.phone = const Value.absent(),
    this.notes = const Value.absent(),
    this.isActive = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Seller> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? notes,
    Expression<bool>? isActive,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (notes != null) 'notes': notes,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SellersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? phone,
    Value<String?>? notes,
    Value<bool>? isActive,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return SellersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SellersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('notes: $notes, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BuyersTable extends Buyers with TableInfo<$BuyersTable, Buyer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BuyersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    phone,
    notes,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'buyers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Buyer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Buyer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Buyer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $BuyersTable createAlias(String alias) {
    return $BuyersTable(attachedDatabase, alias);
  }
}

class Buyer extends DataClass implements Insertable<Buyer> {
  final String id;
  final String name;
  final String? phone;
  final String? notes;
  final bool isActive;
  final String createdAt;
  final String updatedAt;
  const Buyer({
    required this.id,
    required this.name,
    this.phone,
    this.notes,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  BuyersCompanion toCompanion(bool nullToAbsent) {
    return BuyersCompanion(
      id: Value(id),
      name: Value(name),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Buyer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Buyer(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String?>(json['phone']),
      notes: serializer.fromJson<String?>(json['notes']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String?>(phone),
      'notes': serializer.toJson<String?>(notes),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  Buyer copyWith({
    String? id,
    String? name,
    Value<String?> phone = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    bool? isActive,
    String? createdAt,
    String? updatedAt,
  }) => Buyer(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone.present ? phone.value : this.phone,
    notes: notes.present ? notes.value : this.notes,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Buyer copyWithCompanion(BuyersCompanion data) {
    return Buyer(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      notes: data.notes.present ? data.notes.value : this.notes,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Buyer(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('notes: $notes, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, phone, notes, isActive, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Buyer &&
          other.id == this.id &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.notes == this.notes &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BuyersCompanion extends UpdateCompanion<Buyer> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> phone;
  final Value<String?> notes;
  final Value<bool> isActive;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const BuyersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.notes = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BuyersCompanion.insert({
    required String id,
    required String name,
    this.phone = const Value.absent(),
    this.notes = const Value.absent(),
    this.isActive = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Buyer> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? notes,
    Expression<bool>? isActive,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (notes != null) 'notes': notes,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BuyersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? phone,
    Value<String?>? notes,
    Value<bool>? isActive,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return BuyersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BuyersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('notes: $notes, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PriceListsTable extends PriceLists
    with TableInfo<$PriceListsTable, PriceList> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PriceListsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _folioMeta = const VerificationMeta('folio');
  @override
  late final GeneratedColumn<String> folio = GeneratedColumn<String>(
    'folio',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clonedFromIdMeta = const VerificationMeta(
    'clonedFromId',
  );
  @override
  late final GeneratedColumn<String> clonedFromId = GeneratedColumn<String>(
    'cloned_from_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES price_lists (id)',
    ),
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    folio,
    name,
    description,
    clonedFromId,
    isDefault,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'price_lists';
  @override
  VerificationContext validateIntegrity(
    Insertable<PriceList> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('folio')) {
      context.handle(
        _folioMeta,
        folio.isAcceptableOrUnknown(data['folio']!, _folioMeta),
      );
    } else if (isInserting) {
      context.missing(_folioMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('cloned_from_id')) {
      context.handle(
        _clonedFromIdMeta,
        clonedFromId.isAcceptableOrUnknown(
          data['cloned_from_id']!,
          _clonedFromIdMeta,
        ),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PriceList map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriceList(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      folio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folio'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      clonedFromId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cloned_from_id'],
      ),
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PriceListsTable createAlias(String alias) {
    return $PriceListsTable(attachedDatabase, alias);
  }
}

class PriceList extends DataClass implements Insertable<PriceList> {
  final String id;
  final String folio;
  final String name;
  final String? description;
  final String? clonedFromId;
  final bool isDefault;
  final bool isActive;
  final String createdAt;
  final String updatedAt;
  const PriceList({
    required this.id,
    required this.folio,
    required this.name,
    this.description,
    this.clonedFromId,
    required this.isDefault,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['folio'] = Variable<String>(folio);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || clonedFromId != null) {
      map['cloned_from_id'] = Variable<String>(clonedFromId);
    }
    map['is_default'] = Variable<bool>(isDefault);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  PriceListsCompanion toCompanion(bool nullToAbsent) {
    return PriceListsCompanion(
      id: Value(id),
      folio: Value(folio),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      clonedFromId: clonedFromId == null && nullToAbsent
          ? const Value.absent()
          : Value(clonedFromId),
      isDefault: Value(isDefault),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PriceList.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriceList(
      id: serializer.fromJson<String>(json['id']),
      folio: serializer.fromJson<String>(json['folio']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      clonedFromId: serializer.fromJson<String?>(json['clonedFromId']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'folio': serializer.toJson<String>(folio),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'clonedFromId': serializer.toJson<String?>(clonedFromId),
      'isDefault': serializer.toJson<bool>(isDefault),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  PriceList copyWith({
    String? id,
    String? folio,
    String? name,
    Value<String?> description = const Value.absent(),
    Value<String?> clonedFromId = const Value.absent(),
    bool? isDefault,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
  }) => PriceList(
    id: id ?? this.id,
    folio: folio ?? this.folio,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    clonedFromId: clonedFromId.present ? clonedFromId.value : this.clonedFromId,
    isDefault: isDefault ?? this.isDefault,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PriceList copyWithCompanion(PriceListsCompanion data) {
    return PriceList(
      id: data.id.present ? data.id.value : this.id,
      folio: data.folio.present ? data.folio.value : this.folio,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      clonedFromId: data.clonedFromId.present
          ? data.clonedFromId.value
          : this.clonedFromId,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriceList(')
          ..write('id: $id, ')
          ..write('folio: $folio, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('clonedFromId: $clonedFromId, ')
          ..write('isDefault: $isDefault, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    folio,
    name,
    description,
    clonedFromId,
    isDefault,
    isActive,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceList &&
          other.id == this.id &&
          other.folio == this.folio &&
          other.name == this.name &&
          other.description == this.description &&
          other.clonedFromId == this.clonedFromId &&
          other.isDefault == this.isDefault &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PriceListsCompanion extends UpdateCompanion<PriceList> {
  final Value<String> id;
  final Value<String> folio;
  final Value<String> name;
  final Value<String?> description;
  final Value<String?> clonedFromId;
  final Value<bool> isDefault;
  final Value<bool> isActive;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const PriceListsCompanion({
    this.id = const Value.absent(),
    this.folio = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.clonedFromId = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PriceListsCompanion.insert({
    required String id,
    required String folio,
    required String name,
    this.description = const Value.absent(),
    this.clonedFromId = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.isActive = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       folio = Value(folio),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PriceList> custom({
    Expression<String>? id,
    Expression<String>? folio,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? clonedFromId,
    Expression<bool>? isDefault,
    Expression<bool>? isActive,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (folio != null) 'folio': folio,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (clonedFromId != null) 'cloned_from_id': clonedFromId,
      if (isDefault != null) 'is_default': isDefault,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PriceListsCompanion copyWith({
    Value<String>? id,
    Value<String>? folio,
    Value<String>? name,
    Value<String?>? description,
    Value<String?>? clonedFromId,
    Value<bool>? isDefault,
    Value<bool>? isActive,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return PriceListsCompanion(
      id: id ?? this.id,
      folio: folio ?? this.folio,
      name: name ?? this.name,
      description: description ?? this.description,
      clonedFromId: clonedFromId ?? this.clonedFromId,
      isDefault: isDefault ?? this.isDefault,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (folio.present) {
      map['folio'] = Variable<String>(folio.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (clonedFromId.present) {
      map['cloned_from_id'] = Variable<String>(clonedFromId.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PriceListsCompanion(')
          ..write('id: $id, ')
          ..write('folio: $folio, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('clonedFromId: $clonedFromId, ')
          ..write('isDefault: $isDefault, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PriceListItemsTable extends PriceListItems
    with TableInfo<$PriceListItemsTable, PriceListItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PriceListItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceListIdMeta = const VerificationMeta(
    'priceListId',
  );
  @override
  late final GeneratedColumn<String> priceListId = GeneratedColumn<String>(
    'price_list_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES price_lists (id)',
    ),
  );
  static const VerificationMeta _materialIdMeta = const VerificationMeta(
    'materialId',
  );
  @override
  late final GeneratedColumn<String> materialId = GeneratedColumn<String>(
    'material_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES materials (id)',
    ),
  );
  static const VerificationMeta _pricePerKgCentsMeta = const VerificationMeta(
    'pricePerKgCents',
  );
  @override
  late final GeneratedColumn<int> pricePerKgCents = GeneratedColumn<int>(
    'price_per_kg_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    priceListId,
    materialId,
    pricePerKgCents,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'price_list_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PriceListItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('price_list_id')) {
      context.handle(
        _priceListIdMeta,
        priceListId.isAcceptableOrUnknown(
          data['price_list_id']!,
          _priceListIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_priceListIdMeta);
    }
    if (data.containsKey('material_id')) {
      context.handle(
        _materialIdMeta,
        materialId.isAcceptableOrUnknown(data['material_id']!, _materialIdMeta),
      );
    } else if (isInserting) {
      context.missing(_materialIdMeta);
    }
    if (data.containsKey('price_per_kg_cents')) {
      context.handle(
        _pricePerKgCentsMeta,
        pricePerKgCents.isAcceptableOrUnknown(
          data['price_per_kg_cents']!,
          _pricePerKgCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pricePerKgCentsMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {priceListId, materialId},
  ];
  @override
  PriceListItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriceListItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      priceListId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price_list_id'],
      )!,
      materialId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material_id'],
      )!,
      pricePerKgCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_per_kg_cents'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PriceListItemsTable createAlias(String alias) {
    return $PriceListItemsTable(attachedDatabase, alias);
  }
}

class PriceListItem extends DataClass implements Insertable<PriceListItem> {
  final String id;
  final String priceListId;
  final String materialId;
  final int pricePerKgCents;
  final String createdAt;
  final String updatedAt;
  const PriceListItem({
    required this.id,
    required this.priceListId,
    required this.materialId,
    required this.pricePerKgCents,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['price_list_id'] = Variable<String>(priceListId);
    map['material_id'] = Variable<String>(materialId);
    map['price_per_kg_cents'] = Variable<int>(pricePerKgCents);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  PriceListItemsCompanion toCompanion(bool nullToAbsent) {
    return PriceListItemsCompanion(
      id: Value(id),
      priceListId: Value(priceListId),
      materialId: Value(materialId),
      pricePerKgCents: Value(pricePerKgCents),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PriceListItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriceListItem(
      id: serializer.fromJson<String>(json['id']),
      priceListId: serializer.fromJson<String>(json['priceListId']),
      materialId: serializer.fromJson<String>(json['materialId']),
      pricePerKgCents: serializer.fromJson<int>(json['pricePerKgCents']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'priceListId': serializer.toJson<String>(priceListId),
      'materialId': serializer.toJson<String>(materialId),
      'pricePerKgCents': serializer.toJson<int>(pricePerKgCents),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  PriceListItem copyWith({
    String? id,
    String? priceListId,
    String? materialId,
    int? pricePerKgCents,
    String? createdAt,
    String? updatedAt,
  }) => PriceListItem(
    id: id ?? this.id,
    priceListId: priceListId ?? this.priceListId,
    materialId: materialId ?? this.materialId,
    pricePerKgCents: pricePerKgCents ?? this.pricePerKgCents,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PriceListItem copyWithCompanion(PriceListItemsCompanion data) {
    return PriceListItem(
      id: data.id.present ? data.id.value : this.id,
      priceListId: data.priceListId.present
          ? data.priceListId.value
          : this.priceListId,
      materialId: data.materialId.present
          ? data.materialId.value
          : this.materialId,
      pricePerKgCents: data.pricePerKgCents.present
          ? data.pricePerKgCents.value
          : this.pricePerKgCents,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriceListItem(')
          ..write('id: $id, ')
          ..write('priceListId: $priceListId, ')
          ..write('materialId: $materialId, ')
          ..write('pricePerKgCents: $pricePerKgCents, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    priceListId,
    materialId,
    pricePerKgCents,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceListItem &&
          other.id == this.id &&
          other.priceListId == this.priceListId &&
          other.materialId == this.materialId &&
          other.pricePerKgCents == this.pricePerKgCents &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PriceListItemsCompanion extends UpdateCompanion<PriceListItem> {
  final Value<String> id;
  final Value<String> priceListId;
  final Value<String> materialId;
  final Value<int> pricePerKgCents;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const PriceListItemsCompanion({
    this.id = const Value.absent(),
    this.priceListId = const Value.absent(),
    this.materialId = const Value.absent(),
    this.pricePerKgCents = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PriceListItemsCompanion.insert({
    required String id,
    required String priceListId,
    required String materialId,
    required int pricePerKgCents,
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       priceListId = Value(priceListId),
       materialId = Value(materialId),
       pricePerKgCents = Value(pricePerKgCents),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PriceListItem> custom({
    Expression<String>? id,
    Expression<String>? priceListId,
    Expression<String>? materialId,
    Expression<int>? pricePerKgCents,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (priceListId != null) 'price_list_id': priceListId,
      if (materialId != null) 'material_id': materialId,
      if (pricePerKgCents != null) 'price_per_kg_cents': pricePerKgCents,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PriceListItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? priceListId,
    Value<String>? materialId,
    Value<int>? pricePerKgCents,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return PriceListItemsCompanion(
      id: id ?? this.id,
      priceListId: priceListId ?? this.priceListId,
      materialId: materialId ?? this.materialId,
      pricePerKgCents: pricePerKgCents ?? this.pricePerKgCents,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (priceListId.present) {
      map['price_list_id'] = Variable<String>(priceListId.value);
    }
    if (materialId.present) {
      map['material_id'] = Variable<String>(materialId.value);
    }
    if (pricePerKgCents.present) {
      map['price_per_kg_cents'] = Variable<int>(pricePerKgCents.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PriceListItemsCompanion(')
          ..write('id: $id, ')
          ..write('priceListId: $priceListId, ')
          ..write('materialId: $materialId, ')
          ..write('pricePerKgCents: $pricePerKgCents, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PurchaseTicketsTable extends PurchaseTickets
    with TableInfo<$PurchaseTicketsTable, PurchaseTicket> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchaseTicketsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _folioMeta = const VerificationMeta('folio');
  @override
  late final GeneratedColumn<String> folio = GeneratedColumn<String>(
    'folio',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _sellerIdMeta = const VerificationMeta(
    'sellerId',
  );
  @override
  late final GeneratedColumn<String> sellerId = GeneratedColumn<String>(
    'seller_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sellers (id)',
    ),
  );
  static const VerificationMeta _sellerNameMeta = const VerificationMeta(
    'sellerName',
  );
  @override
  late final GeneratedColumn<String> sellerName = GeneratedColumn<String>(
    'seller_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceListIdMeta = const VerificationMeta(
    'priceListId',
  );
  @override
  late final GeneratedColumn<String> priceListId = GeneratedColumn<String>(
    'price_list_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES price_lists (id)',
    ),
  );
  static const VerificationMeta _purchaseDateMeta = const VerificationMeta(
    'purchaseDate',
  );
  @override
  late final GeneratedColumn<String> purchaseDate = GeneratedColumn<String>(
    'purchase_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtotalCentsMeta = const VerificationMeta(
    'subtotalCents',
  );
  @override
  late final GeneratedColumn<int> subtotalCents = GeneratedColumn<int>(
    'subtotal_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalPayableCentsMeta = const VerificationMeta(
    'totalPayableCents',
  );
  @override
  late final GeneratedColumn<int> totalPayableCents = GeneratedColumn<int>(
    'total_payable_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalPaidCentsMeta = const VerificationMeta(
    'totalPaidCents',
  );
  @override
  late final GeneratedColumn<int> totalPaidCents = GeneratedColumn<int>(
    'total_paid_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalGrossWeightGramsMeta =
      const VerificationMeta('totalGrossWeightGrams');
  @override
  late final GeneratedColumn<int> totalGrossWeightGrams = GeneratedColumn<int>(
    'total_gross_weight_grams',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalShrinkageWeightGramsMeta =
      const VerificationMeta('totalShrinkageWeightGrams');
  @override
  late final GeneratedColumn<int> totalShrinkageWeightGrams =
      GeneratedColumn<int>(
        'total_shrinkage_weight_grams',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _totalNetWeightGramsMeta =
      const VerificationMeta('totalNetWeightGrams');
  @override
  late final GeneratedColumn<int> totalNetWeightGrams = GeneratedColumn<int>(
    'total_net_weight_grams',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _paymentMethodMeta = const VerificationMeta(
    'paymentMethod',
  );
  @override
  late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>(
    'payment_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paymentReferenceMeta = const VerificationMeta(
    'paymentReference',
  );
  @override
  late final GeneratedColumn<String> paymentReference = GeneratedColumn<String>(
    'payment_reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paidAtMeta = const VerificationMeta('paidAt');
  @override
  late final GeneratedColumn<String> paidAt = GeneratedColumn<String>(
    'paid_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cancelledAtMeta = const VerificationMeta(
    'cancelledAt',
  );
  @override
  late final GeneratedColumn<String> cancelledAt = GeneratedColumn<String>(
    'cancelled_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    folio,
    sellerId,
    sellerName,
    priceListId,
    purchaseDate,
    subtotalCents,
    totalPayableCents,
    totalPaidCents,
    totalGrossWeightGrams,
    totalShrinkageWeightGrams,
    totalNetWeightGrams,
    paymentMethod,
    paymentReference,
    status,
    notes,
    createdAt,
    paidAt,
    cancelledAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchase_tickets';
  @override
  VerificationContext validateIntegrity(
    Insertable<PurchaseTicket> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('folio')) {
      context.handle(
        _folioMeta,
        folio.isAcceptableOrUnknown(data['folio']!, _folioMeta),
      );
    } else if (isInserting) {
      context.missing(_folioMeta);
    }
    if (data.containsKey('seller_id')) {
      context.handle(
        _sellerIdMeta,
        sellerId.isAcceptableOrUnknown(data['seller_id']!, _sellerIdMeta),
      );
    }
    if (data.containsKey('seller_name')) {
      context.handle(
        _sellerNameMeta,
        sellerName.isAcceptableOrUnknown(data['seller_name']!, _sellerNameMeta),
      );
    }
    if (data.containsKey('price_list_id')) {
      context.handle(
        _priceListIdMeta,
        priceListId.isAcceptableOrUnknown(
          data['price_list_id']!,
          _priceListIdMeta,
        ),
      );
    }
    if (data.containsKey('purchase_date')) {
      context.handle(
        _purchaseDateMeta,
        purchaseDate.isAcceptableOrUnknown(
          data['purchase_date']!,
          _purchaseDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_purchaseDateMeta);
    }
    if (data.containsKey('subtotal_cents')) {
      context.handle(
        _subtotalCentsMeta,
        subtotalCents.isAcceptableOrUnknown(
          data['subtotal_cents']!,
          _subtotalCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subtotalCentsMeta);
    }
    if (data.containsKey('total_payable_cents')) {
      context.handle(
        _totalPayableCentsMeta,
        totalPayableCents.isAcceptableOrUnknown(
          data['total_payable_cents']!,
          _totalPayableCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalPayableCentsMeta);
    }
    if (data.containsKey('total_paid_cents')) {
      context.handle(
        _totalPaidCentsMeta,
        totalPaidCents.isAcceptableOrUnknown(
          data['total_paid_cents']!,
          _totalPaidCentsMeta,
        ),
      );
    }
    if (data.containsKey('total_gross_weight_grams')) {
      context.handle(
        _totalGrossWeightGramsMeta,
        totalGrossWeightGrams.isAcceptableOrUnknown(
          data['total_gross_weight_grams']!,
          _totalGrossWeightGramsMeta,
        ),
      );
    }
    if (data.containsKey('total_shrinkage_weight_grams')) {
      context.handle(
        _totalShrinkageWeightGramsMeta,
        totalShrinkageWeightGrams.isAcceptableOrUnknown(
          data['total_shrinkage_weight_grams']!,
          _totalShrinkageWeightGramsMeta,
        ),
      );
    }
    if (data.containsKey('total_net_weight_grams')) {
      context.handle(
        _totalNetWeightGramsMeta,
        totalNetWeightGrams.isAcceptableOrUnknown(
          data['total_net_weight_grams']!,
          _totalNetWeightGramsMeta,
        ),
      );
    }
    if (data.containsKey('payment_method')) {
      context.handle(
        _paymentMethodMeta,
        paymentMethod.isAcceptableOrUnknown(
          data['payment_method']!,
          _paymentMethodMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_paymentMethodMeta);
    }
    if (data.containsKey('payment_reference')) {
      context.handle(
        _paymentReferenceMeta,
        paymentReference.isAcceptableOrUnknown(
          data['payment_reference']!,
          _paymentReferenceMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('paid_at')) {
      context.handle(
        _paidAtMeta,
        paidAt.isAcceptableOrUnknown(data['paid_at']!, _paidAtMeta),
      );
    }
    if (data.containsKey('cancelled_at')) {
      context.handle(
        _cancelledAtMeta,
        cancelledAt.isAcceptableOrUnknown(
          data['cancelled_at']!,
          _cancelledAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PurchaseTicket map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PurchaseTicket(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      folio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folio'],
      )!,
      sellerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seller_id'],
      ),
      sellerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seller_name'],
      ),
      priceListId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price_list_id'],
      ),
      purchaseDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purchase_date'],
      )!,
      subtotalCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subtotal_cents'],
      )!,
      totalPayableCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_payable_cents'],
      )!,
      totalPaidCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_paid_cents'],
      )!,
      totalGrossWeightGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_gross_weight_grams'],
      )!,
      totalShrinkageWeightGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_shrinkage_weight_grams'],
      )!,
      totalNetWeightGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_net_weight_grams'],
      )!,
      paymentMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_method'],
      )!,
      paymentReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_reference'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      paidAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paid_at'],
      ),
      cancelledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cancelled_at'],
      ),
    );
  }

  @override
  $PurchaseTicketsTable createAlias(String alias) {
    return $PurchaseTicketsTable(attachedDatabase, alias);
  }
}

class PurchaseTicket extends DataClass implements Insertable<PurchaseTicket> {
  final String id;
  final String folio;
  final String? sellerId;
  final String? sellerName;
  final String? priceListId;
  final String purchaseDate;
  final int subtotalCents;
  final int totalPayableCents;
  final int totalPaidCents;
  final int totalGrossWeightGrams;
  final int totalShrinkageWeightGrams;
  final int totalNetWeightGrams;
  final String paymentMethod;
  final String? paymentReference;
  final String status;
  final String? notes;
  final String createdAt;
  final String? paidAt;
  final String? cancelledAt;
  const PurchaseTicket({
    required this.id,
    required this.folio,
    this.sellerId,
    this.sellerName,
    this.priceListId,
    required this.purchaseDate,
    required this.subtotalCents,
    required this.totalPayableCents,
    required this.totalPaidCents,
    required this.totalGrossWeightGrams,
    required this.totalShrinkageWeightGrams,
    required this.totalNetWeightGrams,
    required this.paymentMethod,
    this.paymentReference,
    required this.status,
    this.notes,
    required this.createdAt,
    this.paidAt,
    this.cancelledAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['folio'] = Variable<String>(folio);
    if (!nullToAbsent || sellerId != null) {
      map['seller_id'] = Variable<String>(sellerId);
    }
    if (!nullToAbsent || sellerName != null) {
      map['seller_name'] = Variable<String>(sellerName);
    }
    if (!nullToAbsent || priceListId != null) {
      map['price_list_id'] = Variable<String>(priceListId);
    }
    map['purchase_date'] = Variable<String>(purchaseDate);
    map['subtotal_cents'] = Variable<int>(subtotalCents);
    map['total_payable_cents'] = Variable<int>(totalPayableCents);
    map['total_paid_cents'] = Variable<int>(totalPaidCents);
    map['total_gross_weight_grams'] = Variable<int>(totalGrossWeightGrams);
    map['total_shrinkage_weight_grams'] = Variable<int>(
      totalShrinkageWeightGrams,
    );
    map['total_net_weight_grams'] = Variable<int>(totalNetWeightGrams);
    map['payment_method'] = Variable<String>(paymentMethod);
    if (!nullToAbsent || paymentReference != null) {
      map['payment_reference'] = Variable<String>(paymentReference);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || paidAt != null) {
      map['paid_at'] = Variable<String>(paidAt);
    }
    if (!nullToAbsent || cancelledAt != null) {
      map['cancelled_at'] = Variable<String>(cancelledAt);
    }
    return map;
  }

  PurchaseTicketsCompanion toCompanion(bool nullToAbsent) {
    return PurchaseTicketsCompanion(
      id: Value(id),
      folio: Value(folio),
      sellerId: sellerId == null && nullToAbsent
          ? const Value.absent()
          : Value(sellerId),
      sellerName: sellerName == null && nullToAbsent
          ? const Value.absent()
          : Value(sellerName),
      priceListId: priceListId == null && nullToAbsent
          ? const Value.absent()
          : Value(priceListId),
      purchaseDate: Value(purchaseDate),
      subtotalCents: Value(subtotalCents),
      totalPayableCents: Value(totalPayableCents),
      totalPaidCents: Value(totalPaidCents),
      totalGrossWeightGrams: Value(totalGrossWeightGrams),
      totalShrinkageWeightGrams: Value(totalShrinkageWeightGrams),
      totalNetWeightGrams: Value(totalNetWeightGrams),
      paymentMethod: Value(paymentMethod),
      paymentReference: paymentReference == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentReference),
      status: Value(status),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      paidAt: paidAt == null && nullToAbsent
          ? const Value.absent()
          : Value(paidAt),
      cancelledAt: cancelledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(cancelledAt),
    );
  }

  factory PurchaseTicket.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PurchaseTicket(
      id: serializer.fromJson<String>(json['id']),
      folio: serializer.fromJson<String>(json['folio']),
      sellerId: serializer.fromJson<String?>(json['sellerId']),
      sellerName: serializer.fromJson<String?>(json['sellerName']),
      priceListId: serializer.fromJson<String?>(json['priceListId']),
      purchaseDate: serializer.fromJson<String>(json['purchaseDate']),
      subtotalCents: serializer.fromJson<int>(json['subtotalCents']),
      totalPayableCents: serializer.fromJson<int>(json['totalPayableCents']),
      totalPaidCents: serializer.fromJson<int>(json['totalPaidCents']),
      totalGrossWeightGrams: serializer.fromJson<int>(
        json['totalGrossWeightGrams'],
      ),
      totalShrinkageWeightGrams: serializer.fromJson<int>(
        json['totalShrinkageWeightGrams'],
      ),
      totalNetWeightGrams: serializer.fromJson<int>(
        json['totalNetWeightGrams'],
      ),
      paymentMethod: serializer.fromJson<String>(json['paymentMethod']),
      paymentReference: serializer.fromJson<String?>(json['paymentReference']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      paidAt: serializer.fromJson<String?>(json['paidAt']),
      cancelledAt: serializer.fromJson<String?>(json['cancelledAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'folio': serializer.toJson<String>(folio),
      'sellerId': serializer.toJson<String?>(sellerId),
      'sellerName': serializer.toJson<String?>(sellerName),
      'priceListId': serializer.toJson<String?>(priceListId),
      'purchaseDate': serializer.toJson<String>(purchaseDate),
      'subtotalCents': serializer.toJson<int>(subtotalCents),
      'totalPayableCents': serializer.toJson<int>(totalPayableCents),
      'totalPaidCents': serializer.toJson<int>(totalPaidCents),
      'totalGrossWeightGrams': serializer.toJson<int>(totalGrossWeightGrams),
      'totalShrinkageWeightGrams': serializer.toJson<int>(
        totalShrinkageWeightGrams,
      ),
      'totalNetWeightGrams': serializer.toJson<int>(totalNetWeightGrams),
      'paymentMethod': serializer.toJson<String>(paymentMethod),
      'paymentReference': serializer.toJson<String?>(paymentReference),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'paidAt': serializer.toJson<String?>(paidAt),
      'cancelledAt': serializer.toJson<String?>(cancelledAt),
    };
  }

  PurchaseTicket copyWith({
    String? id,
    String? folio,
    Value<String?> sellerId = const Value.absent(),
    Value<String?> sellerName = const Value.absent(),
    Value<String?> priceListId = const Value.absent(),
    String? purchaseDate,
    int? subtotalCents,
    int? totalPayableCents,
    int? totalPaidCents,
    int? totalGrossWeightGrams,
    int? totalShrinkageWeightGrams,
    int? totalNetWeightGrams,
    String? paymentMethod,
    Value<String?> paymentReference = const Value.absent(),
    String? status,
    Value<String?> notes = const Value.absent(),
    String? createdAt,
    Value<String?> paidAt = const Value.absent(),
    Value<String?> cancelledAt = const Value.absent(),
  }) => PurchaseTicket(
    id: id ?? this.id,
    folio: folio ?? this.folio,
    sellerId: sellerId.present ? sellerId.value : this.sellerId,
    sellerName: sellerName.present ? sellerName.value : this.sellerName,
    priceListId: priceListId.present ? priceListId.value : this.priceListId,
    purchaseDate: purchaseDate ?? this.purchaseDate,
    subtotalCents: subtotalCents ?? this.subtotalCents,
    totalPayableCents: totalPayableCents ?? this.totalPayableCents,
    totalPaidCents: totalPaidCents ?? this.totalPaidCents,
    totalGrossWeightGrams: totalGrossWeightGrams ?? this.totalGrossWeightGrams,
    totalShrinkageWeightGrams:
        totalShrinkageWeightGrams ?? this.totalShrinkageWeightGrams,
    totalNetWeightGrams: totalNetWeightGrams ?? this.totalNetWeightGrams,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    paymentReference: paymentReference.present
        ? paymentReference.value
        : this.paymentReference,
    status: status ?? this.status,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    paidAt: paidAt.present ? paidAt.value : this.paidAt,
    cancelledAt: cancelledAt.present ? cancelledAt.value : this.cancelledAt,
  );
  PurchaseTicket copyWithCompanion(PurchaseTicketsCompanion data) {
    return PurchaseTicket(
      id: data.id.present ? data.id.value : this.id,
      folio: data.folio.present ? data.folio.value : this.folio,
      sellerId: data.sellerId.present ? data.sellerId.value : this.sellerId,
      sellerName: data.sellerName.present
          ? data.sellerName.value
          : this.sellerName,
      priceListId: data.priceListId.present
          ? data.priceListId.value
          : this.priceListId,
      purchaseDate: data.purchaseDate.present
          ? data.purchaseDate.value
          : this.purchaseDate,
      subtotalCents: data.subtotalCents.present
          ? data.subtotalCents.value
          : this.subtotalCents,
      totalPayableCents: data.totalPayableCents.present
          ? data.totalPayableCents.value
          : this.totalPayableCents,
      totalPaidCents: data.totalPaidCents.present
          ? data.totalPaidCents.value
          : this.totalPaidCents,
      totalGrossWeightGrams: data.totalGrossWeightGrams.present
          ? data.totalGrossWeightGrams.value
          : this.totalGrossWeightGrams,
      totalShrinkageWeightGrams: data.totalShrinkageWeightGrams.present
          ? data.totalShrinkageWeightGrams.value
          : this.totalShrinkageWeightGrams,
      totalNetWeightGrams: data.totalNetWeightGrams.present
          ? data.totalNetWeightGrams.value
          : this.totalNetWeightGrams,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      paymentReference: data.paymentReference.present
          ? data.paymentReference.value
          : this.paymentReference,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
      cancelledAt: data.cancelledAt.present
          ? data.cancelledAt.value
          : this.cancelledAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseTicket(')
          ..write('id: $id, ')
          ..write('folio: $folio, ')
          ..write('sellerId: $sellerId, ')
          ..write('sellerName: $sellerName, ')
          ..write('priceListId: $priceListId, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('subtotalCents: $subtotalCents, ')
          ..write('totalPayableCents: $totalPayableCents, ')
          ..write('totalPaidCents: $totalPaidCents, ')
          ..write('totalGrossWeightGrams: $totalGrossWeightGrams, ')
          ..write('totalShrinkageWeightGrams: $totalShrinkageWeightGrams, ')
          ..write('totalNetWeightGrams: $totalNetWeightGrams, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('paymentReference: $paymentReference, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('paidAt: $paidAt, ')
          ..write('cancelledAt: $cancelledAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    folio,
    sellerId,
    sellerName,
    priceListId,
    purchaseDate,
    subtotalCents,
    totalPayableCents,
    totalPaidCents,
    totalGrossWeightGrams,
    totalShrinkageWeightGrams,
    totalNetWeightGrams,
    paymentMethod,
    paymentReference,
    status,
    notes,
    createdAt,
    paidAt,
    cancelledAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchaseTicket &&
          other.id == this.id &&
          other.folio == this.folio &&
          other.sellerId == this.sellerId &&
          other.sellerName == this.sellerName &&
          other.priceListId == this.priceListId &&
          other.purchaseDate == this.purchaseDate &&
          other.subtotalCents == this.subtotalCents &&
          other.totalPayableCents == this.totalPayableCents &&
          other.totalPaidCents == this.totalPaidCents &&
          other.totalGrossWeightGrams == this.totalGrossWeightGrams &&
          other.totalShrinkageWeightGrams == this.totalShrinkageWeightGrams &&
          other.totalNetWeightGrams == this.totalNetWeightGrams &&
          other.paymentMethod == this.paymentMethod &&
          other.paymentReference == this.paymentReference &&
          other.status == this.status &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.paidAt == this.paidAt &&
          other.cancelledAt == this.cancelledAt);
}

class PurchaseTicketsCompanion extends UpdateCompanion<PurchaseTicket> {
  final Value<String> id;
  final Value<String> folio;
  final Value<String?> sellerId;
  final Value<String?> sellerName;
  final Value<String?> priceListId;
  final Value<String> purchaseDate;
  final Value<int> subtotalCents;
  final Value<int> totalPayableCents;
  final Value<int> totalPaidCents;
  final Value<int> totalGrossWeightGrams;
  final Value<int> totalShrinkageWeightGrams;
  final Value<int> totalNetWeightGrams;
  final Value<String> paymentMethod;
  final Value<String?> paymentReference;
  final Value<String> status;
  final Value<String?> notes;
  final Value<String> createdAt;
  final Value<String?> paidAt;
  final Value<String?> cancelledAt;
  final Value<int> rowid;
  const PurchaseTicketsCompanion({
    this.id = const Value.absent(),
    this.folio = const Value.absent(),
    this.sellerId = const Value.absent(),
    this.sellerName = const Value.absent(),
    this.priceListId = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.subtotalCents = const Value.absent(),
    this.totalPayableCents = const Value.absent(),
    this.totalPaidCents = const Value.absent(),
    this.totalGrossWeightGrams = const Value.absent(),
    this.totalShrinkageWeightGrams = const Value.absent(),
    this.totalNetWeightGrams = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.paymentReference = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PurchaseTicketsCompanion.insert({
    required String id,
    required String folio,
    this.sellerId = const Value.absent(),
    this.sellerName = const Value.absent(),
    this.priceListId = const Value.absent(),
    required String purchaseDate,
    required int subtotalCents,
    required int totalPayableCents,
    this.totalPaidCents = const Value.absent(),
    this.totalGrossWeightGrams = const Value.absent(),
    this.totalShrinkageWeightGrams = const Value.absent(),
    this.totalNetWeightGrams = const Value.absent(),
    required String paymentMethod,
    this.paymentReference = const Value.absent(),
    required String status,
    this.notes = const Value.absent(),
    required String createdAt,
    this.paidAt = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       folio = Value(folio),
       purchaseDate = Value(purchaseDate),
       subtotalCents = Value(subtotalCents),
       totalPayableCents = Value(totalPayableCents),
       paymentMethod = Value(paymentMethod),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<PurchaseTicket> custom({
    Expression<String>? id,
    Expression<String>? folio,
    Expression<String>? sellerId,
    Expression<String>? sellerName,
    Expression<String>? priceListId,
    Expression<String>? purchaseDate,
    Expression<int>? subtotalCents,
    Expression<int>? totalPayableCents,
    Expression<int>? totalPaidCents,
    Expression<int>? totalGrossWeightGrams,
    Expression<int>? totalShrinkageWeightGrams,
    Expression<int>? totalNetWeightGrams,
    Expression<String>? paymentMethod,
    Expression<String>? paymentReference,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? paidAt,
    Expression<String>? cancelledAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (folio != null) 'folio': folio,
      if (sellerId != null) 'seller_id': sellerId,
      if (sellerName != null) 'seller_name': sellerName,
      if (priceListId != null) 'price_list_id': priceListId,
      if (purchaseDate != null) 'purchase_date': purchaseDate,
      if (subtotalCents != null) 'subtotal_cents': subtotalCents,
      if (totalPayableCents != null) 'total_payable_cents': totalPayableCents,
      if (totalPaidCents != null) 'total_paid_cents': totalPaidCents,
      if (totalGrossWeightGrams != null)
        'total_gross_weight_grams': totalGrossWeightGrams,
      if (totalShrinkageWeightGrams != null)
        'total_shrinkage_weight_grams': totalShrinkageWeightGrams,
      if (totalNetWeightGrams != null)
        'total_net_weight_grams': totalNetWeightGrams,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (paymentReference != null) 'payment_reference': paymentReference,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (paidAt != null) 'paid_at': paidAt,
      if (cancelledAt != null) 'cancelled_at': cancelledAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PurchaseTicketsCompanion copyWith({
    Value<String>? id,
    Value<String>? folio,
    Value<String?>? sellerId,
    Value<String?>? sellerName,
    Value<String?>? priceListId,
    Value<String>? purchaseDate,
    Value<int>? subtotalCents,
    Value<int>? totalPayableCents,
    Value<int>? totalPaidCents,
    Value<int>? totalGrossWeightGrams,
    Value<int>? totalShrinkageWeightGrams,
    Value<int>? totalNetWeightGrams,
    Value<String>? paymentMethod,
    Value<String?>? paymentReference,
    Value<String>? status,
    Value<String?>? notes,
    Value<String>? createdAt,
    Value<String?>? paidAt,
    Value<String?>? cancelledAt,
    Value<int>? rowid,
  }) {
    return PurchaseTicketsCompanion(
      id: id ?? this.id,
      folio: folio ?? this.folio,
      sellerId: sellerId ?? this.sellerId,
      sellerName: sellerName ?? this.sellerName,
      priceListId: priceListId ?? this.priceListId,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      subtotalCents: subtotalCents ?? this.subtotalCents,
      totalPayableCents: totalPayableCents ?? this.totalPayableCents,
      totalPaidCents: totalPaidCents ?? this.totalPaidCents,
      totalGrossWeightGrams:
          totalGrossWeightGrams ?? this.totalGrossWeightGrams,
      totalShrinkageWeightGrams:
          totalShrinkageWeightGrams ?? this.totalShrinkageWeightGrams,
      totalNetWeightGrams: totalNetWeightGrams ?? this.totalNetWeightGrams,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentReference: paymentReference ?? this.paymentReference,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      paidAt: paidAt ?? this.paidAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (folio.present) {
      map['folio'] = Variable<String>(folio.value);
    }
    if (sellerId.present) {
      map['seller_id'] = Variable<String>(sellerId.value);
    }
    if (sellerName.present) {
      map['seller_name'] = Variable<String>(sellerName.value);
    }
    if (priceListId.present) {
      map['price_list_id'] = Variable<String>(priceListId.value);
    }
    if (purchaseDate.present) {
      map['purchase_date'] = Variable<String>(purchaseDate.value);
    }
    if (subtotalCents.present) {
      map['subtotal_cents'] = Variable<int>(subtotalCents.value);
    }
    if (totalPayableCents.present) {
      map['total_payable_cents'] = Variable<int>(totalPayableCents.value);
    }
    if (totalPaidCents.present) {
      map['total_paid_cents'] = Variable<int>(totalPaidCents.value);
    }
    if (totalGrossWeightGrams.present) {
      map['total_gross_weight_grams'] = Variable<int>(
        totalGrossWeightGrams.value,
      );
    }
    if (totalShrinkageWeightGrams.present) {
      map['total_shrinkage_weight_grams'] = Variable<int>(
        totalShrinkageWeightGrams.value,
      );
    }
    if (totalNetWeightGrams.present) {
      map['total_net_weight_grams'] = Variable<int>(totalNetWeightGrams.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(paymentMethod.value);
    }
    if (paymentReference.present) {
      map['payment_reference'] = Variable<String>(paymentReference.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (paidAt.present) {
      map['paid_at'] = Variable<String>(paidAt.value);
    }
    if (cancelledAt.present) {
      map['cancelled_at'] = Variable<String>(cancelledAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseTicketsCompanion(')
          ..write('id: $id, ')
          ..write('folio: $folio, ')
          ..write('sellerId: $sellerId, ')
          ..write('sellerName: $sellerName, ')
          ..write('priceListId: $priceListId, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('subtotalCents: $subtotalCents, ')
          ..write('totalPayableCents: $totalPayableCents, ')
          ..write('totalPaidCents: $totalPaidCents, ')
          ..write('totalGrossWeightGrams: $totalGrossWeightGrams, ')
          ..write('totalShrinkageWeightGrams: $totalShrinkageWeightGrams, ')
          ..write('totalNetWeightGrams: $totalNetWeightGrams, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('paymentReference: $paymentReference, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('paidAt: $paidAt, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PurchaseTicketItemsTable extends PurchaseTicketItems
    with TableInfo<$PurchaseTicketItemsTable, PurchaseTicketItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchaseTicketItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _purchaseTicketIdMeta = const VerificationMeta(
    'purchaseTicketId',
  );
  @override
  late final GeneratedColumn<String> purchaseTicketId = GeneratedColumn<String>(
    'purchase_ticket_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES purchase_tickets (id)',
    ),
  );
  static const VerificationMeta _materialIdMeta = const VerificationMeta(
    'materialId',
  );
  @override
  late final GeneratedColumn<String> materialId = GeneratedColumn<String>(
    'material_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES materials (id)',
    ),
  );
  static const VerificationMeta _materialCodeMeta = const VerificationMeta(
    'materialCode',
  );
  @override
  late final GeneratedColumn<String> materialCode = GeneratedColumn<String>(
    'material_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _materialNameMeta = const VerificationMeta(
    'materialName',
  );
  @override
  late final GeneratedColumn<String> materialName = GeneratedColumn<String>(
    'material_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _classificationIdMeta = const VerificationMeta(
    'classificationId',
  );
  @override
  late final GeneratedColumn<String> classificationId = GeneratedColumn<String>(
    'classification_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _classificationNameMeta =
      const VerificationMeta('classificationName');
  @override
  late final GeneratedColumn<String> classificationName =
      GeneratedColumn<String>(
        'classification_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _qualityLabelMeta = const VerificationMeta(
    'qualityLabel',
  );
  @override
  late final GeneratedColumn<String> qualityLabel = GeneratedColumn<String>(
    'quality_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _grossWeightGramsMeta = const VerificationMeta(
    'grossWeightGrams',
  );
  @override
  late final GeneratedColumn<int> grossWeightGrams = GeneratedColumn<int>(
    'gross_weight_grams',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tareWeightGramsMeta = const VerificationMeta(
    'tareWeightGrams',
  );
  @override
  late final GeneratedColumn<int> tareWeightGrams = GeneratedColumn<int>(
    'tare_weight_grams',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _shrinkageTypeMeta = const VerificationMeta(
    'shrinkageType',
  );
  @override
  late final GeneratedColumn<String> shrinkageType = GeneratedColumn<String>(
    'shrinkage_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shrinkagePctBasisPointsMeta =
      const VerificationMeta('shrinkagePctBasisPoints');
  @override
  late final GeneratedColumn<int> shrinkagePctBasisPoints =
      GeneratedColumn<int>(
        'shrinkage_pct_basis_points',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _shrinkageWeightGramsMeta =
      const VerificationMeta('shrinkageWeightGrams');
  @override
  late final GeneratedColumn<int> shrinkageWeightGrams = GeneratedColumn<int>(
    'shrinkage_weight_grams',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _netWeightGramsMeta = const VerificationMeta(
    'netWeightGrams',
  );
  @override
  late final GeneratedColumn<int> netWeightGrams = GeneratedColumn<int>(
    'net_weight_grams',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pricePerKgCentsMeta = const VerificationMeta(
    'pricePerKgCents',
  );
  @override
  late final GeneratedColumn<int> pricePerKgCents = GeneratedColumn<int>(
    'price_per_kg_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lineTotalCentsMeta = const VerificationMeta(
    'lineTotalCents',
  );
  @override
  late final GeneratedColumn<int> lineTotalCents = GeneratedColumn<int>(
    'line_total_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qualityNotesMeta = const VerificationMeta(
    'qualityNotes',
  );
  @override
  late final GeneratedColumn<String> qualityNotes = GeneratedColumn<String>(
    'quality_notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    purchaseTicketId,
    materialId,
    materialCode,
    materialName,
    classificationId,
    classificationName,
    qualityLabel,
    grossWeightGrams,
    tareWeightGrams,
    shrinkageType,
    shrinkagePctBasisPoints,
    shrinkageWeightGrams,
    netWeightGrams,
    pricePerKgCents,
    lineTotalCents,
    qualityNotes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchase_ticket_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PurchaseTicketItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('purchase_ticket_id')) {
      context.handle(
        _purchaseTicketIdMeta,
        purchaseTicketId.isAcceptableOrUnknown(
          data['purchase_ticket_id']!,
          _purchaseTicketIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_purchaseTicketIdMeta);
    }
    if (data.containsKey('material_id')) {
      context.handle(
        _materialIdMeta,
        materialId.isAcceptableOrUnknown(data['material_id']!, _materialIdMeta),
      );
    } else if (isInserting) {
      context.missing(_materialIdMeta);
    }
    if (data.containsKey('material_code')) {
      context.handle(
        _materialCodeMeta,
        materialCode.isAcceptableOrUnknown(
          data['material_code']!,
          _materialCodeMeta,
        ),
      );
    }
    if (data.containsKey('material_name')) {
      context.handle(
        _materialNameMeta,
        materialName.isAcceptableOrUnknown(
          data['material_name']!,
          _materialNameMeta,
        ),
      );
    }
    if (data.containsKey('classification_id')) {
      context.handle(
        _classificationIdMeta,
        classificationId.isAcceptableOrUnknown(
          data['classification_id']!,
          _classificationIdMeta,
        ),
      );
    }
    if (data.containsKey('classification_name')) {
      context.handle(
        _classificationNameMeta,
        classificationName.isAcceptableOrUnknown(
          data['classification_name']!,
          _classificationNameMeta,
        ),
      );
    }
    if (data.containsKey('quality_label')) {
      context.handle(
        _qualityLabelMeta,
        qualityLabel.isAcceptableOrUnknown(
          data['quality_label']!,
          _qualityLabelMeta,
        ),
      );
    }
    if (data.containsKey('gross_weight_grams')) {
      context.handle(
        _grossWeightGramsMeta,
        grossWeightGrams.isAcceptableOrUnknown(
          data['gross_weight_grams']!,
          _grossWeightGramsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_grossWeightGramsMeta);
    }
    if (data.containsKey('tare_weight_grams')) {
      context.handle(
        _tareWeightGramsMeta,
        tareWeightGrams.isAcceptableOrUnknown(
          data['tare_weight_grams']!,
          _tareWeightGramsMeta,
        ),
      );
    }
    if (data.containsKey('shrinkage_type')) {
      context.handle(
        _shrinkageTypeMeta,
        shrinkageType.isAcceptableOrUnknown(
          data['shrinkage_type']!,
          _shrinkageTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_shrinkageTypeMeta);
    }
    if (data.containsKey('shrinkage_pct_basis_points')) {
      context.handle(
        _shrinkagePctBasisPointsMeta,
        shrinkagePctBasisPoints.isAcceptableOrUnknown(
          data['shrinkage_pct_basis_points']!,
          _shrinkagePctBasisPointsMeta,
        ),
      );
    }
    if (data.containsKey('shrinkage_weight_grams')) {
      context.handle(
        _shrinkageWeightGramsMeta,
        shrinkageWeightGrams.isAcceptableOrUnknown(
          data['shrinkage_weight_grams']!,
          _shrinkageWeightGramsMeta,
        ),
      );
    }
    if (data.containsKey('net_weight_grams')) {
      context.handle(
        _netWeightGramsMeta,
        netWeightGrams.isAcceptableOrUnknown(
          data['net_weight_grams']!,
          _netWeightGramsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_netWeightGramsMeta);
    }
    if (data.containsKey('price_per_kg_cents')) {
      context.handle(
        _pricePerKgCentsMeta,
        pricePerKgCents.isAcceptableOrUnknown(
          data['price_per_kg_cents']!,
          _pricePerKgCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pricePerKgCentsMeta);
    }
    if (data.containsKey('line_total_cents')) {
      context.handle(
        _lineTotalCentsMeta,
        lineTotalCents.isAcceptableOrUnknown(
          data['line_total_cents']!,
          _lineTotalCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lineTotalCentsMeta);
    }
    if (data.containsKey('quality_notes')) {
      context.handle(
        _qualityNotesMeta,
        qualityNotes.isAcceptableOrUnknown(
          data['quality_notes']!,
          _qualityNotesMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PurchaseTicketItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PurchaseTicketItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      purchaseTicketId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purchase_ticket_id'],
      )!,
      materialId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material_id'],
      )!,
      materialCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material_code'],
      ),
      materialName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material_name'],
      )!,
      classificationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}classification_id'],
      ),
      classificationName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}classification_name'],
      ),
      qualityLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quality_label'],
      ),
      grossWeightGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gross_weight_grams'],
      )!,
      tareWeightGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tare_weight_grams'],
      )!,
      shrinkageType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shrinkage_type'],
      )!,
      shrinkagePctBasisPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shrinkage_pct_basis_points'],
      ),
      shrinkageWeightGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shrinkage_weight_grams'],
      )!,
      netWeightGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}net_weight_grams'],
      )!,
      pricePerKgCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_per_kg_cents'],
      )!,
      lineTotalCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_total_cents'],
      )!,
      qualityNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quality_notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PurchaseTicketItemsTable createAlias(String alias) {
    return $PurchaseTicketItemsTable(attachedDatabase, alias);
  }
}

class PurchaseTicketItem extends DataClass
    implements Insertable<PurchaseTicketItem> {
  final String id;
  final String purchaseTicketId;
  final String materialId;
  final String? materialCode;
  final String materialName;
  final String? classificationId;
  final String? classificationName;
  final String? qualityLabel;
  final int grossWeightGrams;
  final int tareWeightGrams;
  final String shrinkageType;
  final int? shrinkagePctBasisPoints;
  final int shrinkageWeightGrams;
  final int netWeightGrams;
  final int pricePerKgCents;
  final int lineTotalCents;
  final String? qualityNotes;
  final String createdAt;
  const PurchaseTicketItem({
    required this.id,
    required this.purchaseTicketId,
    required this.materialId,
    this.materialCode,
    required this.materialName,
    this.classificationId,
    this.classificationName,
    this.qualityLabel,
    required this.grossWeightGrams,
    required this.tareWeightGrams,
    required this.shrinkageType,
    this.shrinkagePctBasisPoints,
    required this.shrinkageWeightGrams,
    required this.netWeightGrams,
    required this.pricePerKgCents,
    required this.lineTotalCents,
    this.qualityNotes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['purchase_ticket_id'] = Variable<String>(purchaseTicketId);
    map['material_id'] = Variable<String>(materialId);
    if (!nullToAbsent || materialCode != null) {
      map['material_code'] = Variable<String>(materialCode);
    }
    map['material_name'] = Variable<String>(materialName);
    if (!nullToAbsent || classificationId != null) {
      map['classification_id'] = Variable<String>(classificationId);
    }
    if (!nullToAbsent || classificationName != null) {
      map['classification_name'] = Variable<String>(classificationName);
    }
    if (!nullToAbsent || qualityLabel != null) {
      map['quality_label'] = Variable<String>(qualityLabel);
    }
    map['gross_weight_grams'] = Variable<int>(grossWeightGrams);
    map['tare_weight_grams'] = Variable<int>(tareWeightGrams);
    map['shrinkage_type'] = Variable<String>(shrinkageType);
    if (!nullToAbsent || shrinkagePctBasisPoints != null) {
      map['shrinkage_pct_basis_points'] = Variable<int>(
        shrinkagePctBasisPoints,
      );
    }
    map['shrinkage_weight_grams'] = Variable<int>(shrinkageWeightGrams);
    map['net_weight_grams'] = Variable<int>(netWeightGrams);
    map['price_per_kg_cents'] = Variable<int>(pricePerKgCents);
    map['line_total_cents'] = Variable<int>(lineTotalCents);
    if (!nullToAbsent || qualityNotes != null) {
      map['quality_notes'] = Variable<String>(qualityNotes);
    }
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  PurchaseTicketItemsCompanion toCompanion(bool nullToAbsent) {
    return PurchaseTicketItemsCompanion(
      id: Value(id),
      purchaseTicketId: Value(purchaseTicketId),
      materialId: Value(materialId),
      materialCode: materialCode == null && nullToAbsent
          ? const Value.absent()
          : Value(materialCode),
      materialName: Value(materialName),
      classificationId: classificationId == null && nullToAbsent
          ? const Value.absent()
          : Value(classificationId),
      classificationName: classificationName == null && nullToAbsent
          ? const Value.absent()
          : Value(classificationName),
      qualityLabel: qualityLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(qualityLabel),
      grossWeightGrams: Value(grossWeightGrams),
      tareWeightGrams: Value(tareWeightGrams),
      shrinkageType: Value(shrinkageType),
      shrinkagePctBasisPoints: shrinkagePctBasisPoints == null && nullToAbsent
          ? const Value.absent()
          : Value(shrinkagePctBasisPoints),
      shrinkageWeightGrams: Value(shrinkageWeightGrams),
      netWeightGrams: Value(netWeightGrams),
      pricePerKgCents: Value(pricePerKgCents),
      lineTotalCents: Value(lineTotalCents),
      qualityNotes: qualityNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(qualityNotes),
      createdAt: Value(createdAt),
    );
  }

  factory PurchaseTicketItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PurchaseTicketItem(
      id: serializer.fromJson<String>(json['id']),
      purchaseTicketId: serializer.fromJson<String>(json['purchaseTicketId']),
      materialId: serializer.fromJson<String>(json['materialId']),
      materialCode: serializer.fromJson<String?>(json['materialCode']),
      materialName: serializer.fromJson<String>(json['materialName']),
      classificationId: serializer.fromJson<String?>(json['classificationId']),
      classificationName: serializer.fromJson<String?>(
        json['classificationName'],
      ),
      qualityLabel: serializer.fromJson<String?>(json['qualityLabel']),
      grossWeightGrams: serializer.fromJson<int>(json['grossWeightGrams']),
      tareWeightGrams: serializer.fromJson<int>(json['tareWeightGrams']),
      shrinkageType: serializer.fromJson<String>(json['shrinkageType']),
      shrinkagePctBasisPoints: serializer.fromJson<int?>(
        json['shrinkagePctBasisPoints'],
      ),
      shrinkageWeightGrams: serializer.fromJson<int>(
        json['shrinkageWeightGrams'],
      ),
      netWeightGrams: serializer.fromJson<int>(json['netWeightGrams']),
      pricePerKgCents: serializer.fromJson<int>(json['pricePerKgCents']),
      lineTotalCents: serializer.fromJson<int>(json['lineTotalCents']),
      qualityNotes: serializer.fromJson<String?>(json['qualityNotes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'purchaseTicketId': serializer.toJson<String>(purchaseTicketId),
      'materialId': serializer.toJson<String>(materialId),
      'materialCode': serializer.toJson<String?>(materialCode),
      'materialName': serializer.toJson<String>(materialName),
      'classificationId': serializer.toJson<String?>(classificationId),
      'classificationName': serializer.toJson<String?>(classificationName),
      'qualityLabel': serializer.toJson<String?>(qualityLabel),
      'grossWeightGrams': serializer.toJson<int>(grossWeightGrams),
      'tareWeightGrams': serializer.toJson<int>(tareWeightGrams),
      'shrinkageType': serializer.toJson<String>(shrinkageType),
      'shrinkagePctBasisPoints': serializer.toJson<int?>(
        shrinkagePctBasisPoints,
      ),
      'shrinkageWeightGrams': serializer.toJson<int>(shrinkageWeightGrams),
      'netWeightGrams': serializer.toJson<int>(netWeightGrams),
      'pricePerKgCents': serializer.toJson<int>(pricePerKgCents),
      'lineTotalCents': serializer.toJson<int>(lineTotalCents),
      'qualityNotes': serializer.toJson<String?>(qualityNotes),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  PurchaseTicketItem copyWith({
    String? id,
    String? purchaseTicketId,
    String? materialId,
    Value<String?> materialCode = const Value.absent(),
    String? materialName,
    Value<String?> classificationId = const Value.absent(),
    Value<String?> classificationName = const Value.absent(),
    Value<String?> qualityLabel = const Value.absent(),
    int? grossWeightGrams,
    int? tareWeightGrams,
    String? shrinkageType,
    Value<int?> shrinkagePctBasisPoints = const Value.absent(),
    int? shrinkageWeightGrams,
    int? netWeightGrams,
    int? pricePerKgCents,
    int? lineTotalCents,
    Value<String?> qualityNotes = const Value.absent(),
    String? createdAt,
  }) => PurchaseTicketItem(
    id: id ?? this.id,
    purchaseTicketId: purchaseTicketId ?? this.purchaseTicketId,
    materialId: materialId ?? this.materialId,
    materialCode: materialCode.present ? materialCode.value : this.materialCode,
    materialName: materialName ?? this.materialName,
    classificationId: classificationId.present
        ? classificationId.value
        : this.classificationId,
    classificationName: classificationName.present
        ? classificationName.value
        : this.classificationName,
    qualityLabel: qualityLabel.present ? qualityLabel.value : this.qualityLabel,
    grossWeightGrams: grossWeightGrams ?? this.grossWeightGrams,
    tareWeightGrams: tareWeightGrams ?? this.tareWeightGrams,
    shrinkageType: shrinkageType ?? this.shrinkageType,
    shrinkagePctBasisPoints: shrinkagePctBasisPoints.present
        ? shrinkagePctBasisPoints.value
        : this.shrinkagePctBasisPoints,
    shrinkageWeightGrams: shrinkageWeightGrams ?? this.shrinkageWeightGrams,
    netWeightGrams: netWeightGrams ?? this.netWeightGrams,
    pricePerKgCents: pricePerKgCents ?? this.pricePerKgCents,
    lineTotalCents: lineTotalCents ?? this.lineTotalCents,
    qualityNotes: qualityNotes.present ? qualityNotes.value : this.qualityNotes,
    createdAt: createdAt ?? this.createdAt,
  );
  PurchaseTicketItem copyWithCompanion(PurchaseTicketItemsCompanion data) {
    return PurchaseTicketItem(
      id: data.id.present ? data.id.value : this.id,
      purchaseTicketId: data.purchaseTicketId.present
          ? data.purchaseTicketId.value
          : this.purchaseTicketId,
      materialId: data.materialId.present
          ? data.materialId.value
          : this.materialId,
      materialCode: data.materialCode.present
          ? data.materialCode.value
          : this.materialCode,
      materialName: data.materialName.present
          ? data.materialName.value
          : this.materialName,
      classificationId: data.classificationId.present
          ? data.classificationId.value
          : this.classificationId,
      classificationName: data.classificationName.present
          ? data.classificationName.value
          : this.classificationName,
      qualityLabel: data.qualityLabel.present
          ? data.qualityLabel.value
          : this.qualityLabel,
      grossWeightGrams: data.grossWeightGrams.present
          ? data.grossWeightGrams.value
          : this.grossWeightGrams,
      tareWeightGrams: data.tareWeightGrams.present
          ? data.tareWeightGrams.value
          : this.tareWeightGrams,
      shrinkageType: data.shrinkageType.present
          ? data.shrinkageType.value
          : this.shrinkageType,
      shrinkagePctBasisPoints: data.shrinkagePctBasisPoints.present
          ? data.shrinkagePctBasisPoints.value
          : this.shrinkagePctBasisPoints,
      shrinkageWeightGrams: data.shrinkageWeightGrams.present
          ? data.shrinkageWeightGrams.value
          : this.shrinkageWeightGrams,
      netWeightGrams: data.netWeightGrams.present
          ? data.netWeightGrams.value
          : this.netWeightGrams,
      pricePerKgCents: data.pricePerKgCents.present
          ? data.pricePerKgCents.value
          : this.pricePerKgCents,
      lineTotalCents: data.lineTotalCents.present
          ? data.lineTotalCents.value
          : this.lineTotalCents,
      qualityNotes: data.qualityNotes.present
          ? data.qualityNotes.value
          : this.qualityNotes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseTicketItem(')
          ..write('id: $id, ')
          ..write('purchaseTicketId: $purchaseTicketId, ')
          ..write('materialId: $materialId, ')
          ..write('materialCode: $materialCode, ')
          ..write('materialName: $materialName, ')
          ..write('classificationId: $classificationId, ')
          ..write('classificationName: $classificationName, ')
          ..write('qualityLabel: $qualityLabel, ')
          ..write('grossWeightGrams: $grossWeightGrams, ')
          ..write('tareWeightGrams: $tareWeightGrams, ')
          ..write('shrinkageType: $shrinkageType, ')
          ..write('shrinkagePctBasisPoints: $shrinkagePctBasisPoints, ')
          ..write('shrinkageWeightGrams: $shrinkageWeightGrams, ')
          ..write('netWeightGrams: $netWeightGrams, ')
          ..write('pricePerKgCents: $pricePerKgCents, ')
          ..write('lineTotalCents: $lineTotalCents, ')
          ..write('qualityNotes: $qualityNotes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    purchaseTicketId,
    materialId,
    materialCode,
    materialName,
    classificationId,
    classificationName,
    qualityLabel,
    grossWeightGrams,
    tareWeightGrams,
    shrinkageType,
    shrinkagePctBasisPoints,
    shrinkageWeightGrams,
    netWeightGrams,
    pricePerKgCents,
    lineTotalCents,
    qualityNotes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchaseTicketItem &&
          other.id == this.id &&
          other.purchaseTicketId == this.purchaseTicketId &&
          other.materialId == this.materialId &&
          other.materialCode == this.materialCode &&
          other.materialName == this.materialName &&
          other.classificationId == this.classificationId &&
          other.classificationName == this.classificationName &&
          other.qualityLabel == this.qualityLabel &&
          other.grossWeightGrams == this.grossWeightGrams &&
          other.tareWeightGrams == this.tareWeightGrams &&
          other.shrinkageType == this.shrinkageType &&
          other.shrinkagePctBasisPoints == this.shrinkagePctBasisPoints &&
          other.shrinkageWeightGrams == this.shrinkageWeightGrams &&
          other.netWeightGrams == this.netWeightGrams &&
          other.pricePerKgCents == this.pricePerKgCents &&
          other.lineTotalCents == this.lineTotalCents &&
          other.qualityNotes == this.qualityNotes &&
          other.createdAt == this.createdAt);
}

class PurchaseTicketItemsCompanion extends UpdateCompanion<PurchaseTicketItem> {
  final Value<String> id;
  final Value<String> purchaseTicketId;
  final Value<String> materialId;
  final Value<String?> materialCode;
  final Value<String> materialName;
  final Value<String?> classificationId;
  final Value<String?> classificationName;
  final Value<String?> qualityLabel;
  final Value<int> grossWeightGrams;
  final Value<int> tareWeightGrams;
  final Value<String> shrinkageType;
  final Value<int?> shrinkagePctBasisPoints;
  final Value<int> shrinkageWeightGrams;
  final Value<int> netWeightGrams;
  final Value<int> pricePerKgCents;
  final Value<int> lineTotalCents;
  final Value<String?> qualityNotes;
  final Value<String> createdAt;
  final Value<int> rowid;
  const PurchaseTicketItemsCompanion({
    this.id = const Value.absent(),
    this.purchaseTicketId = const Value.absent(),
    this.materialId = const Value.absent(),
    this.materialCode = const Value.absent(),
    this.materialName = const Value.absent(),
    this.classificationId = const Value.absent(),
    this.classificationName = const Value.absent(),
    this.qualityLabel = const Value.absent(),
    this.grossWeightGrams = const Value.absent(),
    this.tareWeightGrams = const Value.absent(),
    this.shrinkageType = const Value.absent(),
    this.shrinkagePctBasisPoints = const Value.absent(),
    this.shrinkageWeightGrams = const Value.absent(),
    this.netWeightGrams = const Value.absent(),
    this.pricePerKgCents = const Value.absent(),
    this.lineTotalCents = const Value.absent(),
    this.qualityNotes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PurchaseTicketItemsCompanion.insert({
    required String id,
    required String purchaseTicketId,
    required String materialId,
    this.materialCode = const Value.absent(),
    this.materialName = const Value.absent(),
    this.classificationId = const Value.absent(),
    this.classificationName = const Value.absent(),
    this.qualityLabel = const Value.absent(),
    required int grossWeightGrams,
    this.tareWeightGrams = const Value.absent(),
    required String shrinkageType,
    this.shrinkagePctBasisPoints = const Value.absent(),
    this.shrinkageWeightGrams = const Value.absent(),
    required int netWeightGrams,
    required int pricePerKgCents,
    required int lineTotalCents,
    this.qualityNotes = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       purchaseTicketId = Value(purchaseTicketId),
       materialId = Value(materialId),
       grossWeightGrams = Value(grossWeightGrams),
       shrinkageType = Value(shrinkageType),
       netWeightGrams = Value(netWeightGrams),
       pricePerKgCents = Value(pricePerKgCents),
       lineTotalCents = Value(lineTotalCents),
       createdAt = Value(createdAt);
  static Insertable<PurchaseTicketItem> custom({
    Expression<String>? id,
    Expression<String>? purchaseTicketId,
    Expression<String>? materialId,
    Expression<String>? materialCode,
    Expression<String>? materialName,
    Expression<String>? classificationId,
    Expression<String>? classificationName,
    Expression<String>? qualityLabel,
    Expression<int>? grossWeightGrams,
    Expression<int>? tareWeightGrams,
    Expression<String>? shrinkageType,
    Expression<int>? shrinkagePctBasisPoints,
    Expression<int>? shrinkageWeightGrams,
    Expression<int>? netWeightGrams,
    Expression<int>? pricePerKgCents,
    Expression<int>? lineTotalCents,
    Expression<String>? qualityNotes,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (purchaseTicketId != null) 'purchase_ticket_id': purchaseTicketId,
      if (materialId != null) 'material_id': materialId,
      if (materialCode != null) 'material_code': materialCode,
      if (materialName != null) 'material_name': materialName,
      if (classificationId != null) 'classification_id': classificationId,
      if (classificationName != null) 'classification_name': classificationName,
      if (qualityLabel != null) 'quality_label': qualityLabel,
      if (grossWeightGrams != null) 'gross_weight_grams': grossWeightGrams,
      if (tareWeightGrams != null) 'tare_weight_grams': tareWeightGrams,
      if (shrinkageType != null) 'shrinkage_type': shrinkageType,
      if (shrinkagePctBasisPoints != null)
        'shrinkage_pct_basis_points': shrinkagePctBasisPoints,
      if (shrinkageWeightGrams != null)
        'shrinkage_weight_grams': shrinkageWeightGrams,
      if (netWeightGrams != null) 'net_weight_grams': netWeightGrams,
      if (pricePerKgCents != null) 'price_per_kg_cents': pricePerKgCents,
      if (lineTotalCents != null) 'line_total_cents': lineTotalCents,
      if (qualityNotes != null) 'quality_notes': qualityNotes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PurchaseTicketItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? purchaseTicketId,
    Value<String>? materialId,
    Value<String?>? materialCode,
    Value<String>? materialName,
    Value<String?>? classificationId,
    Value<String?>? classificationName,
    Value<String?>? qualityLabel,
    Value<int>? grossWeightGrams,
    Value<int>? tareWeightGrams,
    Value<String>? shrinkageType,
    Value<int?>? shrinkagePctBasisPoints,
    Value<int>? shrinkageWeightGrams,
    Value<int>? netWeightGrams,
    Value<int>? pricePerKgCents,
    Value<int>? lineTotalCents,
    Value<String?>? qualityNotes,
    Value<String>? createdAt,
    Value<int>? rowid,
  }) {
    return PurchaseTicketItemsCompanion(
      id: id ?? this.id,
      purchaseTicketId: purchaseTicketId ?? this.purchaseTicketId,
      materialId: materialId ?? this.materialId,
      materialCode: materialCode ?? this.materialCode,
      materialName: materialName ?? this.materialName,
      classificationId: classificationId ?? this.classificationId,
      classificationName: classificationName ?? this.classificationName,
      qualityLabel: qualityLabel ?? this.qualityLabel,
      grossWeightGrams: grossWeightGrams ?? this.grossWeightGrams,
      tareWeightGrams: tareWeightGrams ?? this.tareWeightGrams,
      shrinkageType: shrinkageType ?? this.shrinkageType,
      shrinkagePctBasisPoints:
          shrinkagePctBasisPoints ?? this.shrinkagePctBasisPoints,
      shrinkageWeightGrams: shrinkageWeightGrams ?? this.shrinkageWeightGrams,
      netWeightGrams: netWeightGrams ?? this.netWeightGrams,
      pricePerKgCents: pricePerKgCents ?? this.pricePerKgCents,
      lineTotalCents: lineTotalCents ?? this.lineTotalCents,
      qualityNotes: qualityNotes ?? this.qualityNotes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (purchaseTicketId.present) {
      map['purchase_ticket_id'] = Variable<String>(purchaseTicketId.value);
    }
    if (materialId.present) {
      map['material_id'] = Variable<String>(materialId.value);
    }
    if (materialCode.present) {
      map['material_code'] = Variable<String>(materialCode.value);
    }
    if (materialName.present) {
      map['material_name'] = Variable<String>(materialName.value);
    }
    if (classificationId.present) {
      map['classification_id'] = Variable<String>(classificationId.value);
    }
    if (classificationName.present) {
      map['classification_name'] = Variable<String>(classificationName.value);
    }
    if (qualityLabel.present) {
      map['quality_label'] = Variable<String>(qualityLabel.value);
    }
    if (grossWeightGrams.present) {
      map['gross_weight_grams'] = Variable<int>(grossWeightGrams.value);
    }
    if (tareWeightGrams.present) {
      map['tare_weight_grams'] = Variable<int>(tareWeightGrams.value);
    }
    if (shrinkageType.present) {
      map['shrinkage_type'] = Variable<String>(shrinkageType.value);
    }
    if (shrinkagePctBasisPoints.present) {
      map['shrinkage_pct_basis_points'] = Variable<int>(
        shrinkagePctBasisPoints.value,
      );
    }
    if (shrinkageWeightGrams.present) {
      map['shrinkage_weight_grams'] = Variable<int>(shrinkageWeightGrams.value);
    }
    if (netWeightGrams.present) {
      map['net_weight_grams'] = Variable<int>(netWeightGrams.value);
    }
    if (pricePerKgCents.present) {
      map['price_per_kg_cents'] = Variable<int>(pricePerKgCents.value);
    }
    if (lineTotalCents.present) {
      map['line_total_cents'] = Variable<int>(lineTotalCents.value);
    }
    if (qualityNotes.present) {
      map['quality_notes'] = Variable<String>(qualityNotes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseTicketItemsCompanion(')
          ..write('id: $id, ')
          ..write('purchaseTicketId: $purchaseTicketId, ')
          ..write('materialId: $materialId, ')
          ..write('materialCode: $materialCode, ')
          ..write('materialName: $materialName, ')
          ..write('classificationId: $classificationId, ')
          ..write('classificationName: $classificationName, ')
          ..write('qualityLabel: $qualityLabel, ')
          ..write('grossWeightGrams: $grossWeightGrams, ')
          ..write('tareWeightGrams: $tareWeightGrams, ')
          ..write('shrinkageType: $shrinkageType, ')
          ..write('shrinkagePctBasisPoints: $shrinkagePctBasisPoints, ')
          ..write('shrinkageWeightGrams: $shrinkageWeightGrams, ')
          ..write('netWeightGrams: $netWeightGrams, ')
          ..write('pricePerKgCents: $pricePerKgCents, ')
          ..write('lineTotalCents: $lineTotalCents, ')
          ..write('qualityNotes: $qualityNotes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InventoryMovementsTable extends InventoryMovements
    with TableInfo<$InventoryMovementsTable, InventoryMovement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InventoryMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _materialIdMeta = const VerificationMeta(
    'materialId',
  );
  @override
  late final GeneratedColumn<String> materialId = GeneratedColumn<String>(
    'material_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES materials (id)',
    ),
  );
  static const VerificationMeta _movementTypeMeta = const VerificationMeta(
    'movementType',
  );
  @override
  late final GeneratedColumn<String> movementType = GeneratedColumn<String>(
    'movement_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityGramsMeta = const VerificationMeta(
    'quantityGrams',
  );
  @override
  late final GeneratedColumn<int> quantityGrams = GeneratedColumn<int>(
    'quantity_grams',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceTypeMeta = const VerificationMeta(
    'referenceType',
  );
  @override
  late final GeneratedColumn<String> referenceType = GeneratedColumn<String>(
    'reference_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceIdMeta = const VerificationMeta(
    'referenceId',
  );
  @override
  late final GeneratedColumn<String> referenceId = GeneratedColumn<String>(
    'reference_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    materialId,
    movementType,
    quantityGrams,
    referenceType,
    referenceId,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inventory_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<InventoryMovement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('material_id')) {
      context.handle(
        _materialIdMeta,
        materialId.isAcceptableOrUnknown(data['material_id']!, _materialIdMeta),
      );
    } else if (isInserting) {
      context.missing(_materialIdMeta);
    }
    if (data.containsKey('movement_type')) {
      context.handle(
        _movementTypeMeta,
        movementType.isAcceptableOrUnknown(
          data['movement_type']!,
          _movementTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_movementTypeMeta);
    }
    if (data.containsKey('quantity_grams')) {
      context.handle(
        _quantityGramsMeta,
        quantityGrams.isAcceptableOrUnknown(
          data['quantity_grams']!,
          _quantityGramsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityGramsMeta);
    }
    if (data.containsKey('reference_type')) {
      context.handle(
        _referenceTypeMeta,
        referenceType.isAcceptableOrUnknown(
          data['reference_type']!,
          _referenceTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_referenceTypeMeta);
    }
    if (data.containsKey('reference_id')) {
      context.handle(
        _referenceIdMeta,
        referenceId.isAcceptableOrUnknown(
          data['reference_id']!,
          _referenceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_referenceIdMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InventoryMovement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InventoryMovement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      materialId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material_id'],
      )!,
      movementType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}movement_type'],
      )!,
      quantityGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity_grams'],
      )!,
      referenceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_type'],
      )!,
      referenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_id'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $InventoryMovementsTable createAlias(String alias) {
    return $InventoryMovementsTable(attachedDatabase, alias);
  }
}

class InventoryMovement extends DataClass
    implements Insertable<InventoryMovement> {
  final String id;
  final String materialId;
  final String movementType;
  final int quantityGrams;
  final String referenceType;
  final String referenceId;
  final String? notes;
  final String createdAt;
  const InventoryMovement({
    required this.id,
    required this.materialId,
    required this.movementType,
    required this.quantityGrams,
    required this.referenceType,
    required this.referenceId,
    this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['material_id'] = Variable<String>(materialId);
    map['movement_type'] = Variable<String>(movementType);
    map['quantity_grams'] = Variable<int>(quantityGrams);
    map['reference_type'] = Variable<String>(referenceType);
    map['reference_id'] = Variable<String>(referenceId);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  InventoryMovementsCompanion toCompanion(bool nullToAbsent) {
    return InventoryMovementsCompanion(
      id: Value(id),
      materialId: Value(materialId),
      movementType: Value(movementType),
      quantityGrams: Value(quantityGrams),
      referenceType: Value(referenceType),
      referenceId: Value(referenceId),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory InventoryMovement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InventoryMovement(
      id: serializer.fromJson<String>(json['id']),
      materialId: serializer.fromJson<String>(json['materialId']),
      movementType: serializer.fromJson<String>(json['movementType']),
      quantityGrams: serializer.fromJson<int>(json['quantityGrams']),
      referenceType: serializer.fromJson<String>(json['referenceType']),
      referenceId: serializer.fromJson<String>(json['referenceId']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'materialId': serializer.toJson<String>(materialId),
      'movementType': serializer.toJson<String>(movementType),
      'quantityGrams': serializer.toJson<int>(quantityGrams),
      'referenceType': serializer.toJson<String>(referenceType),
      'referenceId': serializer.toJson<String>(referenceId),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  InventoryMovement copyWith({
    String? id,
    String? materialId,
    String? movementType,
    int? quantityGrams,
    String? referenceType,
    String? referenceId,
    Value<String?> notes = const Value.absent(),
    String? createdAt,
  }) => InventoryMovement(
    id: id ?? this.id,
    materialId: materialId ?? this.materialId,
    movementType: movementType ?? this.movementType,
    quantityGrams: quantityGrams ?? this.quantityGrams,
    referenceType: referenceType ?? this.referenceType,
    referenceId: referenceId ?? this.referenceId,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  InventoryMovement copyWithCompanion(InventoryMovementsCompanion data) {
    return InventoryMovement(
      id: data.id.present ? data.id.value : this.id,
      materialId: data.materialId.present
          ? data.materialId.value
          : this.materialId,
      movementType: data.movementType.present
          ? data.movementType.value
          : this.movementType,
      quantityGrams: data.quantityGrams.present
          ? data.quantityGrams.value
          : this.quantityGrams,
      referenceType: data.referenceType.present
          ? data.referenceType.value
          : this.referenceType,
      referenceId: data.referenceId.present
          ? data.referenceId.value
          : this.referenceId,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InventoryMovement(')
          ..write('id: $id, ')
          ..write('materialId: $materialId, ')
          ..write('movementType: $movementType, ')
          ..write('quantityGrams: $quantityGrams, ')
          ..write('referenceType: $referenceType, ')
          ..write('referenceId: $referenceId, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    materialId,
    movementType,
    quantityGrams,
    referenceType,
    referenceId,
    notes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InventoryMovement &&
          other.id == this.id &&
          other.materialId == this.materialId &&
          other.movementType == this.movementType &&
          other.quantityGrams == this.quantityGrams &&
          other.referenceType == this.referenceType &&
          other.referenceId == this.referenceId &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class InventoryMovementsCompanion extends UpdateCompanion<InventoryMovement> {
  final Value<String> id;
  final Value<String> materialId;
  final Value<String> movementType;
  final Value<int> quantityGrams;
  final Value<String> referenceType;
  final Value<String> referenceId;
  final Value<String?> notes;
  final Value<String> createdAt;
  final Value<int> rowid;
  const InventoryMovementsCompanion({
    this.id = const Value.absent(),
    this.materialId = const Value.absent(),
    this.movementType = const Value.absent(),
    this.quantityGrams = const Value.absent(),
    this.referenceType = const Value.absent(),
    this.referenceId = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InventoryMovementsCompanion.insert({
    required String id,
    required String materialId,
    required String movementType,
    required int quantityGrams,
    required String referenceType,
    required String referenceId,
    this.notes = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       materialId = Value(materialId),
       movementType = Value(movementType),
       quantityGrams = Value(quantityGrams),
       referenceType = Value(referenceType),
       referenceId = Value(referenceId),
       createdAt = Value(createdAt);
  static Insertable<InventoryMovement> custom({
    Expression<String>? id,
    Expression<String>? materialId,
    Expression<String>? movementType,
    Expression<int>? quantityGrams,
    Expression<String>? referenceType,
    Expression<String>? referenceId,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (materialId != null) 'material_id': materialId,
      if (movementType != null) 'movement_type': movementType,
      if (quantityGrams != null) 'quantity_grams': quantityGrams,
      if (referenceType != null) 'reference_type': referenceType,
      if (referenceId != null) 'reference_id': referenceId,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InventoryMovementsCompanion copyWith({
    Value<String>? id,
    Value<String>? materialId,
    Value<String>? movementType,
    Value<int>? quantityGrams,
    Value<String>? referenceType,
    Value<String>? referenceId,
    Value<String?>? notes,
    Value<String>? createdAt,
    Value<int>? rowid,
  }) {
    return InventoryMovementsCompanion(
      id: id ?? this.id,
      materialId: materialId ?? this.materialId,
      movementType: movementType ?? this.movementType,
      quantityGrams: quantityGrams ?? this.quantityGrams,
      referenceType: referenceType ?? this.referenceType,
      referenceId: referenceId ?? this.referenceId,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (materialId.present) {
      map['material_id'] = Variable<String>(materialId.value);
    }
    if (movementType.present) {
      map['movement_type'] = Variable<String>(movementType.value);
    }
    if (quantityGrams.present) {
      map['quantity_grams'] = Variable<int>(quantityGrams.value);
    }
    if (referenceType.present) {
      map['reference_type'] = Variable<String>(referenceType.value);
    }
    if (referenceId.present) {
      map['reference_id'] = Variable<String>(referenceId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InventoryMovementsCompanion(')
          ..write('id: $id, ')
          ..write('materialId: $materialId, ')
          ..write('movementType: $movementType, ')
          ..write('quantityGrams: $quantityGrams, ')
          ..write('referenceType: $referenceType, ')
          ..write('referenceId: $referenceId, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CashRegisterTable extends CashRegister
    with TableInfo<$CashRegisterTable, CashRegisterData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashRegisterTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openingBalanceCentsMeta =
      const VerificationMeta('openingBalanceCents');
  @override
  late final GeneratedColumn<int> openingBalanceCents = GeneratedColumn<int>(
    'opening_balance_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<String> openedAt = GeneratedColumn<String>(
    'opened_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isOpenMeta = const VerificationMeta('isOpen');
  @override
  late final GeneratedColumn<bool> isOpen = GeneratedColumn<bool>(
    'is_open',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_open" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  @override
  late final GeneratedColumn<String> closedAt = GeneratedColumn<String>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    openingBalanceCents,
    openedAt,
    isOpen,
    closedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_register';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashRegisterData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('opening_balance_cents')) {
      context.handle(
        _openingBalanceCentsMeta,
        openingBalanceCents.isAcceptableOrUnknown(
          data['opening_balance_cents']!,
          _openingBalanceCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_openingBalanceCentsMeta);
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_openedAtMeta);
    }
    if (data.containsKey('is_open')) {
      context.handle(
        _isOpenMeta,
        isOpen.isAcceptableOrUnknown(data['is_open']!, _isOpenMeta),
      );
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CashRegisterData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashRegisterData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      openingBalanceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opening_balance_cents'],
      )!,
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opened_at'],
      )!,
      isOpen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_open'],
      )!,
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}closed_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CashRegisterTable createAlias(String alias) {
    return $CashRegisterTable(attachedDatabase, alias);
  }
}

class CashRegisterData extends DataClass
    implements Insertable<CashRegisterData> {
  final String id;
  final int openingBalanceCents;
  final String openedAt;
  final bool isOpen;
  final String? closedAt;
  final String createdAt;
  const CashRegisterData({
    required this.id,
    required this.openingBalanceCents,
    required this.openedAt,
    required this.isOpen,
    this.closedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['opening_balance_cents'] = Variable<int>(openingBalanceCents);
    map['opened_at'] = Variable<String>(openedAt);
    map['is_open'] = Variable<bool>(isOpen);
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<String>(closedAt);
    }
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  CashRegisterCompanion toCompanion(bool nullToAbsent) {
    return CashRegisterCompanion(
      id: Value(id),
      openingBalanceCents: Value(openingBalanceCents),
      openedAt: Value(openedAt),
      isOpen: Value(isOpen),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
      createdAt: Value(createdAt),
    );
  }

  factory CashRegisterData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashRegisterData(
      id: serializer.fromJson<String>(json['id']),
      openingBalanceCents: serializer.fromJson<int>(
        json['openingBalanceCents'],
      ),
      openedAt: serializer.fromJson<String>(json['openedAt']),
      isOpen: serializer.fromJson<bool>(json['isOpen']),
      closedAt: serializer.fromJson<String?>(json['closedAt']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'openingBalanceCents': serializer.toJson<int>(openingBalanceCents),
      'openedAt': serializer.toJson<String>(openedAt),
      'isOpen': serializer.toJson<bool>(isOpen),
      'closedAt': serializer.toJson<String?>(closedAt),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  CashRegisterData copyWith({
    String? id,
    int? openingBalanceCents,
    String? openedAt,
    bool? isOpen,
    Value<String?> closedAt = const Value.absent(),
    String? createdAt,
  }) => CashRegisterData(
    id: id ?? this.id,
    openingBalanceCents: openingBalanceCents ?? this.openingBalanceCents,
    openedAt: openedAt ?? this.openedAt,
    isOpen: isOpen ?? this.isOpen,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  CashRegisterData copyWithCompanion(CashRegisterCompanion data) {
    return CashRegisterData(
      id: data.id.present ? data.id.value : this.id,
      openingBalanceCents: data.openingBalanceCents.present
          ? data.openingBalanceCents.value
          : this.openingBalanceCents,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
      isOpen: data.isOpen.present ? data.isOpen.value : this.isOpen,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashRegisterData(')
          ..write('id: $id, ')
          ..write('openingBalanceCents: $openingBalanceCents, ')
          ..write('openedAt: $openedAt, ')
          ..write('isOpen: $isOpen, ')
          ..write('closedAt: $closedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    openingBalanceCents,
    openedAt,
    isOpen,
    closedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashRegisterData &&
          other.id == this.id &&
          other.openingBalanceCents == this.openingBalanceCents &&
          other.openedAt == this.openedAt &&
          other.isOpen == this.isOpen &&
          other.closedAt == this.closedAt &&
          other.createdAt == this.createdAt);
}

class CashRegisterCompanion extends UpdateCompanion<CashRegisterData> {
  final Value<String> id;
  final Value<int> openingBalanceCents;
  final Value<String> openedAt;
  final Value<bool> isOpen;
  final Value<String?> closedAt;
  final Value<String> createdAt;
  final Value<int> rowid;
  const CashRegisterCompanion({
    this.id = const Value.absent(),
    this.openingBalanceCents = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.isOpen = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CashRegisterCompanion.insert({
    required String id,
    required int openingBalanceCents,
    required String openedAt,
    this.isOpen = const Value.absent(),
    this.closedAt = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       openingBalanceCents = Value(openingBalanceCents),
       openedAt = Value(openedAt),
       createdAt = Value(createdAt);
  static Insertable<CashRegisterData> custom({
    Expression<String>? id,
    Expression<int>? openingBalanceCents,
    Expression<String>? openedAt,
    Expression<bool>? isOpen,
    Expression<String>? closedAt,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (openingBalanceCents != null)
        'opening_balance_cents': openingBalanceCents,
      if (openedAt != null) 'opened_at': openedAt,
      if (isOpen != null) 'is_open': isOpen,
      if (closedAt != null) 'closed_at': closedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CashRegisterCompanion copyWith({
    Value<String>? id,
    Value<int>? openingBalanceCents,
    Value<String>? openedAt,
    Value<bool>? isOpen,
    Value<String?>? closedAt,
    Value<String>? createdAt,
    Value<int>? rowid,
  }) {
    return CashRegisterCompanion(
      id: id ?? this.id,
      openingBalanceCents: openingBalanceCents ?? this.openingBalanceCents,
      openedAt: openedAt ?? this.openedAt,
      isOpen: isOpen ?? this.isOpen,
      closedAt: closedAt ?? this.closedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (openingBalanceCents.present) {
      map['opening_balance_cents'] = Variable<int>(openingBalanceCents.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<String>(openedAt.value);
    }
    if (isOpen.present) {
      map['is_open'] = Variable<bool>(isOpen.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<String>(closedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashRegisterCompanion(')
          ..write('id: $id, ')
          ..write('openingBalanceCents: $openingBalanceCents, ')
          ..write('openedAt: $openedAt, ')
          ..write('isOpen: $isOpen, ')
          ..write('closedAt: $closedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CashMovementCategoriesTable extends CashMovementCategories
    with TableInfo<$CashMovementCategoriesTable, CashMovementCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashMovementCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, direction, isActive];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_movement_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashMovementCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CashMovementCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashMovementCategory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $CashMovementCategoriesTable createAlias(String alias) {
    return $CashMovementCategoriesTable(attachedDatabase, alias);
  }
}

class CashMovementCategory extends DataClass
    implements Insertable<CashMovementCategory> {
  final String id;
  final String name;
  final String direction;
  final bool isActive;
  const CashMovementCategory({
    required this.id,
    required this.name,
    required this.direction,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['direction'] = Variable<String>(direction);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  CashMovementCategoriesCompanion toCompanion(bool nullToAbsent) {
    return CashMovementCategoriesCompanion(
      id: Value(id),
      name: Value(name),
      direction: Value(direction),
      isActive: Value(isActive),
    );
  }

  factory CashMovementCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashMovementCategory(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      direction: serializer.fromJson<String>(json['direction']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'direction': serializer.toJson<String>(direction),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  CashMovementCategory copyWith({
    String? id,
    String? name,
    String? direction,
    bool? isActive,
  }) => CashMovementCategory(
    id: id ?? this.id,
    name: name ?? this.name,
    direction: direction ?? this.direction,
    isActive: isActive ?? this.isActive,
  );
  CashMovementCategory copyWithCompanion(CashMovementCategoriesCompanion data) {
    return CashMovementCategory(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      direction: data.direction.present ? data.direction.value : this.direction,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashMovementCategory(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('direction: $direction, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, direction, isActive);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashMovementCategory &&
          other.id == this.id &&
          other.name == this.name &&
          other.direction == this.direction &&
          other.isActive == this.isActive);
}

class CashMovementCategoriesCompanion
    extends UpdateCompanion<CashMovementCategory> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> direction;
  final Value<bool> isActive;
  final Value<int> rowid;
  const CashMovementCategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.direction = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CashMovementCategoriesCompanion.insert({
    required String id,
    required String name,
    required String direction,
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       direction = Value(direction);
  static Insertable<CashMovementCategory> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? direction,
    Expression<bool>? isActive,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (direction != null) 'direction': direction,
      if (isActive != null) 'is_active': isActive,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CashMovementCategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? direction,
    Value<bool>? isActive,
    Value<int>? rowid,
  }) {
    return CashMovementCategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      direction: direction ?? this.direction,
      isActive: isActive ?? this.isActive,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashMovementCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('direction: $direction, ')
          ..write('isActive: $isActive, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CashMovementsTable extends CashMovements
    with TableInfo<$CashMovementsTable, CashMovement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _folioMeta = const VerificationMeta('folio');
  @override
  late final GeneratedColumn<String> folio = GeneratedColumn<String>(
    'folio',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cashRegisterIdMeta = const VerificationMeta(
    'cashRegisterId',
  );
  @override
  late final GeneratedColumn<String> cashRegisterId = GeneratedColumn<String>(
    'cash_register_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cash_register (id)',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cash_movement_categories (id)',
    ),
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountCentsMeta = const VerificationMeta(
    'amountCents',
  );
  @override
  late final GeneratedColumn<int> amountCents = GeneratedColumn<int>(
    'amount_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paymentMethodMeta = const VerificationMeta(
    'paymentMethod',
  );
  @override
  late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>(
    'payment_method',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenceTypeMeta = const VerificationMeta(
    'referenceType',
  );
  @override
  late final GeneratedColumn<String> referenceType = GeneratedColumn<String>(
    'reference_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenceIdMeta = const VerificationMeta(
    'referenceId',
  );
  @override
  late final GeneratedColumn<String> referenceId = GeneratedColumn<String>(
    'reference_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _movementAtMeta = const VerificationMeta(
    'movementAt',
  );
  @override
  late final GeneratedColumn<String> movementAt = GeneratedColumn<String>(
    'movement_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    folio,
    cashRegisterId,
    categoryId,
    direction,
    amountCents,
    paymentMethod,
    referenceType,
    referenceId,
    title,
    description,
    movementAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashMovement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('folio')) {
      context.handle(
        _folioMeta,
        folio.isAcceptableOrUnknown(data['folio']!, _folioMeta),
      );
    } else if (isInserting) {
      context.missing(_folioMeta);
    }
    if (data.containsKey('cash_register_id')) {
      context.handle(
        _cashRegisterIdMeta,
        cashRegisterId.isAcceptableOrUnknown(
          data['cash_register_id']!,
          _cashRegisterIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cashRegisterIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('amount_cents')) {
      context.handle(
        _amountCentsMeta,
        amountCents.isAcceptableOrUnknown(
          data['amount_cents']!,
          _amountCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountCentsMeta);
    }
    if (data.containsKey('payment_method')) {
      context.handle(
        _paymentMethodMeta,
        paymentMethod.isAcceptableOrUnknown(
          data['payment_method']!,
          _paymentMethodMeta,
        ),
      );
    }
    if (data.containsKey('reference_type')) {
      context.handle(
        _referenceTypeMeta,
        referenceType.isAcceptableOrUnknown(
          data['reference_type']!,
          _referenceTypeMeta,
        ),
      );
    }
    if (data.containsKey('reference_id')) {
      context.handle(
        _referenceIdMeta,
        referenceId.isAcceptableOrUnknown(
          data['reference_id']!,
          _referenceIdMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('movement_at')) {
      context.handle(
        _movementAtMeta,
        movementAt.isAcceptableOrUnknown(data['movement_at']!, _movementAtMeta),
      );
    } else if (isInserting) {
      context.missing(_movementAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CashMovement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashMovement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      folio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folio'],
      )!,
      cashRegisterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cash_register_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      amountCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_cents'],
      )!,
      paymentMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_method'],
      ),
      referenceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_type'],
      ),
      referenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      movementAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}movement_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CashMovementsTable createAlias(String alias) {
    return $CashMovementsTable(attachedDatabase, alias);
  }
}

class CashMovement extends DataClass implements Insertable<CashMovement> {
  final String id;
  final String folio;
  final String cashRegisterId;
  final String? categoryId;
  final String direction;
  final int amountCents;
  final String? paymentMethod;
  final String? referenceType;
  final String? referenceId;
  final String title;
  final String description;
  final String movementAt;
  final String createdAt;
  const CashMovement({
    required this.id,
    required this.folio,
    required this.cashRegisterId,
    this.categoryId,
    required this.direction,
    required this.amountCents,
    this.paymentMethod,
    this.referenceType,
    this.referenceId,
    required this.title,
    required this.description,
    required this.movementAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['folio'] = Variable<String>(folio);
    map['cash_register_id'] = Variable<String>(cashRegisterId);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['direction'] = Variable<String>(direction);
    map['amount_cents'] = Variable<int>(amountCents);
    if (!nullToAbsent || paymentMethod != null) {
      map['payment_method'] = Variable<String>(paymentMethod);
    }
    if (!nullToAbsent || referenceType != null) {
      map['reference_type'] = Variable<String>(referenceType);
    }
    if (!nullToAbsent || referenceId != null) {
      map['reference_id'] = Variable<String>(referenceId);
    }
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['movement_at'] = Variable<String>(movementAt);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  CashMovementsCompanion toCompanion(bool nullToAbsent) {
    return CashMovementsCompanion(
      id: Value(id),
      folio: Value(folio),
      cashRegisterId: Value(cashRegisterId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      direction: Value(direction),
      amountCents: Value(amountCents),
      paymentMethod: paymentMethod == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentMethod),
      referenceType: referenceType == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceType),
      referenceId: referenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceId),
      title: Value(title),
      description: Value(description),
      movementAt: Value(movementAt),
      createdAt: Value(createdAt),
    );
  }

  factory CashMovement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashMovement(
      id: serializer.fromJson<String>(json['id']),
      folio: serializer.fromJson<String>(json['folio']),
      cashRegisterId: serializer.fromJson<String>(json['cashRegisterId']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      direction: serializer.fromJson<String>(json['direction']),
      amountCents: serializer.fromJson<int>(json['amountCents']),
      paymentMethod: serializer.fromJson<String?>(json['paymentMethod']),
      referenceType: serializer.fromJson<String?>(json['referenceType']),
      referenceId: serializer.fromJson<String?>(json['referenceId']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      movementAt: serializer.fromJson<String>(json['movementAt']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'folio': serializer.toJson<String>(folio),
      'cashRegisterId': serializer.toJson<String>(cashRegisterId),
      'categoryId': serializer.toJson<String?>(categoryId),
      'direction': serializer.toJson<String>(direction),
      'amountCents': serializer.toJson<int>(amountCents),
      'paymentMethod': serializer.toJson<String?>(paymentMethod),
      'referenceType': serializer.toJson<String?>(referenceType),
      'referenceId': serializer.toJson<String?>(referenceId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'movementAt': serializer.toJson<String>(movementAt),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  CashMovement copyWith({
    String? id,
    String? folio,
    String? cashRegisterId,
    Value<String?> categoryId = const Value.absent(),
    String? direction,
    int? amountCents,
    Value<String?> paymentMethod = const Value.absent(),
    Value<String?> referenceType = const Value.absent(),
    Value<String?> referenceId = const Value.absent(),
    String? title,
    String? description,
    String? movementAt,
    String? createdAt,
  }) => CashMovement(
    id: id ?? this.id,
    folio: folio ?? this.folio,
    cashRegisterId: cashRegisterId ?? this.cashRegisterId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    direction: direction ?? this.direction,
    amountCents: amountCents ?? this.amountCents,
    paymentMethod: paymentMethod.present
        ? paymentMethod.value
        : this.paymentMethod,
    referenceType: referenceType.present
        ? referenceType.value
        : this.referenceType,
    referenceId: referenceId.present ? referenceId.value : this.referenceId,
    title: title ?? this.title,
    description: description ?? this.description,
    movementAt: movementAt ?? this.movementAt,
    createdAt: createdAt ?? this.createdAt,
  );
  CashMovement copyWithCompanion(CashMovementsCompanion data) {
    return CashMovement(
      id: data.id.present ? data.id.value : this.id,
      folio: data.folio.present ? data.folio.value : this.folio,
      cashRegisterId: data.cashRegisterId.present
          ? data.cashRegisterId.value
          : this.cashRegisterId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      direction: data.direction.present ? data.direction.value : this.direction,
      amountCents: data.amountCents.present
          ? data.amountCents.value
          : this.amountCents,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      referenceType: data.referenceType.present
          ? data.referenceType.value
          : this.referenceType,
      referenceId: data.referenceId.present
          ? data.referenceId.value
          : this.referenceId,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      movementAt: data.movementAt.present
          ? data.movementAt.value
          : this.movementAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashMovement(')
          ..write('id: $id, ')
          ..write('folio: $folio, ')
          ..write('cashRegisterId: $cashRegisterId, ')
          ..write('categoryId: $categoryId, ')
          ..write('direction: $direction, ')
          ..write('amountCents: $amountCents, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('referenceType: $referenceType, ')
          ..write('referenceId: $referenceId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('movementAt: $movementAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    folio,
    cashRegisterId,
    categoryId,
    direction,
    amountCents,
    paymentMethod,
    referenceType,
    referenceId,
    title,
    description,
    movementAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashMovement &&
          other.id == this.id &&
          other.folio == this.folio &&
          other.cashRegisterId == this.cashRegisterId &&
          other.categoryId == this.categoryId &&
          other.direction == this.direction &&
          other.amountCents == this.amountCents &&
          other.paymentMethod == this.paymentMethod &&
          other.referenceType == this.referenceType &&
          other.referenceId == this.referenceId &&
          other.title == this.title &&
          other.description == this.description &&
          other.movementAt == this.movementAt &&
          other.createdAt == this.createdAt);
}

class CashMovementsCompanion extends UpdateCompanion<CashMovement> {
  final Value<String> id;
  final Value<String> folio;
  final Value<String> cashRegisterId;
  final Value<String?> categoryId;
  final Value<String> direction;
  final Value<int> amountCents;
  final Value<String?> paymentMethod;
  final Value<String?> referenceType;
  final Value<String?> referenceId;
  final Value<String> title;
  final Value<String> description;
  final Value<String> movementAt;
  final Value<String> createdAt;
  final Value<int> rowid;
  const CashMovementsCompanion({
    this.id = const Value.absent(),
    this.folio = const Value.absent(),
    this.cashRegisterId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.direction = const Value.absent(),
    this.amountCents = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.referenceType = const Value.absent(),
    this.referenceId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.movementAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CashMovementsCompanion.insert({
    required String id,
    required String folio,
    required String cashRegisterId,
    this.categoryId = const Value.absent(),
    required String direction,
    required int amountCents,
    this.paymentMethod = const Value.absent(),
    this.referenceType = const Value.absent(),
    this.referenceId = const Value.absent(),
    required String title,
    required String description,
    required String movementAt,
    required String createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       folio = Value(folio),
       cashRegisterId = Value(cashRegisterId),
       direction = Value(direction),
       amountCents = Value(amountCents),
       title = Value(title),
       description = Value(description),
       movementAt = Value(movementAt),
       createdAt = Value(createdAt);
  static Insertable<CashMovement> custom({
    Expression<String>? id,
    Expression<String>? folio,
    Expression<String>? cashRegisterId,
    Expression<String>? categoryId,
    Expression<String>? direction,
    Expression<int>? amountCents,
    Expression<String>? paymentMethod,
    Expression<String>? referenceType,
    Expression<String>? referenceId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? movementAt,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (folio != null) 'folio': folio,
      if (cashRegisterId != null) 'cash_register_id': cashRegisterId,
      if (categoryId != null) 'category_id': categoryId,
      if (direction != null) 'direction': direction,
      if (amountCents != null) 'amount_cents': amountCents,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (referenceType != null) 'reference_type': referenceType,
      if (referenceId != null) 'reference_id': referenceId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (movementAt != null) 'movement_at': movementAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CashMovementsCompanion copyWith({
    Value<String>? id,
    Value<String>? folio,
    Value<String>? cashRegisterId,
    Value<String?>? categoryId,
    Value<String>? direction,
    Value<int>? amountCents,
    Value<String?>? paymentMethod,
    Value<String?>? referenceType,
    Value<String?>? referenceId,
    Value<String>? title,
    Value<String>? description,
    Value<String>? movementAt,
    Value<String>? createdAt,
    Value<int>? rowid,
  }) {
    return CashMovementsCompanion(
      id: id ?? this.id,
      folio: folio ?? this.folio,
      cashRegisterId: cashRegisterId ?? this.cashRegisterId,
      categoryId: categoryId ?? this.categoryId,
      direction: direction ?? this.direction,
      amountCents: amountCents ?? this.amountCents,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      referenceType: referenceType ?? this.referenceType,
      referenceId: referenceId ?? this.referenceId,
      title: title ?? this.title,
      description: description ?? this.description,
      movementAt: movementAt ?? this.movementAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (folio.present) {
      map['folio'] = Variable<String>(folio.value);
    }
    if (cashRegisterId.present) {
      map['cash_register_id'] = Variable<String>(cashRegisterId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (amountCents.present) {
      map['amount_cents'] = Variable<int>(amountCents.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(paymentMethod.value);
    }
    if (referenceType.present) {
      map['reference_type'] = Variable<String>(referenceType.value);
    }
    if (referenceId.present) {
      map['reference_id'] = Variable<String>(referenceId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (movementAt.present) {
      map['movement_at'] = Variable<String>(movementAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashMovementsCompanion(')
          ..write('id: $id, ')
          ..write('folio: $folio, ')
          ..write('cashRegisterId: $cashRegisterId, ')
          ..write('categoryId: $categoryId, ')
          ..write('direction: $direction, ')
          ..write('amountCents: $amountCents, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('referenceType: $referenceType, ')
          ..write('referenceId: $referenceId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('movementAt: $movementAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CashCutsTable extends CashCuts with TableInfo<$CashCutsTable, CashCut> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashCutsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _folioMeta = const VerificationMeta('folio');
  @override
  late final GeneratedColumn<String> folio = GeneratedColumn<String>(
    'folio',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _cashRegisterIdMeta = const VerificationMeta(
    'cashRegisterId',
  );
  @override
  late final GeneratedColumn<String> cashRegisterId = GeneratedColumn<String>(
    'cash_register_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cash_register (id)',
    ),
  );
  static const VerificationMeta _cutDateMeta = const VerificationMeta(
    'cutDate',
  );
  @override
  late final GeneratedColumn<String> cutDate = GeneratedColumn<String>(
    'cut_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openingBalanceCentsMeta =
      const VerificationMeta('openingBalanceCents');
  @override
  late final GeneratedColumn<int> openingBalanceCents = GeneratedColumn<int>(
    'opening_balance_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalInflowsCentsMeta = const VerificationMeta(
    'totalInflowsCents',
  );
  @override
  late final GeneratedColumn<int> totalInflowsCents = GeneratedColumn<int>(
    'total_inflows_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalOutflowsCentsMeta =
      const VerificationMeta('totalOutflowsCents');
  @override
  late final GeneratedColumn<int> totalOutflowsCents = GeneratedColumn<int>(
    'total_outflows_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expectedBalanceCentsMeta =
      const VerificationMeta('expectedBalanceCents');
  @override
  late final GeneratedColumn<int> expectedBalanceCents = GeneratedColumn<int>(
    'expected_balance_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countedCashCentsMeta = const VerificationMeta(
    'countedCashCents',
  );
  @override
  late final GeneratedColumn<int> countedCashCents = GeneratedColumn<int>(
    'counted_cash_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _differenceCentsMeta = const VerificationMeta(
    'differenceCents',
  );
  @override
  late final GeneratedColumn<int> differenceCents = GeneratedColumn<int>(
    'difference_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    folio,
    cashRegisterId,
    cutDate,
    openingBalanceCents,
    totalInflowsCents,
    totalOutflowsCents,
    expectedBalanceCents,
    countedCashCents,
    differenceCents,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_cuts';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashCut> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('folio')) {
      context.handle(
        _folioMeta,
        folio.isAcceptableOrUnknown(data['folio']!, _folioMeta),
      );
    } else if (isInserting) {
      context.missing(_folioMeta);
    }
    if (data.containsKey('cash_register_id')) {
      context.handle(
        _cashRegisterIdMeta,
        cashRegisterId.isAcceptableOrUnknown(
          data['cash_register_id']!,
          _cashRegisterIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cashRegisterIdMeta);
    }
    if (data.containsKey('cut_date')) {
      context.handle(
        _cutDateMeta,
        cutDate.isAcceptableOrUnknown(data['cut_date']!, _cutDateMeta),
      );
    } else if (isInserting) {
      context.missing(_cutDateMeta);
    }
    if (data.containsKey('opening_balance_cents')) {
      context.handle(
        _openingBalanceCentsMeta,
        openingBalanceCents.isAcceptableOrUnknown(
          data['opening_balance_cents']!,
          _openingBalanceCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_openingBalanceCentsMeta);
    }
    if (data.containsKey('total_inflows_cents')) {
      context.handle(
        _totalInflowsCentsMeta,
        totalInflowsCents.isAcceptableOrUnknown(
          data['total_inflows_cents']!,
          _totalInflowsCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalInflowsCentsMeta);
    }
    if (data.containsKey('total_outflows_cents')) {
      context.handle(
        _totalOutflowsCentsMeta,
        totalOutflowsCents.isAcceptableOrUnknown(
          data['total_outflows_cents']!,
          _totalOutflowsCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalOutflowsCentsMeta);
    }
    if (data.containsKey('expected_balance_cents')) {
      context.handle(
        _expectedBalanceCentsMeta,
        expectedBalanceCents.isAcceptableOrUnknown(
          data['expected_balance_cents']!,
          _expectedBalanceCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expectedBalanceCentsMeta);
    }
    if (data.containsKey('counted_cash_cents')) {
      context.handle(
        _countedCashCentsMeta,
        countedCashCents.isAcceptableOrUnknown(
          data['counted_cash_cents']!,
          _countedCashCentsMeta,
        ),
      );
    }
    if (data.containsKey('difference_cents')) {
      context.handle(
        _differenceCentsMeta,
        differenceCents.isAcceptableOrUnknown(
          data['difference_cents']!,
          _differenceCentsMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CashCut map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashCut(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      folio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folio'],
      )!,
      cashRegisterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cash_register_id'],
      )!,
      cutDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cut_date'],
      )!,
      openingBalanceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opening_balance_cents'],
      )!,
      totalInflowsCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_inflows_cents'],
      )!,
      totalOutflowsCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_outflows_cents'],
      )!,
      expectedBalanceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_balance_cents'],
      )!,
      countedCashCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}counted_cash_cents'],
      ),
      differenceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}difference_cents'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CashCutsTable createAlias(String alias) {
    return $CashCutsTable(attachedDatabase, alias);
  }
}

class CashCut extends DataClass implements Insertable<CashCut> {
  final String id;
  final String folio;
  final String cashRegisterId;
  final String cutDate;
  final int openingBalanceCents;
  final int totalInflowsCents;
  final int totalOutflowsCents;
  final int expectedBalanceCents;
  final int? countedCashCents;
  final int? differenceCents;
  final String? notes;
  final String createdAt;
  const CashCut({
    required this.id,
    required this.folio,
    required this.cashRegisterId,
    required this.cutDate,
    required this.openingBalanceCents,
    required this.totalInflowsCents,
    required this.totalOutflowsCents,
    required this.expectedBalanceCents,
    this.countedCashCents,
    this.differenceCents,
    this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['folio'] = Variable<String>(folio);
    map['cash_register_id'] = Variable<String>(cashRegisterId);
    map['cut_date'] = Variable<String>(cutDate);
    map['opening_balance_cents'] = Variable<int>(openingBalanceCents);
    map['total_inflows_cents'] = Variable<int>(totalInflowsCents);
    map['total_outflows_cents'] = Variable<int>(totalOutflowsCents);
    map['expected_balance_cents'] = Variable<int>(expectedBalanceCents);
    if (!nullToAbsent || countedCashCents != null) {
      map['counted_cash_cents'] = Variable<int>(countedCashCents);
    }
    if (!nullToAbsent || differenceCents != null) {
      map['difference_cents'] = Variable<int>(differenceCents);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  CashCutsCompanion toCompanion(bool nullToAbsent) {
    return CashCutsCompanion(
      id: Value(id),
      folio: Value(folio),
      cashRegisterId: Value(cashRegisterId),
      cutDate: Value(cutDate),
      openingBalanceCents: Value(openingBalanceCents),
      totalInflowsCents: Value(totalInflowsCents),
      totalOutflowsCents: Value(totalOutflowsCents),
      expectedBalanceCents: Value(expectedBalanceCents),
      countedCashCents: countedCashCents == null && nullToAbsent
          ? const Value.absent()
          : Value(countedCashCents),
      differenceCents: differenceCents == null && nullToAbsent
          ? const Value.absent()
          : Value(differenceCents),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory CashCut.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashCut(
      id: serializer.fromJson<String>(json['id']),
      folio: serializer.fromJson<String>(json['folio']),
      cashRegisterId: serializer.fromJson<String>(json['cashRegisterId']),
      cutDate: serializer.fromJson<String>(json['cutDate']),
      openingBalanceCents: serializer.fromJson<int>(
        json['openingBalanceCents'],
      ),
      totalInflowsCents: serializer.fromJson<int>(json['totalInflowsCents']),
      totalOutflowsCents: serializer.fromJson<int>(json['totalOutflowsCents']),
      expectedBalanceCents: serializer.fromJson<int>(
        json['expectedBalanceCents'],
      ),
      countedCashCents: serializer.fromJson<int?>(json['countedCashCents']),
      differenceCents: serializer.fromJson<int?>(json['differenceCents']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'folio': serializer.toJson<String>(folio),
      'cashRegisterId': serializer.toJson<String>(cashRegisterId),
      'cutDate': serializer.toJson<String>(cutDate),
      'openingBalanceCents': serializer.toJson<int>(openingBalanceCents),
      'totalInflowsCents': serializer.toJson<int>(totalInflowsCents),
      'totalOutflowsCents': serializer.toJson<int>(totalOutflowsCents),
      'expectedBalanceCents': serializer.toJson<int>(expectedBalanceCents),
      'countedCashCents': serializer.toJson<int?>(countedCashCents),
      'differenceCents': serializer.toJson<int?>(differenceCents),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  CashCut copyWith({
    String? id,
    String? folio,
    String? cashRegisterId,
    String? cutDate,
    int? openingBalanceCents,
    int? totalInflowsCents,
    int? totalOutflowsCents,
    int? expectedBalanceCents,
    Value<int?> countedCashCents = const Value.absent(),
    Value<int?> differenceCents = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    String? createdAt,
  }) => CashCut(
    id: id ?? this.id,
    folio: folio ?? this.folio,
    cashRegisterId: cashRegisterId ?? this.cashRegisterId,
    cutDate: cutDate ?? this.cutDate,
    openingBalanceCents: openingBalanceCents ?? this.openingBalanceCents,
    totalInflowsCents: totalInflowsCents ?? this.totalInflowsCents,
    totalOutflowsCents: totalOutflowsCents ?? this.totalOutflowsCents,
    expectedBalanceCents: expectedBalanceCents ?? this.expectedBalanceCents,
    countedCashCents: countedCashCents.present
        ? countedCashCents.value
        : this.countedCashCents,
    differenceCents: differenceCents.present
        ? differenceCents.value
        : this.differenceCents,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  CashCut copyWithCompanion(CashCutsCompanion data) {
    return CashCut(
      id: data.id.present ? data.id.value : this.id,
      folio: data.folio.present ? data.folio.value : this.folio,
      cashRegisterId: data.cashRegisterId.present
          ? data.cashRegisterId.value
          : this.cashRegisterId,
      cutDate: data.cutDate.present ? data.cutDate.value : this.cutDate,
      openingBalanceCents: data.openingBalanceCents.present
          ? data.openingBalanceCents.value
          : this.openingBalanceCents,
      totalInflowsCents: data.totalInflowsCents.present
          ? data.totalInflowsCents.value
          : this.totalInflowsCents,
      totalOutflowsCents: data.totalOutflowsCents.present
          ? data.totalOutflowsCents.value
          : this.totalOutflowsCents,
      expectedBalanceCents: data.expectedBalanceCents.present
          ? data.expectedBalanceCents.value
          : this.expectedBalanceCents,
      countedCashCents: data.countedCashCents.present
          ? data.countedCashCents.value
          : this.countedCashCents,
      differenceCents: data.differenceCents.present
          ? data.differenceCents.value
          : this.differenceCents,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashCut(')
          ..write('id: $id, ')
          ..write('folio: $folio, ')
          ..write('cashRegisterId: $cashRegisterId, ')
          ..write('cutDate: $cutDate, ')
          ..write('openingBalanceCents: $openingBalanceCents, ')
          ..write('totalInflowsCents: $totalInflowsCents, ')
          ..write('totalOutflowsCents: $totalOutflowsCents, ')
          ..write('expectedBalanceCents: $expectedBalanceCents, ')
          ..write('countedCashCents: $countedCashCents, ')
          ..write('differenceCents: $differenceCents, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    folio,
    cashRegisterId,
    cutDate,
    openingBalanceCents,
    totalInflowsCents,
    totalOutflowsCents,
    expectedBalanceCents,
    countedCashCents,
    differenceCents,
    notes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashCut &&
          other.id == this.id &&
          other.folio == this.folio &&
          other.cashRegisterId == this.cashRegisterId &&
          other.cutDate == this.cutDate &&
          other.openingBalanceCents == this.openingBalanceCents &&
          other.totalInflowsCents == this.totalInflowsCents &&
          other.totalOutflowsCents == this.totalOutflowsCents &&
          other.expectedBalanceCents == this.expectedBalanceCents &&
          other.countedCashCents == this.countedCashCents &&
          other.differenceCents == this.differenceCents &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class CashCutsCompanion extends UpdateCompanion<CashCut> {
  final Value<String> id;
  final Value<String> folio;
  final Value<String> cashRegisterId;
  final Value<String> cutDate;
  final Value<int> openingBalanceCents;
  final Value<int> totalInflowsCents;
  final Value<int> totalOutflowsCents;
  final Value<int> expectedBalanceCents;
  final Value<int?> countedCashCents;
  final Value<int?> differenceCents;
  final Value<String?> notes;
  final Value<String> createdAt;
  final Value<int> rowid;
  const CashCutsCompanion({
    this.id = const Value.absent(),
    this.folio = const Value.absent(),
    this.cashRegisterId = const Value.absent(),
    this.cutDate = const Value.absent(),
    this.openingBalanceCents = const Value.absent(),
    this.totalInflowsCents = const Value.absent(),
    this.totalOutflowsCents = const Value.absent(),
    this.expectedBalanceCents = const Value.absent(),
    this.countedCashCents = const Value.absent(),
    this.differenceCents = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CashCutsCompanion.insert({
    required String id,
    required String folio,
    required String cashRegisterId,
    required String cutDate,
    required int openingBalanceCents,
    required int totalInflowsCents,
    required int totalOutflowsCents,
    required int expectedBalanceCents,
    this.countedCashCents = const Value.absent(),
    this.differenceCents = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       folio = Value(folio),
       cashRegisterId = Value(cashRegisterId),
       cutDate = Value(cutDate),
       openingBalanceCents = Value(openingBalanceCents),
       totalInflowsCents = Value(totalInflowsCents),
       totalOutflowsCents = Value(totalOutflowsCents),
       expectedBalanceCents = Value(expectedBalanceCents),
       createdAt = Value(createdAt);
  static Insertable<CashCut> custom({
    Expression<String>? id,
    Expression<String>? folio,
    Expression<String>? cashRegisterId,
    Expression<String>? cutDate,
    Expression<int>? openingBalanceCents,
    Expression<int>? totalInflowsCents,
    Expression<int>? totalOutflowsCents,
    Expression<int>? expectedBalanceCents,
    Expression<int>? countedCashCents,
    Expression<int>? differenceCents,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (folio != null) 'folio': folio,
      if (cashRegisterId != null) 'cash_register_id': cashRegisterId,
      if (cutDate != null) 'cut_date': cutDate,
      if (openingBalanceCents != null)
        'opening_balance_cents': openingBalanceCents,
      if (totalInflowsCents != null) 'total_inflows_cents': totalInflowsCents,
      if (totalOutflowsCents != null)
        'total_outflows_cents': totalOutflowsCents,
      if (expectedBalanceCents != null)
        'expected_balance_cents': expectedBalanceCents,
      if (countedCashCents != null) 'counted_cash_cents': countedCashCents,
      if (differenceCents != null) 'difference_cents': differenceCents,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CashCutsCompanion copyWith({
    Value<String>? id,
    Value<String>? folio,
    Value<String>? cashRegisterId,
    Value<String>? cutDate,
    Value<int>? openingBalanceCents,
    Value<int>? totalInflowsCents,
    Value<int>? totalOutflowsCents,
    Value<int>? expectedBalanceCents,
    Value<int?>? countedCashCents,
    Value<int?>? differenceCents,
    Value<String?>? notes,
    Value<String>? createdAt,
    Value<int>? rowid,
  }) {
    return CashCutsCompanion(
      id: id ?? this.id,
      folio: folio ?? this.folio,
      cashRegisterId: cashRegisterId ?? this.cashRegisterId,
      cutDate: cutDate ?? this.cutDate,
      openingBalanceCents: openingBalanceCents ?? this.openingBalanceCents,
      totalInflowsCents: totalInflowsCents ?? this.totalInflowsCents,
      totalOutflowsCents: totalOutflowsCents ?? this.totalOutflowsCents,
      expectedBalanceCents: expectedBalanceCents ?? this.expectedBalanceCents,
      countedCashCents: countedCashCents ?? this.countedCashCents,
      differenceCents: differenceCents ?? this.differenceCents,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (folio.present) {
      map['folio'] = Variable<String>(folio.value);
    }
    if (cashRegisterId.present) {
      map['cash_register_id'] = Variable<String>(cashRegisterId.value);
    }
    if (cutDate.present) {
      map['cut_date'] = Variable<String>(cutDate.value);
    }
    if (openingBalanceCents.present) {
      map['opening_balance_cents'] = Variable<int>(openingBalanceCents.value);
    }
    if (totalInflowsCents.present) {
      map['total_inflows_cents'] = Variable<int>(totalInflowsCents.value);
    }
    if (totalOutflowsCents.present) {
      map['total_outflows_cents'] = Variable<int>(totalOutflowsCents.value);
    }
    if (expectedBalanceCents.present) {
      map['expected_balance_cents'] = Variable<int>(expectedBalanceCents.value);
    }
    if (countedCashCents.present) {
      map['counted_cash_cents'] = Variable<int>(countedCashCents.value);
    }
    if (differenceCents.present) {
      map['difference_cents'] = Variable<int>(differenceCents.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashCutsCompanion(')
          ..write('id: $id, ')
          ..write('folio: $folio, ')
          ..write('cashRegisterId: $cashRegisterId, ')
          ..write('cutDate: $cutDate, ')
          ..write('openingBalanceCents: $openingBalanceCents, ')
          ..write('totalInflowsCents: $totalInflowsCents, ')
          ..write('totalOutflowsCents: $totalOutflowsCents, ')
          ..write('expectedBalanceCents: $expectedBalanceCents, ')
          ..write('countedCashCents: $countedCashCents, ')
          ..write('differenceCents: $differenceCents, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeliveryCutoffsTable extends DeliveryCutoffs
    with TableInfo<$DeliveryCutoffsTable, DeliveryCutoff> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeliveryCutoffsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _folioMeta = const VerificationMeta('folio');
  @override
  late final GeneratedColumn<String> folio = GeneratedColumn<String>(
    'folio',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _buyerIdMeta = const VerificationMeta(
    'buyerId',
  );
  @override
  late final GeneratedColumn<String> buyerId = GeneratedColumn<String>(
    'buyer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES buyers (id)',
    ),
  );
  static const VerificationMeta _buyerNameMeta = const VerificationMeta(
    'buyerName',
  );
  @override
  late final GeneratedColumn<String> buyerName = GeneratedColumn<String>(
    'buyer_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _destinationNameMeta = const VerificationMeta(
    'destinationName',
  );
  @override
  late final GeneratedColumn<String> destinationName = GeneratedColumn<String>(
    'destination_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deliveryDateMeta = const VerificationMeta(
    'deliveryDate',
  );
  @override
  late final GeneratedColumn<String> deliveryDate = GeneratedColumn<String>(
    'delivery_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confirmedAtMeta = const VerificationMeta(
    'confirmedAt',
  );
  @override
  late final GeneratedColumn<String> confirmedAt = GeneratedColumn<String>(
    'confirmed_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    folio,
    buyerId,
    buyerName,
    destinationName,
    deliveryDate,
    status,
    notes,
    createdAt,
    confirmedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'delivery_cutoffs';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeliveryCutoff> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('folio')) {
      context.handle(
        _folioMeta,
        folio.isAcceptableOrUnknown(data['folio']!, _folioMeta),
      );
    } else if (isInserting) {
      context.missing(_folioMeta);
    }
    if (data.containsKey('buyer_id')) {
      context.handle(
        _buyerIdMeta,
        buyerId.isAcceptableOrUnknown(data['buyer_id']!, _buyerIdMeta),
      );
    }
    if (data.containsKey('buyer_name')) {
      context.handle(
        _buyerNameMeta,
        buyerName.isAcceptableOrUnknown(data['buyer_name']!, _buyerNameMeta),
      );
    }
    if (data.containsKey('destination_name')) {
      context.handle(
        _destinationNameMeta,
        destinationName.isAcceptableOrUnknown(
          data['destination_name']!,
          _destinationNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationNameMeta);
    }
    if (data.containsKey('delivery_date')) {
      context.handle(
        _deliveryDateMeta,
        deliveryDate.isAcceptableOrUnknown(
          data['delivery_date']!,
          _deliveryDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deliveryDateMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('confirmed_at')) {
      context.handle(
        _confirmedAtMeta,
        confirmedAt.isAcceptableOrUnknown(
          data['confirmed_at']!,
          _confirmedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeliveryCutoff map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeliveryCutoff(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      folio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folio'],
      )!,
      buyerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}buyer_id'],
      ),
      buyerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}buyer_name'],
      ),
      destinationName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_name'],
      )!,
      deliveryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delivery_date'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      confirmedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}confirmed_at'],
      ),
    );
  }

  @override
  $DeliveryCutoffsTable createAlias(String alias) {
    return $DeliveryCutoffsTable(attachedDatabase, alias);
  }
}

class DeliveryCutoff extends DataClass implements Insertable<DeliveryCutoff> {
  final String id;
  final String folio;
  final String? buyerId;
  final String? buyerName;
  final String destinationName;
  final String deliveryDate;
  final String status;
  final String? notes;
  final String createdAt;
  final String? confirmedAt;
  const DeliveryCutoff({
    required this.id,
    required this.folio,
    this.buyerId,
    this.buyerName,
    required this.destinationName,
    required this.deliveryDate,
    required this.status,
    this.notes,
    required this.createdAt,
    this.confirmedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['folio'] = Variable<String>(folio);
    if (!nullToAbsent || buyerId != null) {
      map['buyer_id'] = Variable<String>(buyerId);
    }
    if (!nullToAbsent || buyerName != null) {
      map['buyer_name'] = Variable<String>(buyerName);
    }
    map['destination_name'] = Variable<String>(destinationName);
    map['delivery_date'] = Variable<String>(deliveryDate);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || confirmedAt != null) {
      map['confirmed_at'] = Variable<String>(confirmedAt);
    }
    return map;
  }

  DeliveryCutoffsCompanion toCompanion(bool nullToAbsent) {
    return DeliveryCutoffsCompanion(
      id: Value(id),
      folio: Value(folio),
      buyerId: buyerId == null && nullToAbsent
          ? const Value.absent()
          : Value(buyerId),
      buyerName: buyerName == null && nullToAbsent
          ? const Value.absent()
          : Value(buyerName),
      destinationName: Value(destinationName),
      deliveryDate: Value(deliveryDate),
      status: Value(status),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      confirmedAt: confirmedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(confirmedAt),
    );
  }

  factory DeliveryCutoff.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeliveryCutoff(
      id: serializer.fromJson<String>(json['id']),
      folio: serializer.fromJson<String>(json['folio']),
      buyerId: serializer.fromJson<String?>(json['buyerId']),
      buyerName: serializer.fromJson<String?>(json['buyerName']),
      destinationName: serializer.fromJson<String>(json['destinationName']),
      deliveryDate: serializer.fromJson<String>(json['deliveryDate']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      confirmedAt: serializer.fromJson<String?>(json['confirmedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'folio': serializer.toJson<String>(folio),
      'buyerId': serializer.toJson<String?>(buyerId),
      'buyerName': serializer.toJson<String?>(buyerName),
      'destinationName': serializer.toJson<String>(destinationName),
      'deliveryDate': serializer.toJson<String>(deliveryDate),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'confirmedAt': serializer.toJson<String?>(confirmedAt),
    };
  }

  DeliveryCutoff copyWith({
    String? id,
    String? folio,
    Value<String?> buyerId = const Value.absent(),
    Value<String?> buyerName = const Value.absent(),
    String? destinationName,
    String? deliveryDate,
    String? status,
    Value<String?> notes = const Value.absent(),
    String? createdAt,
    Value<String?> confirmedAt = const Value.absent(),
  }) => DeliveryCutoff(
    id: id ?? this.id,
    folio: folio ?? this.folio,
    buyerId: buyerId.present ? buyerId.value : this.buyerId,
    buyerName: buyerName.present ? buyerName.value : this.buyerName,
    destinationName: destinationName ?? this.destinationName,
    deliveryDate: deliveryDate ?? this.deliveryDate,
    status: status ?? this.status,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    confirmedAt: confirmedAt.present ? confirmedAt.value : this.confirmedAt,
  );
  DeliveryCutoff copyWithCompanion(DeliveryCutoffsCompanion data) {
    return DeliveryCutoff(
      id: data.id.present ? data.id.value : this.id,
      folio: data.folio.present ? data.folio.value : this.folio,
      buyerId: data.buyerId.present ? data.buyerId.value : this.buyerId,
      buyerName: data.buyerName.present ? data.buyerName.value : this.buyerName,
      destinationName: data.destinationName.present
          ? data.destinationName.value
          : this.destinationName,
      deliveryDate: data.deliveryDate.present
          ? data.deliveryDate.value
          : this.deliveryDate,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      confirmedAt: data.confirmedAt.present
          ? data.confirmedAt.value
          : this.confirmedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeliveryCutoff(')
          ..write('id: $id, ')
          ..write('folio: $folio, ')
          ..write('buyerId: $buyerId, ')
          ..write('buyerName: $buyerName, ')
          ..write('destinationName: $destinationName, ')
          ..write('deliveryDate: $deliveryDate, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('confirmedAt: $confirmedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    folio,
    buyerId,
    buyerName,
    destinationName,
    deliveryDate,
    status,
    notes,
    createdAt,
    confirmedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeliveryCutoff &&
          other.id == this.id &&
          other.folio == this.folio &&
          other.buyerId == this.buyerId &&
          other.buyerName == this.buyerName &&
          other.destinationName == this.destinationName &&
          other.deliveryDate == this.deliveryDate &&
          other.status == this.status &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.confirmedAt == this.confirmedAt);
}

class DeliveryCutoffsCompanion extends UpdateCompanion<DeliveryCutoff> {
  final Value<String> id;
  final Value<String> folio;
  final Value<String?> buyerId;
  final Value<String?> buyerName;
  final Value<String> destinationName;
  final Value<String> deliveryDate;
  final Value<String> status;
  final Value<String?> notes;
  final Value<String> createdAt;
  final Value<String?> confirmedAt;
  final Value<int> rowid;
  const DeliveryCutoffsCompanion({
    this.id = const Value.absent(),
    this.folio = const Value.absent(),
    this.buyerId = const Value.absent(),
    this.buyerName = const Value.absent(),
    this.destinationName = const Value.absent(),
    this.deliveryDate = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.confirmedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeliveryCutoffsCompanion.insert({
    required String id,
    required String folio,
    this.buyerId = const Value.absent(),
    this.buyerName = const Value.absent(),
    required String destinationName,
    required String deliveryDate,
    required String status,
    this.notes = const Value.absent(),
    required String createdAt,
    this.confirmedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       folio = Value(folio),
       destinationName = Value(destinationName),
       deliveryDate = Value(deliveryDate),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<DeliveryCutoff> custom({
    Expression<String>? id,
    Expression<String>? folio,
    Expression<String>? buyerId,
    Expression<String>? buyerName,
    Expression<String>? destinationName,
    Expression<String>? deliveryDate,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? confirmedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (folio != null) 'folio': folio,
      if (buyerId != null) 'buyer_id': buyerId,
      if (buyerName != null) 'buyer_name': buyerName,
      if (destinationName != null) 'destination_name': destinationName,
      if (deliveryDate != null) 'delivery_date': deliveryDate,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (confirmedAt != null) 'confirmed_at': confirmedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeliveryCutoffsCompanion copyWith({
    Value<String>? id,
    Value<String>? folio,
    Value<String?>? buyerId,
    Value<String?>? buyerName,
    Value<String>? destinationName,
    Value<String>? deliveryDate,
    Value<String>? status,
    Value<String?>? notes,
    Value<String>? createdAt,
    Value<String?>? confirmedAt,
    Value<int>? rowid,
  }) {
    return DeliveryCutoffsCompanion(
      id: id ?? this.id,
      folio: folio ?? this.folio,
      buyerId: buyerId ?? this.buyerId,
      buyerName: buyerName ?? this.buyerName,
      destinationName: destinationName ?? this.destinationName,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (folio.present) {
      map['folio'] = Variable<String>(folio.value);
    }
    if (buyerId.present) {
      map['buyer_id'] = Variable<String>(buyerId.value);
    }
    if (buyerName.present) {
      map['buyer_name'] = Variable<String>(buyerName.value);
    }
    if (destinationName.present) {
      map['destination_name'] = Variable<String>(destinationName.value);
    }
    if (deliveryDate.present) {
      map['delivery_date'] = Variable<String>(deliveryDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (confirmedAt.present) {
      map['confirmed_at'] = Variable<String>(confirmedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeliveryCutoffsCompanion(')
          ..write('id: $id, ')
          ..write('folio: $folio, ')
          ..write('buyerId: $buyerId, ')
          ..write('buyerName: $buyerName, ')
          ..write('destinationName: $destinationName, ')
          ..write('deliveryDate: $deliveryDate, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('confirmedAt: $confirmedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeliveryPackagesTable extends DeliveryPackages
    with TableInfo<$DeliveryPackagesTable, DeliveryPackage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeliveryPackagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deliveryCutoffIdMeta = const VerificationMeta(
    'deliveryCutoffId',
  );
  @override
  late final GeneratedColumn<String> deliveryCutoffId = GeneratedColumn<String>(
    'delivery_cutoff_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES delivery_cutoffs (id)',
    ),
  );
  static const VerificationMeta _materialIdMeta = const VerificationMeta(
    'materialId',
  );
  @override
  late final GeneratedColumn<String> materialId = GeneratedColumn<String>(
    'material_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES materials (id)',
    ),
  );
  static const VerificationMeta _materialNameMeta = const VerificationMeta(
    'materialName',
  );
  @override
  late final GeneratedColumn<String> materialName = GeneratedColumn<String>(
    'material_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _materialSymbolMeta = const VerificationMeta(
    'materialSymbol',
  );
  @override
  late final GeneratedColumn<String> materialSymbol = GeneratedColumn<String>(
    'material_symbol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _classificationLabelMeta =
      const VerificationMeta('classificationLabel');
  @override
  late final GeneratedColumn<String> classificationLabel =
      GeneratedColumn<String>(
        'classification_label',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('Limpio'),
      );
  static const VerificationMeta _packageTypeMeta = const VerificationMeta(
    'packageType',
  );
  @override
  late final GeneratedColumn<String> packageType = GeneratedColumn<String>(
    'package_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packageCountMeta = const VerificationMeta(
    'packageCount',
  );
  @override
  late final GeneratedColumn<int> packageCount = GeneratedColumn<int>(
    'package_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _netWeightGramsMeta = const VerificationMeta(
    'netWeightGrams',
  );
  @override
  late final GeneratedColumn<int> netWeightGrams = GeneratedColumn<int>(
    'net_weight_grams',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shrinkagePctBasisPointsMeta =
      const VerificationMeta('shrinkagePctBasisPoints');
  @override
  late final GeneratedColumn<int> shrinkagePctBasisPoints =
      GeneratedColumn<int>(
        'shrinkage_pct_basis_points',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _referencePricePerKgCentsMeta =
      const VerificationMeta('referencePricePerKgCents');
  @override
  late final GeneratedColumn<int> referencePricePerKgCents =
      GeneratedColumn<int>(
        'reference_price_per_kg_cents',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _salePricePerKgCentsMeta =
      const VerificationMeta('salePricePerKgCents');
  @override
  late final GeneratedColumn<int> salePricePerKgCents = GeneratedColumn<int>(
    'sale_price_per_kg_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deliveryCutoffId,
    materialId,
    materialName,
    materialSymbol,
    classificationLabel,
    packageType,
    packageCount,
    netWeightGrams,
    shrinkagePctBasisPoints,
    referencePricePerKgCents,
    salePricePerKgCents,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'delivery_packages';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeliveryPackage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('delivery_cutoff_id')) {
      context.handle(
        _deliveryCutoffIdMeta,
        deliveryCutoffId.isAcceptableOrUnknown(
          data['delivery_cutoff_id']!,
          _deliveryCutoffIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deliveryCutoffIdMeta);
    }
    if (data.containsKey('material_id')) {
      context.handle(
        _materialIdMeta,
        materialId.isAcceptableOrUnknown(data['material_id']!, _materialIdMeta),
      );
    } else if (isInserting) {
      context.missing(_materialIdMeta);
    }
    if (data.containsKey('material_name')) {
      context.handle(
        _materialNameMeta,
        materialName.isAcceptableOrUnknown(
          data['material_name']!,
          _materialNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_materialNameMeta);
    }
    if (data.containsKey('material_symbol')) {
      context.handle(
        _materialSymbolMeta,
        materialSymbol.isAcceptableOrUnknown(
          data['material_symbol']!,
          _materialSymbolMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_materialSymbolMeta);
    }
    if (data.containsKey('classification_label')) {
      context.handle(
        _classificationLabelMeta,
        classificationLabel.isAcceptableOrUnknown(
          data['classification_label']!,
          _classificationLabelMeta,
        ),
      );
    }
    if (data.containsKey('package_type')) {
      context.handle(
        _packageTypeMeta,
        packageType.isAcceptableOrUnknown(
          data['package_type']!,
          _packageTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packageTypeMeta);
    }
    if (data.containsKey('package_count')) {
      context.handle(
        _packageCountMeta,
        packageCount.isAcceptableOrUnknown(
          data['package_count']!,
          _packageCountMeta,
        ),
      );
    }
    if (data.containsKey('net_weight_grams')) {
      context.handle(
        _netWeightGramsMeta,
        netWeightGrams.isAcceptableOrUnknown(
          data['net_weight_grams']!,
          _netWeightGramsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_netWeightGramsMeta);
    }
    if (data.containsKey('shrinkage_pct_basis_points')) {
      context.handle(
        _shrinkagePctBasisPointsMeta,
        shrinkagePctBasisPoints.isAcceptableOrUnknown(
          data['shrinkage_pct_basis_points']!,
          _shrinkagePctBasisPointsMeta,
        ),
      );
    }
    if (data.containsKey('reference_price_per_kg_cents')) {
      context.handle(
        _referencePricePerKgCentsMeta,
        referencePricePerKgCents.isAcceptableOrUnknown(
          data['reference_price_per_kg_cents']!,
          _referencePricePerKgCentsMeta,
        ),
      );
    }
    if (data.containsKey('sale_price_per_kg_cents')) {
      context.handle(
        _salePricePerKgCentsMeta,
        salePricePerKgCents.isAcceptableOrUnknown(
          data['sale_price_per_kg_cents']!,
          _salePricePerKgCentsMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeliveryPackage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeliveryPackage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deliveryCutoffId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delivery_cutoff_id'],
      )!,
      materialId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material_id'],
      )!,
      materialName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material_name'],
      )!,
      materialSymbol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material_symbol'],
      )!,
      classificationLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}classification_label'],
      )!,
      packageType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_type'],
      )!,
      packageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}package_count'],
      )!,
      netWeightGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}net_weight_grams'],
      )!,
      shrinkagePctBasisPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shrinkage_pct_basis_points'],
      )!,
      referencePricePerKgCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reference_price_per_kg_cents'],
      )!,
      salePricePerKgCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sale_price_per_kg_cents'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DeliveryPackagesTable createAlias(String alias) {
    return $DeliveryPackagesTable(attachedDatabase, alias);
  }
}

class DeliveryPackage extends DataClass implements Insertable<DeliveryPackage> {
  final String id;
  final String deliveryCutoffId;
  final String materialId;
  final String materialName;
  final String materialSymbol;
  final String classificationLabel;
  final String packageType;
  final int packageCount;
  final int netWeightGrams;
  final int shrinkagePctBasisPoints;
  final int referencePricePerKgCents;
  final int salePricePerKgCents;
  final String? notes;
  final String createdAt;
  const DeliveryPackage({
    required this.id,
    required this.deliveryCutoffId,
    required this.materialId,
    required this.materialName,
    required this.materialSymbol,
    required this.classificationLabel,
    required this.packageType,
    required this.packageCount,
    required this.netWeightGrams,
    required this.shrinkagePctBasisPoints,
    required this.referencePricePerKgCents,
    required this.salePricePerKgCents,
    this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['delivery_cutoff_id'] = Variable<String>(deliveryCutoffId);
    map['material_id'] = Variable<String>(materialId);
    map['material_name'] = Variable<String>(materialName);
    map['material_symbol'] = Variable<String>(materialSymbol);
    map['classification_label'] = Variable<String>(classificationLabel);
    map['package_type'] = Variable<String>(packageType);
    map['package_count'] = Variable<int>(packageCount);
    map['net_weight_grams'] = Variable<int>(netWeightGrams);
    map['shrinkage_pct_basis_points'] = Variable<int>(shrinkagePctBasisPoints);
    map['reference_price_per_kg_cents'] = Variable<int>(
      referencePricePerKgCents,
    );
    map['sale_price_per_kg_cents'] = Variable<int>(salePricePerKgCents);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  DeliveryPackagesCompanion toCompanion(bool nullToAbsent) {
    return DeliveryPackagesCompanion(
      id: Value(id),
      deliveryCutoffId: Value(deliveryCutoffId),
      materialId: Value(materialId),
      materialName: Value(materialName),
      materialSymbol: Value(materialSymbol),
      classificationLabel: Value(classificationLabel),
      packageType: Value(packageType),
      packageCount: Value(packageCount),
      netWeightGrams: Value(netWeightGrams),
      shrinkagePctBasisPoints: Value(shrinkagePctBasisPoints),
      referencePricePerKgCents: Value(referencePricePerKgCents),
      salePricePerKgCents: Value(salePricePerKgCents),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory DeliveryPackage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeliveryPackage(
      id: serializer.fromJson<String>(json['id']),
      deliveryCutoffId: serializer.fromJson<String>(json['deliveryCutoffId']),
      materialId: serializer.fromJson<String>(json['materialId']),
      materialName: serializer.fromJson<String>(json['materialName']),
      materialSymbol: serializer.fromJson<String>(json['materialSymbol']),
      classificationLabel: serializer.fromJson<String>(
        json['classificationLabel'],
      ),
      packageType: serializer.fromJson<String>(json['packageType']),
      packageCount: serializer.fromJson<int>(json['packageCount']),
      netWeightGrams: serializer.fromJson<int>(json['netWeightGrams']),
      shrinkagePctBasisPoints: serializer.fromJson<int>(
        json['shrinkagePctBasisPoints'],
      ),
      referencePricePerKgCents: serializer.fromJson<int>(
        json['referencePricePerKgCents'],
      ),
      salePricePerKgCents: serializer.fromJson<int>(
        json['salePricePerKgCents'],
      ),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deliveryCutoffId': serializer.toJson<String>(deliveryCutoffId),
      'materialId': serializer.toJson<String>(materialId),
      'materialName': serializer.toJson<String>(materialName),
      'materialSymbol': serializer.toJson<String>(materialSymbol),
      'classificationLabel': serializer.toJson<String>(classificationLabel),
      'packageType': serializer.toJson<String>(packageType),
      'packageCount': serializer.toJson<int>(packageCount),
      'netWeightGrams': serializer.toJson<int>(netWeightGrams),
      'shrinkagePctBasisPoints': serializer.toJson<int>(
        shrinkagePctBasisPoints,
      ),
      'referencePricePerKgCents': serializer.toJson<int>(
        referencePricePerKgCents,
      ),
      'salePricePerKgCents': serializer.toJson<int>(salePricePerKgCents),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  DeliveryPackage copyWith({
    String? id,
    String? deliveryCutoffId,
    String? materialId,
    String? materialName,
    String? materialSymbol,
    String? classificationLabel,
    String? packageType,
    int? packageCount,
    int? netWeightGrams,
    int? shrinkagePctBasisPoints,
    int? referencePricePerKgCents,
    int? salePricePerKgCents,
    Value<String?> notes = const Value.absent(),
    String? createdAt,
  }) => DeliveryPackage(
    id: id ?? this.id,
    deliveryCutoffId: deliveryCutoffId ?? this.deliveryCutoffId,
    materialId: materialId ?? this.materialId,
    materialName: materialName ?? this.materialName,
    materialSymbol: materialSymbol ?? this.materialSymbol,
    classificationLabel: classificationLabel ?? this.classificationLabel,
    packageType: packageType ?? this.packageType,
    packageCount: packageCount ?? this.packageCount,
    netWeightGrams: netWeightGrams ?? this.netWeightGrams,
    shrinkagePctBasisPoints:
        shrinkagePctBasisPoints ?? this.shrinkagePctBasisPoints,
    referencePricePerKgCents:
        referencePricePerKgCents ?? this.referencePricePerKgCents,
    salePricePerKgCents: salePricePerKgCents ?? this.salePricePerKgCents,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  DeliveryPackage copyWithCompanion(DeliveryPackagesCompanion data) {
    return DeliveryPackage(
      id: data.id.present ? data.id.value : this.id,
      deliveryCutoffId: data.deliveryCutoffId.present
          ? data.deliveryCutoffId.value
          : this.deliveryCutoffId,
      materialId: data.materialId.present
          ? data.materialId.value
          : this.materialId,
      materialName: data.materialName.present
          ? data.materialName.value
          : this.materialName,
      materialSymbol: data.materialSymbol.present
          ? data.materialSymbol.value
          : this.materialSymbol,
      classificationLabel: data.classificationLabel.present
          ? data.classificationLabel.value
          : this.classificationLabel,
      packageType: data.packageType.present
          ? data.packageType.value
          : this.packageType,
      packageCount: data.packageCount.present
          ? data.packageCount.value
          : this.packageCount,
      netWeightGrams: data.netWeightGrams.present
          ? data.netWeightGrams.value
          : this.netWeightGrams,
      shrinkagePctBasisPoints: data.shrinkagePctBasisPoints.present
          ? data.shrinkagePctBasisPoints.value
          : this.shrinkagePctBasisPoints,
      referencePricePerKgCents: data.referencePricePerKgCents.present
          ? data.referencePricePerKgCents.value
          : this.referencePricePerKgCents,
      salePricePerKgCents: data.salePricePerKgCents.present
          ? data.salePricePerKgCents.value
          : this.salePricePerKgCents,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeliveryPackage(')
          ..write('id: $id, ')
          ..write('deliveryCutoffId: $deliveryCutoffId, ')
          ..write('materialId: $materialId, ')
          ..write('materialName: $materialName, ')
          ..write('materialSymbol: $materialSymbol, ')
          ..write('classificationLabel: $classificationLabel, ')
          ..write('packageType: $packageType, ')
          ..write('packageCount: $packageCount, ')
          ..write('netWeightGrams: $netWeightGrams, ')
          ..write('shrinkagePctBasisPoints: $shrinkagePctBasisPoints, ')
          ..write('referencePricePerKgCents: $referencePricePerKgCents, ')
          ..write('salePricePerKgCents: $salePricePerKgCents, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deliveryCutoffId,
    materialId,
    materialName,
    materialSymbol,
    classificationLabel,
    packageType,
    packageCount,
    netWeightGrams,
    shrinkagePctBasisPoints,
    referencePricePerKgCents,
    salePricePerKgCents,
    notes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeliveryPackage &&
          other.id == this.id &&
          other.deliveryCutoffId == this.deliveryCutoffId &&
          other.materialId == this.materialId &&
          other.materialName == this.materialName &&
          other.materialSymbol == this.materialSymbol &&
          other.classificationLabel == this.classificationLabel &&
          other.packageType == this.packageType &&
          other.packageCount == this.packageCount &&
          other.netWeightGrams == this.netWeightGrams &&
          other.shrinkagePctBasisPoints == this.shrinkagePctBasisPoints &&
          other.referencePricePerKgCents == this.referencePricePerKgCents &&
          other.salePricePerKgCents == this.salePricePerKgCents &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class DeliveryPackagesCompanion extends UpdateCompanion<DeliveryPackage> {
  final Value<String> id;
  final Value<String> deliveryCutoffId;
  final Value<String> materialId;
  final Value<String> materialName;
  final Value<String> materialSymbol;
  final Value<String> classificationLabel;
  final Value<String> packageType;
  final Value<int> packageCount;
  final Value<int> netWeightGrams;
  final Value<int> shrinkagePctBasisPoints;
  final Value<int> referencePricePerKgCents;
  final Value<int> salePricePerKgCents;
  final Value<String?> notes;
  final Value<String> createdAt;
  final Value<int> rowid;
  const DeliveryPackagesCompanion({
    this.id = const Value.absent(),
    this.deliveryCutoffId = const Value.absent(),
    this.materialId = const Value.absent(),
    this.materialName = const Value.absent(),
    this.materialSymbol = const Value.absent(),
    this.classificationLabel = const Value.absent(),
    this.packageType = const Value.absent(),
    this.packageCount = const Value.absent(),
    this.netWeightGrams = const Value.absent(),
    this.shrinkagePctBasisPoints = const Value.absent(),
    this.referencePricePerKgCents = const Value.absent(),
    this.salePricePerKgCents = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeliveryPackagesCompanion.insert({
    required String id,
    required String deliveryCutoffId,
    required String materialId,
    required String materialName,
    required String materialSymbol,
    this.classificationLabel = const Value.absent(),
    required String packageType,
    this.packageCount = const Value.absent(),
    required int netWeightGrams,
    this.shrinkagePctBasisPoints = const Value.absent(),
    this.referencePricePerKgCents = const Value.absent(),
    this.salePricePerKgCents = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       deliveryCutoffId = Value(deliveryCutoffId),
       materialId = Value(materialId),
       materialName = Value(materialName),
       materialSymbol = Value(materialSymbol),
       packageType = Value(packageType),
       netWeightGrams = Value(netWeightGrams),
       createdAt = Value(createdAt);
  static Insertable<DeliveryPackage> custom({
    Expression<String>? id,
    Expression<String>? deliveryCutoffId,
    Expression<String>? materialId,
    Expression<String>? materialName,
    Expression<String>? materialSymbol,
    Expression<String>? classificationLabel,
    Expression<String>? packageType,
    Expression<int>? packageCount,
    Expression<int>? netWeightGrams,
    Expression<int>? shrinkagePctBasisPoints,
    Expression<int>? referencePricePerKgCents,
    Expression<int>? salePricePerKgCents,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deliveryCutoffId != null) 'delivery_cutoff_id': deliveryCutoffId,
      if (materialId != null) 'material_id': materialId,
      if (materialName != null) 'material_name': materialName,
      if (materialSymbol != null) 'material_symbol': materialSymbol,
      if (classificationLabel != null)
        'classification_label': classificationLabel,
      if (packageType != null) 'package_type': packageType,
      if (packageCount != null) 'package_count': packageCount,
      if (netWeightGrams != null) 'net_weight_grams': netWeightGrams,
      if (shrinkagePctBasisPoints != null)
        'shrinkage_pct_basis_points': shrinkagePctBasisPoints,
      if (referencePricePerKgCents != null)
        'reference_price_per_kg_cents': referencePricePerKgCents,
      if (salePricePerKgCents != null)
        'sale_price_per_kg_cents': salePricePerKgCents,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeliveryPackagesCompanion copyWith({
    Value<String>? id,
    Value<String>? deliveryCutoffId,
    Value<String>? materialId,
    Value<String>? materialName,
    Value<String>? materialSymbol,
    Value<String>? classificationLabel,
    Value<String>? packageType,
    Value<int>? packageCount,
    Value<int>? netWeightGrams,
    Value<int>? shrinkagePctBasisPoints,
    Value<int>? referencePricePerKgCents,
    Value<int>? salePricePerKgCents,
    Value<String?>? notes,
    Value<String>? createdAt,
    Value<int>? rowid,
  }) {
    return DeliveryPackagesCompanion(
      id: id ?? this.id,
      deliveryCutoffId: deliveryCutoffId ?? this.deliveryCutoffId,
      materialId: materialId ?? this.materialId,
      materialName: materialName ?? this.materialName,
      materialSymbol: materialSymbol ?? this.materialSymbol,
      classificationLabel: classificationLabel ?? this.classificationLabel,
      packageType: packageType ?? this.packageType,
      packageCount: packageCount ?? this.packageCount,
      netWeightGrams: netWeightGrams ?? this.netWeightGrams,
      shrinkagePctBasisPoints:
          shrinkagePctBasisPoints ?? this.shrinkagePctBasisPoints,
      referencePricePerKgCents:
          referencePricePerKgCents ?? this.referencePricePerKgCents,
      salePricePerKgCents: salePricePerKgCents ?? this.salePricePerKgCents,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deliveryCutoffId.present) {
      map['delivery_cutoff_id'] = Variable<String>(deliveryCutoffId.value);
    }
    if (materialId.present) {
      map['material_id'] = Variable<String>(materialId.value);
    }
    if (materialName.present) {
      map['material_name'] = Variable<String>(materialName.value);
    }
    if (materialSymbol.present) {
      map['material_symbol'] = Variable<String>(materialSymbol.value);
    }
    if (classificationLabel.present) {
      map['classification_label'] = Variable<String>(classificationLabel.value);
    }
    if (packageType.present) {
      map['package_type'] = Variable<String>(packageType.value);
    }
    if (packageCount.present) {
      map['package_count'] = Variable<int>(packageCount.value);
    }
    if (netWeightGrams.present) {
      map['net_weight_grams'] = Variable<int>(netWeightGrams.value);
    }
    if (shrinkagePctBasisPoints.present) {
      map['shrinkage_pct_basis_points'] = Variable<int>(
        shrinkagePctBasisPoints.value,
      );
    }
    if (referencePricePerKgCents.present) {
      map['reference_price_per_kg_cents'] = Variable<int>(
        referencePricePerKgCents.value,
      );
    }
    if (salePricePerKgCents.present) {
      map['sale_price_per_kg_cents'] = Variable<int>(salePricePerKgCents.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeliveryPackagesCompanion(')
          ..write('id: $id, ')
          ..write('deliveryCutoffId: $deliveryCutoffId, ')
          ..write('materialId: $materialId, ')
          ..write('materialName: $materialName, ')
          ..write('materialSymbol: $materialSymbol, ')
          ..write('classificationLabel: $classificationLabel, ')
          ..write('packageType: $packageType, ')
          ..write('packageCount: $packageCount, ')
          ..write('netWeightGrams: $netWeightGrams, ')
          ..write('shrinkagePctBasisPoints: $shrinkagePctBasisPoints, ')
          ..write('referencePricePerKgCents: $referencePricePerKgCents, ')
          ..write('salePricePerKgCents: $salePricePerKgCents, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BackupHistoryTable extends BackupHistory
    with TableInfo<$BackupHistoryTable, BackupHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BackupHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileSizeBytesMeta = const VerificationMeta(
    'fileSizeBytes',
  );
  @override
  late final GeneratedColumn<int> fileSizeBytes = GeneratedColumn<int>(
    'file_size_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    fileName,
    filePath,
    createdAt,
    fileSizeBytes,
    status,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'backup_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<BackupHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('file_size_bytes')) {
      context.handle(
        _fileSizeBytesMeta,
        fileSizeBytes.isAcceptableOrUnknown(
          data['file_size_bytes']!,
          _fileSizeBytesMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BackupHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BackupHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      fileSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size_bytes'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $BackupHistoryTable createAlias(String alias) {
    return $BackupHistoryTable(attachedDatabase, alias);
  }
}

class BackupHistoryData extends DataClass
    implements Insertable<BackupHistoryData> {
  final String id;
  final String code;
  final String fileName;
  final String filePath;
  final String createdAt;
  final int? fileSizeBytes;
  final String status;
  final String? notes;
  const BackupHistoryData({
    required this.id,
    required this.code,
    required this.fileName,
    required this.filePath,
    required this.createdAt,
    this.fileSizeBytes,
    required this.status,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['file_name'] = Variable<String>(fileName);
    map['file_path'] = Variable<String>(filePath);
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || fileSizeBytes != null) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  BackupHistoryCompanion toCompanion(bool nullToAbsent) {
    return BackupHistoryCompanion(
      id: Value(id),
      code: Value(code),
      fileName: Value(fileName),
      filePath: Value(filePath),
      createdAt: Value(createdAt),
      fileSizeBytes: fileSizeBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(fileSizeBytes),
      status: Value(status),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory BackupHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BackupHistoryData(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      fileName: serializer.fromJson<String>(json['fileName']),
      filePath: serializer.fromJson<String>(json['filePath']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      fileSizeBytes: serializer.fromJson<int?>(json['fileSizeBytes']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'fileName': serializer.toJson<String>(fileName),
      'filePath': serializer.toJson<String>(filePath),
      'createdAt': serializer.toJson<String>(createdAt),
      'fileSizeBytes': serializer.toJson<int?>(fileSizeBytes),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  BackupHistoryData copyWith({
    String? id,
    String? code,
    String? fileName,
    String? filePath,
    String? createdAt,
    Value<int?> fileSizeBytes = const Value.absent(),
    String? status,
    Value<String?> notes = const Value.absent(),
  }) => BackupHistoryData(
    id: id ?? this.id,
    code: code ?? this.code,
    fileName: fileName ?? this.fileName,
    filePath: filePath ?? this.filePath,
    createdAt: createdAt ?? this.createdAt,
    fileSizeBytes: fileSizeBytes.present
        ? fileSizeBytes.value
        : this.fileSizeBytes,
    status: status ?? this.status,
    notes: notes.present ? notes.value : this.notes,
  );
  BackupHistoryData copyWithCompanion(BackupHistoryCompanion data) {
    return BackupHistoryData(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      fileSizeBytes: data.fileSizeBytes.present
          ? data.fileSizeBytes.value
          : this.fileSizeBytes,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BackupHistoryData(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('fileName: $fileName, ')
          ..write('filePath: $filePath, ')
          ..write('createdAt: $createdAt, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('status: $status, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    code,
    fileName,
    filePath,
    createdAt,
    fileSizeBytes,
    status,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BackupHistoryData &&
          other.id == this.id &&
          other.code == this.code &&
          other.fileName == this.fileName &&
          other.filePath == this.filePath &&
          other.createdAt == this.createdAt &&
          other.fileSizeBytes == this.fileSizeBytes &&
          other.status == this.status &&
          other.notes == this.notes);
}

class BackupHistoryCompanion extends UpdateCompanion<BackupHistoryData> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> fileName;
  final Value<String> filePath;
  final Value<String> createdAt;
  final Value<int?> fileSizeBytes;
  final Value<String> status;
  final Value<String?> notes;
  final Value<int> rowid;
  const BackupHistoryCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.fileName = const Value.absent(),
    this.filePath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BackupHistoryCompanion.insert({
    required String id,
    required String code,
    required String fileName,
    required String filePath,
    required String createdAt,
    this.fileSizeBytes = const Value.absent(),
    required String status,
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       code = Value(code),
       fileName = Value(fileName),
       filePath = Value(filePath),
       createdAt = Value(createdAt),
       status = Value(status);
  static Insertable<BackupHistoryData> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? fileName,
    Expression<String>? filePath,
    Expression<String>? createdAt,
    Expression<int>? fileSizeBytes,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (fileName != null) 'file_name': fileName,
      if (filePath != null) 'file_path': filePath,
      if (createdAt != null) 'created_at': createdAt,
      if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BackupHistoryCompanion copyWith({
    Value<String>? id,
    Value<String>? code,
    Value<String>? fileName,
    Value<String>? filePath,
    Value<String>? createdAt,
    Value<int?>? fileSizeBytes,
    Value<String>? status,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return BackupHistoryCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
      createdAt: createdAt ?? this.createdAt,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (fileSizeBytes.present) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BackupHistoryCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('fileName: $fileName, ')
          ..write('filePath: $filePath, ')
          ..write('createdAt: $createdAt, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReportExportsTable extends ReportExports
    with TableInfo<$ReportExportsTable, ReportExport> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReportExportsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodTypeMeta = const VerificationMeta(
    'periodType',
  );
  @override
  late final GeneratedColumn<String> periodType = GeneratedColumn<String>(
    'period_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _classificationFilterMeta =
      const VerificationMeta('classificationFilter');
  @override
  late final GeneratedColumn<String> classificationFilter =
      GeneratedColumn<String>(
        'classification_filter',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _materialFilterMeta = const VerificationMeta(
    'materialFilter',
  );
  @override
  late final GeneratedColumn<String> materialFilter = GeneratedColumn<String>(
    'material_filter',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _includeFinancialSummaryMeta =
      const VerificationMeta('includeFinancialSummary');
  @override
  late final GeneratedColumn<bool> includeFinancialSummary =
      GeneratedColumn<bool>(
        'include_financial_summary',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("include_financial_summary" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _includeSellerAndRateDetailMeta =
      const VerificationMeta('includeSellerAndRateDetail');
  @override
  late final GeneratedColumn<bool> includeSellerAndRateDetail =
      GeneratedColumn<bool>(
        'include_seller_and_rate_detail',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("include_seller_and_rate_detail" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _recordCountMeta = const VerificationMeta(
    'recordCount',
  );
  @override
  late final GeneratedColumn<int> recordCount = GeneratedColumn<int>(
    'record_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalSpentCentsMeta = const VerificationMeta(
    'totalSpentCents',
  );
  @override
  late final GeneratedColumn<int> totalSpentCents = GeneratedColumn<int>(
    'total_spent_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sharedViaMeta = const VerificationMeta(
    'sharedVia',
  );
  @override
  late final GeneratedColumn<String> sharedVia = GeneratedColumn<String>(
    'shared_via',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    format,
    periodType,
    startDate,
    endDate,
    classificationFilter,
    materialFilter,
    includeFinancialSummary,
    includeSellerAndRateDetail,
    recordCount,
    totalSpentCents,
    fileName,
    filePath,
    sharedVia,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'report_exports';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReportExport> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('period_type')) {
      context.handle(
        _periodTypeMeta,
        periodType.isAcceptableOrUnknown(data['period_type']!, _periodTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_periodTypeMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('classification_filter')) {
      context.handle(
        _classificationFilterMeta,
        classificationFilter.isAcceptableOrUnknown(
          data['classification_filter']!,
          _classificationFilterMeta,
        ),
      );
    }
    if (data.containsKey('material_filter')) {
      context.handle(
        _materialFilterMeta,
        materialFilter.isAcceptableOrUnknown(
          data['material_filter']!,
          _materialFilterMeta,
        ),
      );
    }
    if (data.containsKey('include_financial_summary')) {
      context.handle(
        _includeFinancialSummaryMeta,
        includeFinancialSummary.isAcceptableOrUnknown(
          data['include_financial_summary']!,
          _includeFinancialSummaryMeta,
        ),
      );
    }
    if (data.containsKey('include_seller_and_rate_detail')) {
      context.handle(
        _includeSellerAndRateDetailMeta,
        includeSellerAndRateDetail.isAcceptableOrUnknown(
          data['include_seller_and_rate_detail']!,
          _includeSellerAndRateDetailMeta,
        ),
      );
    }
    if (data.containsKey('record_count')) {
      context.handle(
        _recordCountMeta,
        recordCount.isAcceptableOrUnknown(
          data['record_count']!,
          _recordCountMeta,
        ),
      );
    }
    if (data.containsKey('total_spent_cents')) {
      context.handle(
        _totalSpentCentsMeta,
        totalSpentCents.isAcceptableOrUnknown(
          data['total_spent_cents']!,
          _totalSpentCentsMeta,
        ),
      );
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('shared_via')) {
      context.handle(
        _sharedViaMeta,
        sharedVia.isAcceptableOrUnknown(data['shared_via']!, _sharedViaMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReportExport map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReportExport(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      periodType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_type'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      ),
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      ),
      classificationFilter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}classification_filter'],
      ),
      materialFilter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material_filter'],
      ),
      includeFinancialSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}include_financial_summary'],
      )!,
      includeSellerAndRateDetail: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}include_seller_and_rate_detail'],
      )!,
      recordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}record_count'],
      )!,
      totalSpentCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_spent_cents'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      sharedVia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shared_via'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ReportExportsTable createAlias(String alias) {
    return $ReportExportsTable(attachedDatabase, alias);
  }
}

class ReportExport extends DataClass implements Insertable<ReportExport> {
  final String id;
  final String format;
  final String periodType;
  final String? startDate;
  final String? endDate;
  final String? classificationFilter;
  final String? materialFilter;
  final bool includeFinancialSummary;
  final bool includeSellerAndRateDetail;
  final int recordCount;
  final int totalSpentCents;
  final String fileName;
  final String filePath;
  final String? sharedVia;
  final String createdAt;
  const ReportExport({
    required this.id,
    required this.format,
    required this.periodType,
    this.startDate,
    this.endDate,
    this.classificationFilter,
    this.materialFilter,
    required this.includeFinancialSummary,
    required this.includeSellerAndRateDetail,
    required this.recordCount,
    required this.totalSpentCents,
    required this.fileName,
    required this.filePath,
    this.sharedVia,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['format'] = Variable<String>(format);
    map['period_type'] = Variable<String>(periodType);
    if (!nullToAbsent || startDate != null) {
      map['start_date'] = Variable<String>(startDate);
    }
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    if (!nullToAbsent || classificationFilter != null) {
      map['classification_filter'] = Variable<String>(classificationFilter);
    }
    if (!nullToAbsent || materialFilter != null) {
      map['material_filter'] = Variable<String>(materialFilter);
    }
    map['include_financial_summary'] = Variable<bool>(includeFinancialSummary);
    map['include_seller_and_rate_detail'] = Variable<bool>(
      includeSellerAndRateDetail,
    );
    map['record_count'] = Variable<int>(recordCount);
    map['total_spent_cents'] = Variable<int>(totalSpentCents);
    map['file_name'] = Variable<String>(fileName);
    map['file_path'] = Variable<String>(filePath);
    if (!nullToAbsent || sharedVia != null) {
      map['shared_via'] = Variable<String>(sharedVia);
    }
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  ReportExportsCompanion toCompanion(bool nullToAbsent) {
    return ReportExportsCompanion(
      id: Value(id),
      format: Value(format),
      periodType: Value(periodType),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      classificationFilter: classificationFilter == null && nullToAbsent
          ? const Value.absent()
          : Value(classificationFilter),
      materialFilter: materialFilter == null && nullToAbsent
          ? const Value.absent()
          : Value(materialFilter),
      includeFinancialSummary: Value(includeFinancialSummary),
      includeSellerAndRateDetail: Value(includeSellerAndRateDetail),
      recordCount: Value(recordCount),
      totalSpentCents: Value(totalSpentCents),
      fileName: Value(fileName),
      filePath: Value(filePath),
      sharedVia: sharedVia == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedVia),
      createdAt: Value(createdAt),
    );
  }

  factory ReportExport.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReportExport(
      id: serializer.fromJson<String>(json['id']),
      format: serializer.fromJson<String>(json['format']),
      periodType: serializer.fromJson<String>(json['periodType']),
      startDate: serializer.fromJson<String?>(json['startDate']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      classificationFilter: serializer.fromJson<String?>(
        json['classificationFilter'],
      ),
      materialFilter: serializer.fromJson<String?>(json['materialFilter']),
      includeFinancialSummary: serializer.fromJson<bool>(
        json['includeFinancialSummary'],
      ),
      includeSellerAndRateDetail: serializer.fromJson<bool>(
        json['includeSellerAndRateDetail'],
      ),
      recordCount: serializer.fromJson<int>(json['recordCount']),
      totalSpentCents: serializer.fromJson<int>(json['totalSpentCents']),
      fileName: serializer.fromJson<String>(json['fileName']),
      filePath: serializer.fromJson<String>(json['filePath']),
      sharedVia: serializer.fromJson<String?>(json['sharedVia']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'format': serializer.toJson<String>(format),
      'periodType': serializer.toJson<String>(periodType),
      'startDate': serializer.toJson<String?>(startDate),
      'endDate': serializer.toJson<String?>(endDate),
      'classificationFilter': serializer.toJson<String?>(classificationFilter),
      'materialFilter': serializer.toJson<String?>(materialFilter),
      'includeFinancialSummary': serializer.toJson<bool>(
        includeFinancialSummary,
      ),
      'includeSellerAndRateDetail': serializer.toJson<bool>(
        includeSellerAndRateDetail,
      ),
      'recordCount': serializer.toJson<int>(recordCount),
      'totalSpentCents': serializer.toJson<int>(totalSpentCents),
      'fileName': serializer.toJson<String>(fileName),
      'filePath': serializer.toJson<String>(filePath),
      'sharedVia': serializer.toJson<String?>(sharedVia),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  ReportExport copyWith({
    String? id,
    String? format,
    String? periodType,
    Value<String?> startDate = const Value.absent(),
    Value<String?> endDate = const Value.absent(),
    Value<String?> classificationFilter = const Value.absent(),
    Value<String?> materialFilter = const Value.absent(),
    bool? includeFinancialSummary,
    bool? includeSellerAndRateDetail,
    int? recordCount,
    int? totalSpentCents,
    String? fileName,
    String? filePath,
    Value<String?> sharedVia = const Value.absent(),
    String? createdAt,
  }) => ReportExport(
    id: id ?? this.id,
    format: format ?? this.format,
    periodType: periodType ?? this.periodType,
    startDate: startDate.present ? startDate.value : this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    classificationFilter: classificationFilter.present
        ? classificationFilter.value
        : this.classificationFilter,
    materialFilter: materialFilter.present
        ? materialFilter.value
        : this.materialFilter,
    includeFinancialSummary:
        includeFinancialSummary ?? this.includeFinancialSummary,
    includeSellerAndRateDetail:
        includeSellerAndRateDetail ?? this.includeSellerAndRateDetail,
    recordCount: recordCount ?? this.recordCount,
    totalSpentCents: totalSpentCents ?? this.totalSpentCents,
    fileName: fileName ?? this.fileName,
    filePath: filePath ?? this.filePath,
    sharedVia: sharedVia.present ? sharedVia.value : this.sharedVia,
    createdAt: createdAt ?? this.createdAt,
  );
  ReportExport copyWithCompanion(ReportExportsCompanion data) {
    return ReportExport(
      id: data.id.present ? data.id.value : this.id,
      format: data.format.present ? data.format.value : this.format,
      periodType: data.periodType.present
          ? data.periodType.value
          : this.periodType,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      classificationFilter: data.classificationFilter.present
          ? data.classificationFilter.value
          : this.classificationFilter,
      materialFilter: data.materialFilter.present
          ? data.materialFilter.value
          : this.materialFilter,
      includeFinancialSummary: data.includeFinancialSummary.present
          ? data.includeFinancialSummary.value
          : this.includeFinancialSummary,
      includeSellerAndRateDetail: data.includeSellerAndRateDetail.present
          ? data.includeSellerAndRateDetail.value
          : this.includeSellerAndRateDetail,
      recordCount: data.recordCount.present
          ? data.recordCount.value
          : this.recordCount,
      totalSpentCents: data.totalSpentCents.present
          ? data.totalSpentCents.value
          : this.totalSpentCents,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      sharedVia: data.sharedVia.present ? data.sharedVia.value : this.sharedVia,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReportExport(')
          ..write('id: $id, ')
          ..write('format: $format, ')
          ..write('periodType: $periodType, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('classificationFilter: $classificationFilter, ')
          ..write('materialFilter: $materialFilter, ')
          ..write('includeFinancialSummary: $includeFinancialSummary, ')
          ..write('includeSellerAndRateDetail: $includeSellerAndRateDetail, ')
          ..write('recordCount: $recordCount, ')
          ..write('totalSpentCents: $totalSpentCents, ')
          ..write('fileName: $fileName, ')
          ..write('filePath: $filePath, ')
          ..write('sharedVia: $sharedVia, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    format,
    periodType,
    startDate,
    endDate,
    classificationFilter,
    materialFilter,
    includeFinancialSummary,
    includeSellerAndRateDetail,
    recordCount,
    totalSpentCents,
    fileName,
    filePath,
    sharedVia,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReportExport &&
          other.id == this.id &&
          other.format == this.format &&
          other.periodType == this.periodType &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.classificationFilter == this.classificationFilter &&
          other.materialFilter == this.materialFilter &&
          other.includeFinancialSummary == this.includeFinancialSummary &&
          other.includeSellerAndRateDetail == this.includeSellerAndRateDetail &&
          other.recordCount == this.recordCount &&
          other.totalSpentCents == this.totalSpentCents &&
          other.fileName == this.fileName &&
          other.filePath == this.filePath &&
          other.sharedVia == this.sharedVia &&
          other.createdAt == this.createdAt);
}

class ReportExportsCompanion extends UpdateCompanion<ReportExport> {
  final Value<String> id;
  final Value<String> format;
  final Value<String> periodType;
  final Value<String?> startDate;
  final Value<String?> endDate;
  final Value<String?> classificationFilter;
  final Value<String?> materialFilter;
  final Value<bool> includeFinancialSummary;
  final Value<bool> includeSellerAndRateDetail;
  final Value<int> recordCount;
  final Value<int> totalSpentCents;
  final Value<String> fileName;
  final Value<String> filePath;
  final Value<String?> sharedVia;
  final Value<String> createdAt;
  final Value<int> rowid;
  const ReportExportsCompanion({
    this.id = const Value.absent(),
    this.format = const Value.absent(),
    this.periodType = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.classificationFilter = const Value.absent(),
    this.materialFilter = const Value.absent(),
    this.includeFinancialSummary = const Value.absent(),
    this.includeSellerAndRateDetail = const Value.absent(),
    this.recordCount = const Value.absent(),
    this.totalSpentCents = const Value.absent(),
    this.fileName = const Value.absent(),
    this.filePath = const Value.absent(),
    this.sharedVia = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReportExportsCompanion.insert({
    required String id,
    required String format,
    required String periodType,
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.classificationFilter = const Value.absent(),
    this.materialFilter = const Value.absent(),
    this.includeFinancialSummary = const Value.absent(),
    this.includeSellerAndRateDetail = const Value.absent(),
    this.recordCount = const Value.absent(),
    this.totalSpentCents = const Value.absent(),
    required String fileName,
    required String filePath,
    this.sharedVia = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       format = Value(format),
       periodType = Value(periodType),
       fileName = Value(fileName),
       filePath = Value(filePath),
       createdAt = Value(createdAt);
  static Insertable<ReportExport> custom({
    Expression<String>? id,
    Expression<String>? format,
    Expression<String>? periodType,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<String>? classificationFilter,
    Expression<String>? materialFilter,
    Expression<bool>? includeFinancialSummary,
    Expression<bool>? includeSellerAndRateDetail,
    Expression<int>? recordCount,
    Expression<int>? totalSpentCents,
    Expression<String>? fileName,
    Expression<String>? filePath,
    Expression<String>? sharedVia,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (format != null) 'format': format,
      if (periodType != null) 'period_type': periodType,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (classificationFilter != null)
        'classification_filter': classificationFilter,
      if (materialFilter != null) 'material_filter': materialFilter,
      if (includeFinancialSummary != null)
        'include_financial_summary': includeFinancialSummary,
      if (includeSellerAndRateDetail != null)
        'include_seller_and_rate_detail': includeSellerAndRateDetail,
      if (recordCount != null) 'record_count': recordCount,
      if (totalSpentCents != null) 'total_spent_cents': totalSpentCents,
      if (fileName != null) 'file_name': fileName,
      if (filePath != null) 'file_path': filePath,
      if (sharedVia != null) 'shared_via': sharedVia,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReportExportsCompanion copyWith({
    Value<String>? id,
    Value<String>? format,
    Value<String>? periodType,
    Value<String?>? startDate,
    Value<String?>? endDate,
    Value<String?>? classificationFilter,
    Value<String?>? materialFilter,
    Value<bool>? includeFinancialSummary,
    Value<bool>? includeSellerAndRateDetail,
    Value<int>? recordCount,
    Value<int>? totalSpentCents,
    Value<String>? fileName,
    Value<String>? filePath,
    Value<String?>? sharedVia,
    Value<String>? createdAt,
    Value<int>? rowid,
  }) {
    return ReportExportsCompanion(
      id: id ?? this.id,
      format: format ?? this.format,
      periodType: periodType ?? this.periodType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      classificationFilter: classificationFilter ?? this.classificationFilter,
      materialFilter: materialFilter ?? this.materialFilter,
      includeFinancialSummary:
          includeFinancialSummary ?? this.includeFinancialSummary,
      includeSellerAndRateDetail:
          includeSellerAndRateDetail ?? this.includeSellerAndRateDetail,
      recordCount: recordCount ?? this.recordCount,
      totalSpentCents: totalSpentCents ?? this.totalSpentCents,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
      sharedVia: sharedVia ?? this.sharedVia,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (periodType.present) {
      map['period_type'] = Variable<String>(periodType.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (classificationFilter.present) {
      map['classification_filter'] = Variable<String>(
        classificationFilter.value,
      );
    }
    if (materialFilter.present) {
      map['material_filter'] = Variable<String>(materialFilter.value);
    }
    if (includeFinancialSummary.present) {
      map['include_financial_summary'] = Variable<bool>(
        includeFinancialSummary.value,
      );
    }
    if (includeSellerAndRateDetail.present) {
      map['include_seller_and_rate_detail'] = Variable<bool>(
        includeSellerAndRateDetail.value,
      );
    }
    if (recordCount.present) {
      map['record_count'] = Variable<int>(recordCount.value);
    }
    if (totalSpentCents.present) {
      map['total_spent_cents'] = Variable<int>(totalSpentCents.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (sharedVia.present) {
      map['shared_via'] = Variable<String>(sharedVia.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReportExportsCompanion(')
          ..write('id: $id, ')
          ..write('format: $format, ')
          ..write('periodType: $periodType, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('classificationFilter: $classificationFilter, ')
          ..write('materialFilter: $materialFilter, ')
          ..write('includeFinancialSummary: $includeFinancialSummary, ')
          ..write('includeSellerAndRateDetail: $includeSellerAndRateDetail, ')
          ..write('recordCount: $recordCount, ')
          ..write('totalSpentCents: $totalSpentCents, ')
          ..write('fileName: $fileName, ')
          ..write('filePath: $filePath, ')
          ..write('sharedVia: $sharedVia, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MaterialsTableTable materialsTable = $MaterialsTableTable(this);
  late final $PurchasesTableTable purchasesTable = $PurchasesTableTable(this);
  late final $WasteRecordsTableTable wasteRecordsTable =
      $WasteRecordsTableTable(this);
  late final $MaterialClassificationsTable materialClassifications =
      $MaterialClassificationsTable(this);
  late final $CatalogMaterialsTable catalogMaterials = $CatalogMaterialsTable(
    this,
  );
  late final $SellersTable sellers = $SellersTable(this);
  late final $BuyersTable buyers = $BuyersTable(this);
  late final $PriceListsTable priceLists = $PriceListsTable(this);
  late final $PriceListItemsTable priceListItems = $PriceListItemsTable(this);
  late final $PurchaseTicketsTable purchaseTickets = $PurchaseTicketsTable(
    this,
  );
  late final $PurchaseTicketItemsTable purchaseTicketItems =
      $PurchaseTicketItemsTable(this);
  late final $InventoryMovementsTable inventoryMovements =
      $InventoryMovementsTable(this);
  late final $CashRegisterTable cashRegister = $CashRegisterTable(this);
  late final $CashMovementCategoriesTable cashMovementCategories =
      $CashMovementCategoriesTable(this);
  late final $CashMovementsTable cashMovements = $CashMovementsTable(this);
  late final $CashCutsTable cashCuts = $CashCutsTable(this);
  late final $DeliveryCutoffsTable deliveryCutoffs = $DeliveryCutoffsTable(
    this,
  );
  late final $DeliveryPackagesTable deliveryPackages = $DeliveryPackagesTable(
    this,
  );
  late final $BackupHistoryTable backupHistory = $BackupHistoryTable(this);
  late final $ReportExportsTable reportExports = $ReportExportsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    materialsTable,
    purchasesTable,
    wasteRecordsTable,
    materialClassifications,
    catalogMaterials,
    sellers,
    buyers,
    priceLists,
    priceListItems,
    purchaseTickets,
    purchaseTicketItems,
    inventoryMovements,
    cashRegister,
    cashMovementCategories,
    cashMovements,
    cashCuts,
    deliveryCutoffs,
    deliveryPackages,
    backupHistory,
    reportExports,
  ];
}

typedef $$MaterialsTableTableCreateCompanionBuilder =
    MaterialsTableCompanion Function({
      Value<int> id,
      required String name,
      required String materialType,
      Value<String> defaultUnit,
      Value<double> defaultPricePerUnit,
      Value<bool> isActive,
      Value<DateTime> createdAt,
    });
typedef $$MaterialsTableTableUpdateCompanionBuilder =
    MaterialsTableCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> materialType,
      Value<String> defaultUnit,
      Value<double> defaultPricePerUnit,
      Value<bool> isActive,
      Value<DateTime> createdAt,
    });

class $$MaterialsTableTableFilterComposer
    extends Composer<_$AppDatabase, $MaterialsTableTable> {
  $$MaterialsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get materialType => $composableBuilder(
    column: $table.materialType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultUnit => $composableBuilder(
    column: $table.defaultUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get defaultPricePerUnit => $composableBuilder(
    column: $table.defaultPricePerUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MaterialsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MaterialsTableTable> {
  $$MaterialsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get materialType => $composableBuilder(
    column: $table.materialType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultUnit => $composableBuilder(
    column: $table.defaultUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get defaultPricePerUnit => $composableBuilder(
    column: $table.defaultPricePerUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MaterialsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MaterialsTableTable> {
  $$MaterialsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get materialType => $composableBuilder(
    column: $table.materialType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultUnit => $composableBuilder(
    column: $table.defaultUnit,
    builder: (column) => column,
  );

  GeneratedColumn<double> get defaultPricePerUnit => $composableBuilder(
    column: $table.defaultPricePerUnit,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MaterialsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MaterialsTableTable,
          MaterialsTableData,
          $$MaterialsTableTableFilterComposer,
          $$MaterialsTableTableOrderingComposer,
          $$MaterialsTableTableAnnotationComposer,
          $$MaterialsTableTableCreateCompanionBuilder,
          $$MaterialsTableTableUpdateCompanionBuilder,
          (
            MaterialsTableData,
            BaseReferences<
              _$AppDatabase,
              $MaterialsTableTable,
              MaterialsTableData
            >,
          ),
          MaterialsTableData,
          PrefetchHooks Function()
        > {
  $$MaterialsTableTableTableManager(
    _$AppDatabase db,
    $MaterialsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaterialsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MaterialsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MaterialsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> materialType = const Value.absent(),
                Value<String> defaultUnit = const Value.absent(),
                Value<double> defaultPricePerUnit = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => MaterialsTableCompanion(
                id: id,
                name: name,
                materialType: materialType,
                defaultUnit: defaultUnit,
                defaultPricePerUnit: defaultPricePerUnit,
                isActive: isActive,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String materialType,
                Value<String> defaultUnit = const Value.absent(),
                Value<double> defaultPricePerUnit = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => MaterialsTableCompanion.insert(
                id: id,
                name: name,
                materialType: materialType,
                defaultUnit: defaultUnit,
                defaultPricePerUnit: defaultPricePerUnit,
                isActive: isActive,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MaterialsTableTable, MaterialsTableData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MaterialsTableTable,
                    MaterialsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MaterialsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MaterialsTableTable,
      MaterialsTableData,
      $$MaterialsTableTableFilterComposer,
      $$MaterialsTableTableOrderingComposer,
      $$MaterialsTableTableAnnotationComposer,
      $$MaterialsTableTableCreateCompanionBuilder,
      $$MaterialsTableTableUpdateCompanionBuilder,
      (
        MaterialsTableData,
        BaseReferences<_$AppDatabase, $MaterialsTableTable, MaterialsTableData>,
      ),
      MaterialsTableData,
      PrefetchHooks Function()
    >;
typedef $$PurchasesTableTableCreateCompanionBuilder =
    PurchasesTableCompanion Function({
      Value<int> id,
      required String materialType,
      required String quality,
      Value<String> unit,
      required double grossQuantity,
      Value<double> wasteQuantity,
      required double netQuantity,
      Value<double> wastePercentage,
      required double unitPrice,
      required double totalCost,
      Value<String?> supplierName,
      Value<String?> notes,
      required DateTime purchaseDate,
      Value<DateTime> createdAt,
    });
typedef $$PurchasesTableTableUpdateCompanionBuilder =
    PurchasesTableCompanion Function({
      Value<int> id,
      Value<String> materialType,
      Value<String> quality,
      Value<String> unit,
      Value<double> grossQuantity,
      Value<double> wasteQuantity,
      Value<double> netQuantity,
      Value<double> wastePercentage,
      Value<double> unitPrice,
      Value<double> totalCost,
      Value<String?> supplierName,
      Value<String?> notes,
      Value<DateTime> purchaseDate,
      Value<DateTime> createdAt,
    });

final class $$PurchasesTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PurchasesTableTable,
          PurchasesTableData
        > {
  $$PurchasesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $WasteRecordsTableTable,
    List<WasteRecordsTableData>
  >
  _wasteRecordsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.wasteRecordsTable,
        aliasName: 'purchases_table__id__waste_records_table__purchase_id',
      );

  $$WasteRecordsTableTableProcessedTableManager get wasteRecordsTableRefs {
    final manager = $$WasteRecordsTableTableTableManager(
      $_db,
      $_db.wasteRecordsTable,
    ).filter((f) => f.purchaseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _wasteRecordsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PurchasesTableTableFilterComposer
    extends Composer<_$AppDatabase, $PurchasesTableTable> {
  $$PurchasesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get materialType => $composableBuilder(
    column: $table.materialType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get grossQuantity => $composableBuilder(
    column: $table.grossQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get wasteQuantity => $composableBuilder(
    column: $table.wasteQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get netQuantity => $composableBuilder(
    column: $table.netQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get wastePercentage => $composableBuilder(
    column: $table.wastePercentage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalCost => $composableBuilder(
    column: $table.totalCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> wasteRecordsTableRefs(
    Expression<bool> Function($$WasteRecordsTableTableFilterComposer f) f,
  ) {
    final $$WasteRecordsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wasteRecordsTable,
      getReferencedColumn: (t) => t.purchaseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WasteRecordsTableTableFilterComposer(
            $db: $db,
            $table: $db.wasteRecordsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PurchasesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PurchasesTableTable> {
  $$PurchasesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get materialType => $composableBuilder(
    column: $table.materialType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get grossQuantity => $composableBuilder(
    column: $table.grossQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get wasteQuantity => $composableBuilder(
    column: $table.wasteQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get netQuantity => $composableBuilder(
    column: $table.netQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get wastePercentage => $composableBuilder(
    column: $table.wastePercentage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalCost => $composableBuilder(
    column: $table.totalCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PurchasesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PurchasesTableTable> {
  $$PurchasesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get materialType => $composableBuilder(
    column: $table.materialType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get quality =>
      $composableBuilder(column: $table.quality, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<double> get grossQuantity => $composableBuilder(
    column: $table.grossQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<double> get wasteQuantity => $composableBuilder(
    column: $table.wasteQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<double> get netQuantity => $composableBuilder(
    column: $table.netQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<double> get wastePercentage => $composableBuilder(
    column: $table.wastePercentage,
    builder: (column) => column,
  );

  GeneratedColumn<double> get unitPrice =>
      $composableBuilder(column: $table.unitPrice, builder: (column) => column);

  GeneratedColumn<double> get totalCost =>
      $composableBuilder(column: $table.totalCost, builder: (column) => column);

  GeneratedColumn<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> wasteRecordsTableRefs<T extends Object>(
    Expression<T> Function($$WasteRecordsTableTableAnnotationComposer a) f,
  ) {
    final $$WasteRecordsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.wasteRecordsTable,
          getReferencedColumn: (t) => t.purchaseId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WasteRecordsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.wasteRecordsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PurchasesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PurchasesTableTable,
          PurchasesTableData,
          $$PurchasesTableTableFilterComposer,
          $$PurchasesTableTableOrderingComposer,
          $$PurchasesTableTableAnnotationComposer,
          $$PurchasesTableTableCreateCompanionBuilder,
          $$PurchasesTableTableUpdateCompanionBuilder,
          (PurchasesTableData, $$PurchasesTableTableReferences),
          PurchasesTableData,
          PrefetchHooks Function({bool wasteRecordsTableRefs})
        > {
  $$PurchasesTableTableTableManager(
    _$AppDatabase db,
    $PurchasesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchasesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchasesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PurchasesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> materialType = const Value.absent(),
                Value<String> quality = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<double> grossQuantity = const Value.absent(),
                Value<double> wasteQuantity = const Value.absent(),
                Value<double> netQuantity = const Value.absent(),
                Value<double> wastePercentage = const Value.absent(),
                Value<double> unitPrice = const Value.absent(),
                Value<double> totalCost = const Value.absent(),
                Value<String?> supplierName = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> purchaseDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PurchasesTableCompanion(
                id: id,
                materialType: materialType,
                quality: quality,
                unit: unit,
                grossQuantity: grossQuantity,
                wasteQuantity: wasteQuantity,
                netQuantity: netQuantity,
                wastePercentage: wastePercentage,
                unitPrice: unitPrice,
                totalCost: totalCost,
                supplierName: supplierName,
                notes: notes,
                purchaseDate: purchaseDate,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String materialType,
                required String quality,
                Value<String> unit = const Value.absent(),
                required double grossQuantity,
                Value<double> wasteQuantity = const Value.absent(),
                required double netQuantity,
                Value<double> wastePercentage = const Value.absent(),
                required double unitPrice,
                required double totalCost,
                Value<String?> supplierName = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime purchaseDate,
                Value<DateTime> createdAt = const Value.absent(),
              }) => PurchasesTableCompanion.insert(
                id: id,
                materialType: materialType,
                quality: quality,
                unit: unit,
                grossQuantity: grossQuantity,
                wasteQuantity: wasteQuantity,
                netQuantity: netQuantity,
                wastePercentage: wastePercentage,
                unitPrice: unitPrice,
                totalCost: totalCost,
                supplierName: supplierName,
                notes: notes,
                purchaseDate: purchaseDate,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PurchasesTableTable, PurchasesTableData>(table),
                  $$PurchasesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wasteRecordsTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (wasteRecordsTableRefs) db.wasteRecordsTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (wasteRecordsTableRefs)
                    await $_getPrefetchedDataByColumns<
                      PurchasesTableData,
                      $PurchasesTableTable,
                      WasteRecordsTableData,
                      $WasteRecordsTableTable
                    >(
                      currentTable: table,
                      referencedTable: $$PurchasesTableTableReferences
                          ._wasteRecordsTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PurchasesTableTableReferences(
                            db,
                            table,
                            p0,
                          ).wasteRecordsTableRefs,
                      currentColumn: 'id',
                      referencedColumn: 'purchase_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PurchasesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PurchasesTableTable,
      PurchasesTableData,
      $$PurchasesTableTableFilterComposer,
      $$PurchasesTableTableOrderingComposer,
      $$PurchasesTableTableAnnotationComposer,
      $$PurchasesTableTableCreateCompanionBuilder,
      $$PurchasesTableTableUpdateCompanionBuilder,
      (PurchasesTableData, $$PurchasesTableTableReferences),
      PurchasesTableData,
      PrefetchHooks Function({bool wasteRecordsTableRefs})
    >;
typedef $$WasteRecordsTableTableCreateCompanionBuilder =
    WasteRecordsTableCompanion Function({
      Value<int> id,
      Value<int?> purchaseId,
      required String materialType,
      required double wasteAmount,
      Value<String> unit,
      required String reason,
      Value<String?> notes,
      Value<DateTime> recordedAt,
    });
typedef $$WasteRecordsTableTableUpdateCompanionBuilder =
    WasteRecordsTableCompanion Function({
      Value<int> id,
      Value<int?> purchaseId,
      Value<String> materialType,
      Value<double> wasteAmount,
      Value<String> unit,
      Value<String> reason,
      Value<String?> notes,
      Value<DateTime> recordedAt,
    });

final class $$WasteRecordsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $WasteRecordsTableTable,
          WasteRecordsTableData
        > {
  $$WasteRecordsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PurchasesTableTable _purchaseIdTable(_$AppDatabase db) => db
      .purchasesTable
      .createAlias('waste_records_table__purchase_id__purchases_table__id');

  $$PurchasesTableTableProcessedTableManager? get purchaseId {
    final $_column = $_itemColumn<int>('purchase_id');
    if ($_column == null) return null;
    final manager = $$PurchasesTableTableTableManager(
      $_db,
      $_db.purchasesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_purchaseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WasteRecordsTableTableFilterComposer
    extends Composer<_$AppDatabase, $WasteRecordsTableTable> {
  $$WasteRecordsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get materialType => $composableBuilder(
    column: $table.materialType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get wasteAmount => $composableBuilder(
    column: $table.wasteAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PurchasesTableTableFilterComposer get purchaseId {
    final $$PurchasesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseId,
      referencedTable: $db.purchasesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchasesTableTableFilterComposer(
            $db: $db,
            $table: $db.purchasesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WasteRecordsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WasteRecordsTableTable> {
  $$WasteRecordsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get materialType => $composableBuilder(
    column: $table.materialType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get wasteAmount => $composableBuilder(
    column: $table.wasteAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PurchasesTableTableOrderingComposer get purchaseId {
    final $$PurchasesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseId,
      referencedTable: $db.purchasesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchasesTableTableOrderingComposer(
            $db: $db,
            $table: $db.purchasesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WasteRecordsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WasteRecordsTableTable> {
  $$WasteRecordsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get materialType => $composableBuilder(
    column: $table.materialType,
    builder: (column) => column,
  );

  GeneratedColumn<double> get wasteAmount => $composableBuilder(
    column: $table.wasteAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  $$PurchasesTableTableAnnotationComposer get purchaseId {
    final $$PurchasesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseId,
      referencedTable: $db.purchasesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchasesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.purchasesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WasteRecordsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WasteRecordsTableTable,
          WasteRecordsTableData,
          $$WasteRecordsTableTableFilterComposer,
          $$WasteRecordsTableTableOrderingComposer,
          $$WasteRecordsTableTableAnnotationComposer,
          $$WasteRecordsTableTableCreateCompanionBuilder,
          $$WasteRecordsTableTableUpdateCompanionBuilder,
          (WasteRecordsTableData, $$WasteRecordsTableTableReferences),
          WasteRecordsTableData,
          PrefetchHooks Function({bool purchaseId})
        > {
  $$WasteRecordsTableTableTableManager(
    _$AppDatabase db,
    $WasteRecordsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WasteRecordsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WasteRecordsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WasteRecordsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> purchaseId = const Value.absent(),
                Value<String> materialType = const Value.absent(),
                Value<double> wasteAmount = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
              }) => WasteRecordsTableCompanion(
                id: id,
                purchaseId: purchaseId,
                materialType: materialType,
                wasteAmount: wasteAmount,
                unit: unit,
                reason: reason,
                notes: notes,
                recordedAt: recordedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> purchaseId = const Value.absent(),
                required String materialType,
                required double wasteAmount,
                Value<String> unit = const Value.absent(),
                required String reason,
                Value<String?> notes = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
              }) => WasteRecordsTableCompanion.insert(
                id: id,
                purchaseId: purchaseId,
                materialType: materialType,
                wasteAmount: wasteAmount,
                unit: unit,
                reason: reason,
                notes: notes,
                recordedAt: recordedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WasteRecordsTableTable, WasteRecordsTableData>(
                    table,
                  ),
                  $$WasteRecordsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({purchaseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (purchaseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.purchaseId,
                        referencedTable: $$WasteRecordsTableTableReferences
                            ._purchaseIdTable(db),
                        referencedColumn: $$WasteRecordsTableTableReferences
                            ._purchaseIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WasteRecordsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WasteRecordsTableTable,
      WasteRecordsTableData,
      $$WasteRecordsTableTableFilterComposer,
      $$WasteRecordsTableTableOrderingComposer,
      $$WasteRecordsTableTableAnnotationComposer,
      $$WasteRecordsTableTableCreateCompanionBuilder,
      $$WasteRecordsTableTableUpdateCompanionBuilder,
      (WasteRecordsTableData, $$WasteRecordsTableTableReferences),
      WasteRecordsTableData,
      PrefetchHooks Function({bool purchaseId})
    >;
typedef $$MaterialClassificationsTableCreateCompanionBuilder =
    MaterialClassificationsCompanion Function({
      required String id,
      required String name,
      Value<String?> description,
      Value<bool> isActive,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$MaterialClassificationsTableUpdateCompanionBuilder =
    MaterialClassificationsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> description,
      Value<bool> isActive,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

final class $$MaterialClassificationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MaterialClassificationsTable,
          MaterialClassification
        > {
  $$MaterialClassificationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$CatalogMaterialsTable, List<CatalogMaterial>>
  _catalogMaterialsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.catalogMaterials,
    aliasName: 'material_classifications__id__materials__classification_id',
  );

  $$CatalogMaterialsTableProcessedTableManager get catalogMaterialsRefs {
    final manager =
        $$CatalogMaterialsTableTableManager($_db, $_db.catalogMaterials).filter(
          (f) => f.classificationId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _catalogMaterialsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MaterialClassificationsTableFilterComposer
    extends Composer<_$AppDatabase, $MaterialClassificationsTable> {
  $$MaterialClassificationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> catalogMaterialsRefs(
    Expression<bool> Function($$CatalogMaterialsTableFilterComposer f) f,
  ) {
    final $$CatalogMaterialsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.catalogMaterials,
      getReferencedColumn: (t) => t.classificationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogMaterialsTableFilterComposer(
            $db: $db,
            $table: $db.catalogMaterials,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MaterialClassificationsTableOrderingComposer
    extends Composer<_$AppDatabase, $MaterialClassificationsTable> {
  $$MaterialClassificationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MaterialClassificationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MaterialClassificationsTable> {
  $$MaterialClassificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> catalogMaterialsRefs<T extends Object>(
    Expression<T> Function($$CatalogMaterialsTableAnnotationComposer a) f,
  ) {
    final $$CatalogMaterialsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.catalogMaterials,
      getReferencedColumn: (t) => t.classificationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogMaterialsTableAnnotationComposer(
            $db: $db,
            $table: $db.catalogMaterials,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MaterialClassificationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MaterialClassificationsTable,
          MaterialClassification,
          $$MaterialClassificationsTableFilterComposer,
          $$MaterialClassificationsTableOrderingComposer,
          $$MaterialClassificationsTableAnnotationComposer,
          $$MaterialClassificationsTableCreateCompanionBuilder,
          $$MaterialClassificationsTableUpdateCompanionBuilder,
          (MaterialClassification, $$MaterialClassificationsTableReferences),
          MaterialClassification,
          PrefetchHooks Function({bool catalogMaterialsRefs})
        > {
  $$MaterialClassificationsTableTableManager(
    _$AppDatabase db,
    $MaterialClassificationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaterialClassificationsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MaterialClassificationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MaterialClassificationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaterialClassificationsCompanion(
                id: id,
                name: name,
                description: description,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> description = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => MaterialClassificationsCompanion.insert(
                id: id,
                name: name,
                description: description,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $MaterialClassificationsTable,
                    MaterialClassification
                  >(table),
                  $$MaterialClassificationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({catalogMaterialsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (catalogMaterialsRefs) db.catalogMaterials,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (catalogMaterialsRefs)
                    await $_getPrefetchedDataByColumns<
                      MaterialClassification,
                      $MaterialClassificationsTable,
                      CatalogMaterial,
                      $CatalogMaterialsTable
                    >(
                      currentTable: table,
                      referencedTable: $$MaterialClassificationsTableReferences
                          ._catalogMaterialsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MaterialClassificationsTableReferences(
                            db,
                            table,
                            p0,
                          ).catalogMaterialsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'classification_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MaterialClassificationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MaterialClassificationsTable,
      MaterialClassification,
      $$MaterialClassificationsTableFilterComposer,
      $$MaterialClassificationsTableOrderingComposer,
      $$MaterialClassificationsTableAnnotationComposer,
      $$MaterialClassificationsTableCreateCompanionBuilder,
      $$MaterialClassificationsTableUpdateCompanionBuilder,
      (MaterialClassification, $$MaterialClassificationsTableReferences),
      MaterialClassification,
      PrefetchHooks Function({bool catalogMaterialsRefs})
    >;
typedef $$CatalogMaterialsTableCreateCompanionBuilder =
    CatalogMaterialsCompanion Function({
      required String id,
      required String classificationId,
      Value<String?> code,
      required String name,
      Value<String?> description,
      Value<String?> qualityLabel,
      Value<String?> iconName,
      Value<double> defaultShrinkagePct,
      Value<int> salePricePerKgCents,
      Value<bool> isActive,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$CatalogMaterialsTableUpdateCompanionBuilder =
    CatalogMaterialsCompanion Function({
      Value<String> id,
      Value<String> classificationId,
      Value<String?> code,
      Value<String> name,
      Value<String?> description,
      Value<String?> qualityLabel,
      Value<String?> iconName,
      Value<double> defaultShrinkagePct,
      Value<int> salePricePerKgCents,
      Value<bool> isActive,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

final class $$CatalogMaterialsTableReferences
    extends
        BaseReferences<_$AppDatabase, $CatalogMaterialsTable, CatalogMaterial> {
  $$CatalogMaterialsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MaterialClassificationsTable _classificationIdTable(
    _$AppDatabase db,
  ) => db.materialClassifications.createAlias(
    'materials__classification_id__material_classifications__id',
  );

  $$MaterialClassificationsTableProcessedTableManager get classificationId {
    final $_column = $_itemColumn<String>('classification_id')!;

    final manager = $$MaterialClassificationsTableTableManager(
      $_db,
      $_db.materialClassifications,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_classificationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PriceListItemsTable, List<PriceListItem>>
  _priceListItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.priceListItems,
    aliasName: 'materials__id__price_list_items__material_id',
  );

  $$PriceListItemsTableProcessedTableManager get priceListItemsRefs {
    final manager = $$PriceListItemsTableTableManager(
      $_db,
      $_db.priceListItems,
    ).filter((f) => f.materialId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_priceListItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PurchaseTicketItemsTable,
    List<PurchaseTicketItem>
  >
  _purchaseTicketItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.purchaseTicketItems,
        aliasName: 'materials__id__purchase_ticket_items__material_id',
      );

  $$PurchaseTicketItemsTableProcessedTableManager get purchaseTicketItemsRefs {
    final manager = $$PurchaseTicketItemsTableTableManager(
      $_db,
      $_db.purchaseTicketItems,
    ).filter((f) => f.materialId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _purchaseTicketItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InventoryMovementsTable, List<InventoryMovement>>
  _inventoryMovementsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.inventoryMovements,
        aliasName: 'materials__id__inventory_movements__material_id',
      );

  $$InventoryMovementsTableProcessedTableManager get inventoryMovementsRefs {
    final manager = $$InventoryMovementsTableTableManager(
      $_db,
      $_db.inventoryMovements,
    ).filter((f) => f.materialId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _inventoryMovementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DeliveryPackagesTable, List<DeliveryPackage>>
  _deliveryPackagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.deliveryPackages,
    aliasName: 'materials__id__delivery_packages__material_id',
  );

  $$DeliveryPackagesTableProcessedTableManager get deliveryPackagesRefs {
    final manager = $$DeliveryPackagesTableTableManager(
      $_db,
      $_db.deliveryPackages,
    ).filter((f) => f.materialId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _deliveryPackagesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CatalogMaterialsTableFilterComposer
    extends Composer<_$AppDatabase, $CatalogMaterialsTable> {
  $$CatalogMaterialsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get qualityLabel => $composableBuilder(
    column: $table.qualityLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconName => $composableBuilder(
    column: $table.iconName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get defaultShrinkagePct => $composableBuilder(
    column: $table.defaultShrinkagePct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get salePricePerKgCents => $composableBuilder(
    column: $table.salePricePerKgCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MaterialClassificationsTableFilterComposer get classificationId {
    final $$MaterialClassificationsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.classificationId,
          referencedTable: $db.materialClassifications,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MaterialClassificationsTableFilterComposer(
                $db: $db,
                $table: $db.materialClassifications,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<bool> priceListItemsRefs(
    Expression<bool> Function($$PriceListItemsTableFilterComposer f) f,
  ) {
    final $$PriceListItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceListItems,
      getReferencedColumn: (t) => t.materialId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceListItemsTableFilterComposer(
            $db: $db,
            $table: $db.priceListItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> purchaseTicketItemsRefs(
    Expression<bool> Function($$PurchaseTicketItemsTableFilterComposer f) f,
  ) {
    final $$PurchaseTicketItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchaseTicketItems,
      getReferencedColumn: (t) => t.materialId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseTicketItemsTableFilterComposer(
            $db: $db,
            $table: $db.purchaseTicketItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> inventoryMovementsRefs(
    Expression<bool> Function($$InventoryMovementsTableFilterComposer f) f,
  ) {
    final $$InventoryMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inventoryMovements,
      getReferencedColumn: (t) => t.materialId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryMovementsTableFilterComposer(
            $db: $db,
            $table: $db.inventoryMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> deliveryPackagesRefs(
    Expression<bool> Function($$DeliveryPackagesTableFilterComposer f) f,
  ) {
    final $$DeliveryPackagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deliveryPackages,
      getReferencedColumn: (t) => t.materialId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeliveryPackagesTableFilterComposer(
            $db: $db,
            $table: $db.deliveryPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CatalogMaterialsTableOrderingComposer
    extends Composer<_$AppDatabase, $CatalogMaterialsTable> {
  $$CatalogMaterialsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qualityLabel => $composableBuilder(
    column: $table.qualityLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconName => $composableBuilder(
    column: $table.iconName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get defaultShrinkagePct => $composableBuilder(
    column: $table.defaultShrinkagePct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get salePricePerKgCents => $composableBuilder(
    column: $table.salePricePerKgCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MaterialClassificationsTableOrderingComposer get classificationId {
    final $$MaterialClassificationsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.classificationId,
          referencedTable: $db.materialClassifications,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MaterialClassificationsTableOrderingComposer(
                $db: $db,
                $table: $db.materialClassifications,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$CatalogMaterialsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CatalogMaterialsTable> {
  $$CatalogMaterialsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get qualityLabel => $composableBuilder(
    column: $table.qualityLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconName =>
      $composableBuilder(column: $table.iconName, builder: (column) => column);

  GeneratedColumn<double> get defaultShrinkagePct => $composableBuilder(
    column: $table.defaultShrinkagePct,
    builder: (column) => column,
  );

  GeneratedColumn<int> get salePricePerKgCents => $composableBuilder(
    column: $table.salePricePerKgCents,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$MaterialClassificationsTableAnnotationComposer get classificationId {
    final $$MaterialClassificationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.classificationId,
          referencedTable: $db.materialClassifications,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MaterialClassificationsTableAnnotationComposer(
                $db: $db,
                $table: $db.materialClassifications,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> priceListItemsRefs<T extends Object>(
    Expression<T> Function($$PriceListItemsTableAnnotationComposer a) f,
  ) {
    final $$PriceListItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceListItems,
      getReferencedColumn: (t) => t.materialId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceListItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.priceListItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> purchaseTicketItemsRefs<T extends Object>(
    Expression<T> Function($$PurchaseTicketItemsTableAnnotationComposer a) f,
  ) {
    final $$PurchaseTicketItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.purchaseTicketItems,
          getReferencedColumn: (t) => t.materialId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PurchaseTicketItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.purchaseTicketItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> inventoryMovementsRefs<T extends Object>(
    Expression<T> Function($$InventoryMovementsTableAnnotationComposer a) f,
  ) {
    final $$InventoryMovementsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.inventoryMovements,
          getReferencedColumn: (t) => t.materialId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InventoryMovementsTableAnnotationComposer(
                $db: $db,
                $table: $db.inventoryMovements,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> deliveryPackagesRefs<T extends Object>(
    Expression<T> Function($$DeliveryPackagesTableAnnotationComposer a) f,
  ) {
    final $$DeliveryPackagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deliveryPackages,
      getReferencedColumn: (t) => t.materialId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeliveryPackagesTableAnnotationComposer(
            $db: $db,
            $table: $db.deliveryPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CatalogMaterialsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CatalogMaterialsTable,
          CatalogMaterial,
          $$CatalogMaterialsTableFilterComposer,
          $$CatalogMaterialsTableOrderingComposer,
          $$CatalogMaterialsTableAnnotationComposer,
          $$CatalogMaterialsTableCreateCompanionBuilder,
          $$CatalogMaterialsTableUpdateCompanionBuilder,
          (CatalogMaterial, $$CatalogMaterialsTableReferences),
          CatalogMaterial,
          PrefetchHooks Function({
            bool classificationId,
            bool priceListItemsRefs,
            bool purchaseTicketItemsRefs,
            bool inventoryMovementsRefs,
            bool deliveryPackagesRefs,
          })
        > {
  $$CatalogMaterialsTableTableManager(
    _$AppDatabase db,
    $CatalogMaterialsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CatalogMaterialsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CatalogMaterialsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CatalogMaterialsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> classificationId = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> qualityLabel = const Value.absent(),
                Value<String?> iconName = const Value.absent(),
                Value<double> defaultShrinkagePct = const Value.absent(),
                Value<int> salePricePerKgCents = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CatalogMaterialsCompanion(
                id: id,
                classificationId: classificationId,
                code: code,
                name: name,
                description: description,
                qualityLabel: qualityLabel,
                iconName: iconName,
                defaultShrinkagePct: defaultShrinkagePct,
                salePricePerKgCents: salePricePerKgCents,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String classificationId,
                Value<String?> code = const Value.absent(),
                required String name,
                Value<String?> description = const Value.absent(),
                Value<String?> qualityLabel = const Value.absent(),
                Value<String?> iconName = const Value.absent(),
                Value<double> defaultShrinkagePct = const Value.absent(),
                Value<int> salePricePerKgCents = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CatalogMaterialsCompanion.insert(
                id: id,
                classificationId: classificationId,
                code: code,
                name: name,
                description: description,
                qualityLabel: qualityLabel,
                iconName: iconName,
                defaultShrinkagePct: defaultShrinkagePct,
                salePricePerKgCents: salePricePerKgCents,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CatalogMaterialsTable, CatalogMaterial>(table),
                  $$CatalogMaterialsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                classificationId = false,
                priceListItemsRefs = false,
                purchaseTicketItemsRefs = false,
                inventoryMovementsRefs = false,
                deliveryPackagesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (priceListItemsRefs) db.priceListItems,
                    if (purchaseTicketItemsRefs) db.purchaseTicketItems,
                    if (inventoryMovementsRefs) db.inventoryMovements,
                    if (deliveryPackagesRefs) db.deliveryPackages,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (classificationId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.classificationId,
                            referencedTable: $$CatalogMaterialsTableReferences
                                ._classificationIdTable(db),
                            referencedColumn: $$CatalogMaterialsTableReferences
                                ._classificationIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (priceListItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogMaterial,
                          $CatalogMaterialsTable,
                          PriceListItem,
                          $PriceListItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CatalogMaterialsTableReferences
                              ._priceListItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CatalogMaterialsTableReferences(
                                db,
                                table,
                                p0,
                              ).priceListItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'material_id',
                          typedResults: items,
                        ),
                      if (purchaseTicketItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogMaterial,
                          $CatalogMaterialsTable,
                          PurchaseTicketItem,
                          $PurchaseTicketItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CatalogMaterialsTableReferences
                              ._purchaseTicketItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CatalogMaterialsTableReferences(
                                db,
                                table,
                                p0,
                              ).purchaseTicketItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'material_id',
                          typedResults: items,
                        ),
                      if (inventoryMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogMaterial,
                          $CatalogMaterialsTable,
                          InventoryMovement,
                          $InventoryMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CatalogMaterialsTableReferences
                              ._inventoryMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CatalogMaterialsTableReferences(
                                db,
                                table,
                                p0,
                              ).inventoryMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'material_id',
                          typedResults: items,
                        ),
                      if (deliveryPackagesRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogMaterial,
                          $CatalogMaterialsTable,
                          DeliveryPackage,
                          $DeliveryPackagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CatalogMaterialsTableReferences
                              ._deliveryPackagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CatalogMaterialsTableReferences(
                                db,
                                table,
                                p0,
                              ).deliveryPackagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'material_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CatalogMaterialsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CatalogMaterialsTable,
      CatalogMaterial,
      $$CatalogMaterialsTableFilterComposer,
      $$CatalogMaterialsTableOrderingComposer,
      $$CatalogMaterialsTableAnnotationComposer,
      $$CatalogMaterialsTableCreateCompanionBuilder,
      $$CatalogMaterialsTableUpdateCompanionBuilder,
      (CatalogMaterial, $$CatalogMaterialsTableReferences),
      CatalogMaterial,
      PrefetchHooks Function({
        bool classificationId,
        bool priceListItemsRefs,
        bool purchaseTicketItemsRefs,
        bool inventoryMovementsRefs,
        bool deliveryPackagesRefs,
      })
    >;
typedef $$SellersTableCreateCompanionBuilder = SellersCompanion Function({
  required String id,
  required String name,
  Value<String?> phone,
  Value<String?> notes,
  Value<bool> isActive,
  required String createdAt,
  required String updatedAt,
  Value<int> rowid,
});
typedef $$SellersTableUpdateCompanionBuilder = SellersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> phone,
  Value<String?> notes,
  Value<bool> isActive,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<int> rowid,
});

final class $$SellersTableReferences
    extends BaseReferences<_$AppDatabase, $SellersTable, Seller> {
  $$SellersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PurchaseTicketsTable, List<PurchaseTicket>>
  _purchaseTicketsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.purchaseTickets,
    aliasName: 'sellers__id__purchase_tickets__seller_id',
  );

  $$PurchaseTicketsTableProcessedTableManager get purchaseTicketsRefs {
    final manager = $$PurchaseTicketsTableTableManager(
      $_db,
      $_db.purchaseTickets,
    ).filter((f) => f.sellerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _purchaseTicketsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SellersTableFilterComposer
    extends Composer<_$AppDatabase, $SellersTable> {
  $$SellersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> purchaseTicketsRefs(
    Expression<bool> Function($$PurchaseTicketsTableFilterComposer f) f,
  ) {
    final $$PurchaseTicketsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchaseTickets,
      getReferencedColumn: (t) => t.sellerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseTicketsTableFilterComposer(
            $db: $db,
            $table: $db.purchaseTickets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SellersTableOrderingComposer
    extends Composer<_$AppDatabase, $SellersTable> {
  $$SellersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SellersTableAnnotationComposer
    extends Composer<_$AppDatabase, $SellersTable> {
  $$SellersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> purchaseTicketsRefs<T extends Object>(
    Expression<T> Function($$PurchaseTicketsTableAnnotationComposer a) f,
  ) {
    final $$PurchaseTicketsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchaseTickets,
      getReferencedColumn: (t) => t.sellerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseTicketsTableAnnotationComposer(
            $db: $db,
            $table: $db.purchaseTickets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SellersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SellersTable,
          Seller,
          $$SellersTableFilterComposer,
          $$SellersTableOrderingComposer,
          $$SellersTableAnnotationComposer,
          $$SellersTableCreateCompanionBuilder,
          $$SellersTableUpdateCompanionBuilder,
          (Seller, $$SellersTableReferences),
          Seller,
          PrefetchHooks Function({bool purchaseTicketsRefs})
        > {
  $$SellersTableTableManager(_$AppDatabase db, $SellersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SellersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SellersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SellersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SellersCompanion(
                id: id,
                name: name,
                phone: phone,
                notes: notes,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> phone = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SellersCompanion.insert(
                id: id,
                name: name,
                phone: phone,
                notes: notes,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SellersTable, Seller>(table),
                  $$SellersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({purchaseTicketsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (purchaseTicketsRefs) db.purchaseTickets,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (purchaseTicketsRefs)
                    await $_getPrefetchedDataByColumns<
                      Seller,
                      $SellersTable,
                      PurchaseTicket,
                      $PurchaseTicketsTable
                    >(
                      currentTable: table,
                      referencedTable: $$SellersTableReferences
                          ._purchaseTicketsRefsTable(db),
                      managerFromTypedResult: (p0) => $$SellersTableReferences(
                        db,
                        table,
                        p0,
                      ).purchaseTicketsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'seller_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SellersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SellersTable,
      Seller,
      $$SellersTableFilterComposer,
      $$SellersTableOrderingComposer,
      $$SellersTableAnnotationComposer,
      $$SellersTableCreateCompanionBuilder,
      $$SellersTableUpdateCompanionBuilder,
      (Seller, $$SellersTableReferences),
      Seller,
      PrefetchHooks Function({bool purchaseTicketsRefs})
    >;
typedef $$BuyersTableCreateCompanionBuilder = BuyersCompanion Function({
  required String id,
  required String name,
  Value<String?> phone,
  Value<String?> notes,
  Value<bool> isActive,
  required String createdAt,
  required String updatedAt,
  Value<int> rowid,
});
typedef $$BuyersTableUpdateCompanionBuilder = BuyersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> phone,
  Value<String?> notes,
  Value<bool> isActive,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<int> rowid,
});

final class $$BuyersTableReferences
    extends BaseReferences<_$AppDatabase, $BuyersTable, Buyer> {
  $$BuyersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DeliveryCutoffsTable, List<DeliveryCutoff>>
  _deliveryCutoffsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.deliveryCutoffs,
    aliasName: 'buyers__id__delivery_cutoffs__buyer_id',
  );

  $$DeliveryCutoffsTableProcessedTableManager get deliveryCutoffsRefs {
    final manager = $$DeliveryCutoffsTableTableManager(
      $_db,
      $_db.deliveryCutoffs,
    ).filter((f) => f.buyerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _deliveryCutoffsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BuyersTableFilterComposer
    extends Composer<_$AppDatabase, $BuyersTable> {
  $$BuyersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> deliveryCutoffsRefs(
    Expression<bool> Function($$DeliveryCutoffsTableFilterComposer f) f,
  ) {
    final $$DeliveryCutoffsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deliveryCutoffs,
      getReferencedColumn: (t) => t.buyerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeliveryCutoffsTableFilterComposer(
            $db: $db,
            $table: $db.deliveryCutoffs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BuyersTableOrderingComposer
    extends Composer<_$AppDatabase, $BuyersTable> {
  $$BuyersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BuyersTableAnnotationComposer
    extends Composer<_$AppDatabase, $BuyersTable> {
  $$BuyersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> deliveryCutoffsRefs<T extends Object>(
    Expression<T> Function($$DeliveryCutoffsTableAnnotationComposer a) f,
  ) {
    final $$DeliveryCutoffsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deliveryCutoffs,
      getReferencedColumn: (t) => t.buyerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeliveryCutoffsTableAnnotationComposer(
            $db: $db,
            $table: $db.deliveryCutoffs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BuyersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BuyersTable,
          Buyer,
          $$BuyersTableFilterComposer,
          $$BuyersTableOrderingComposer,
          $$BuyersTableAnnotationComposer,
          $$BuyersTableCreateCompanionBuilder,
          $$BuyersTableUpdateCompanionBuilder,
          (Buyer, $$BuyersTableReferences),
          Buyer,
          PrefetchHooks Function({bool deliveryCutoffsRefs})
        > {
  $$BuyersTableTableManager(_$AppDatabase db, $BuyersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BuyersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BuyersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BuyersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BuyersCompanion(
                id: id,
                name: name,
                phone: phone,
                notes: notes,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> phone = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => BuyersCompanion.insert(
                id: id,
                name: name,
                phone: phone,
                notes: notes,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BuyersTable, Buyer>(table),
                  $$BuyersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({deliveryCutoffsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (deliveryCutoffsRefs) db.deliveryCutoffs,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (deliveryCutoffsRefs)
                    await $_getPrefetchedDataByColumns<
                      Buyer,
                      $BuyersTable,
                      DeliveryCutoff,
                      $DeliveryCutoffsTable
                    >(
                      currentTable: table,
                      referencedTable: $$BuyersTableReferences
                          ._deliveryCutoffsRefsTable(db),
                      managerFromTypedResult: (p0) => $$BuyersTableReferences(
                        db,
                        table,
                        p0,
                      ).deliveryCutoffsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'buyer_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$BuyersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BuyersTable,
      Buyer,
      $$BuyersTableFilterComposer,
      $$BuyersTableOrderingComposer,
      $$BuyersTableAnnotationComposer,
      $$BuyersTableCreateCompanionBuilder,
      $$BuyersTableUpdateCompanionBuilder,
      (Buyer, $$BuyersTableReferences),
      Buyer,
      PrefetchHooks Function({bool deliveryCutoffsRefs})
    >;
typedef $$PriceListsTableCreateCompanionBuilder = PriceListsCompanion Function({
  required String id,
  required String folio,
  required String name,
  Value<String?> description,
  Value<String?> clonedFromId,
  Value<bool> isDefault,
  Value<bool> isActive,
  required String createdAt,
  required String updatedAt,
  Value<int> rowid,
});
typedef $$PriceListsTableUpdateCompanionBuilder = PriceListsCompanion Function({
  Value<String> id,
  Value<String> folio,
  Value<String> name,
  Value<String?> description,
  Value<String?> clonedFromId,
  Value<bool> isDefault,
  Value<bool> isActive,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<int> rowid,
});

final class $$PriceListsTableReferences
    extends BaseReferences<_$AppDatabase, $PriceListsTable, PriceList> {
  $$PriceListsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PriceListsTable _clonedFromIdTable(_$AppDatabase db) =>
      db.priceLists.createAlias('price_lists__cloned_from_id__price_lists__id');

  $$PriceListsTableProcessedTableManager? get clonedFromId {
    final $_column = $_itemColumn<String>('cloned_from_id');
    if ($_column == null) return null;
    final manager = $$PriceListsTableTableManager(
      $_db,
      $_db.priceLists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_clonedFromIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PriceListItemsTable, List<PriceListItem>>
  _priceListItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.priceListItems,
    aliasName: 'price_lists__id__price_list_items__price_list_id',
  );

  $$PriceListItemsTableProcessedTableManager get priceListItemsRefs {
    final manager = $$PriceListItemsTableTableManager(
      $_db,
      $_db.priceListItems,
    ).filter((f) => f.priceListId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_priceListItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PurchaseTicketsTable, List<PurchaseTicket>>
  _purchaseTicketsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.purchaseTickets,
    aliasName: 'price_lists__id__purchase_tickets__price_list_id',
  );

  $$PurchaseTicketsTableProcessedTableManager get purchaseTicketsRefs {
    final manager = $$PurchaseTicketsTableTableManager(
      $_db,
      $_db.purchaseTickets,
    ).filter((f) => f.priceListId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _purchaseTicketsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PriceListsTableFilterComposer
    extends Composer<_$AppDatabase, $PriceListsTable> {
  $$PriceListsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folio => $composableBuilder(
    column: $table.folio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PriceListsTableFilterComposer get clonedFromId {
    final $$PriceListsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clonedFromId,
      referencedTable: $db.priceLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceListsTableFilterComposer(
            $db: $db,
            $table: $db.priceLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> priceListItemsRefs(
    Expression<bool> Function($$PriceListItemsTableFilterComposer f) f,
  ) {
    final $$PriceListItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceListItems,
      getReferencedColumn: (t) => t.priceListId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceListItemsTableFilterComposer(
            $db: $db,
            $table: $db.priceListItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> purchaseTicketsRefs(
    Expression<bool> Function($$PurchaseTicketsTableFilterComposer f) f,
  ) {
    final $$PurchaseTicketsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchaseTickets,
      getReferencedColumn: (t) => t.priceListId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseTicketsTableFilterComposer(
            $db: $db,
            $table: $db.purchaseTickets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PriceListsTableOrderingComposer
    extends Composer<_$AppDatabase, $PriceListsTable> {
  $$PriceListsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folio => $composableBuilder(
    column: $table.folio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PriceListsTableOrderingComposer get clonedFromId {
    final $$PriceListsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clonedFromId,
      referencedTable: $db.priceLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceListsTableOrderingComposer(
            $db: $db,
            $table: $db.priceLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceListsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PriceListsTable> {
  $$PriceListsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get folio =>
      $composableBuilder(column: $table.folio, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PriceListsTableAnnotationComposer get clonedFromId {
    final $$PriceListsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clonedFromId,
      referencedTable: $db.priceLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceListsTableAnnotationComposer(
            $db: $db,
            $table: $db.priceLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> priceListItemsRefs<T extends Object>(
    Expression<T> Function($$PriceListItemsTableAnnotationComposer a) f,
  ) {
    final $$PriceListItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceListItems,
      getReferencedColumn: (t) => t.priceListId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceListItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.priceListItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> purchaseTicketsRefs<T extends Object>(
    Expression<T> Function($$PurchaseTicketsTableAnnotationComposer a) f,
  ) {
    final $$PurchaseTicketsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchaseTickets,
      getReferencedColumn: (t) => t.priceListId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseTicketsTableAnnotationComposer(
            $db: $db,
            $table: $db.purchaseTickets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PriceListsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PriceListsTable,
          PriceList,
          $$PriceListsTableFilterComposer,
          $$PriceListsTableOrderingComposer,
          $$PriceListsTableAnnotationComposer,
          $$PriceListsTableCreateCompanionBuilder,
          $$PriceListsTableUpdateCompanionBuilder,
          (PriceList, $$PriceListsTableReferences),
          PriceList,
          PrefetchHooks Function({
            bool clonedFromId,
            bool priceListItemsRefs,
            bool purchaseTicketsRefs,
          })
        > {
  $$PriceListsTableTableManager(_$AppDatabase db, $PriceListsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PriceListsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PriceListsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PriceListsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> folio = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> clonedFromId = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PriceListsCompanion(
                id: id,
                folio: folio,
                name: name,
                description: description,
                clonedFromId: clonedFromId,
                isDefault: isDefault,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String folio,
                required String name,
                Value<String?> description = const Value.absent(),
                Value<String?> clonedFromId = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PriceListsCompanion.insert(
                id: id,
                folio: folio,
                name: name,
                description: description,
                clonedFromId: clonedFromId,
                isDefault: isDefault,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PriceListsTable, PriceList>(table),
                  $$PriceListsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                clonedFromId = false,
                priceListItemsRefs = false,
                purchaseTicketsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (priceListItemsRefs) db.priceListItems,
                    if (purchaseTicketsRefs) db.purchaseTickets,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (clonedFromId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.clonedFromId,
                            referencedTable: $$PriceListsTableReferences
                                ._clonedFromIdTable(db),
                            referencedColumn: $$PriceListsTableReferences
                                ._clonedFromIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (priceListItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          PriceList,
                          $PriceListsTable,
                          PriceListItem,
                          $PriceListItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PriceListsTableReferences
                              ._priceListItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PriceListsTableReferences(
                                db,
                                table,
                                p0,
                              ).priceListItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'price_list_id',
                          typedResults: items,
                        ),
                      if (purchaseTicketsRefs)
                        await $_getPrefetchedDataByColumns<
                          PriceList,
                          $PriceListsTable,
                          PurchaseTicket,
                          $PurchaseTicketsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PriceListsTableReferences
                              ._purchaseTicketsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PriceListsTableReferences(
                                db,
                                table,
                                p0,
                              ).purchaseTicketsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'price_list_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PriceListsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PriceListsTable,
      PriceList,
      $$PriceListsTableFilterComposer,
      $$PriceListsTableOrderingComposer,
      $$PriceListsTableAnnotationComposer,
      $$PriceListsTableCreateCompanionBuilder,
      $$PriceListsTableUpdateCompanionBuilder,
      (PriceList, $$PriceListsTableReferences),
      PriceList,
      PrefetchHooks Function({
        bool clonedFromId,
        bool priceListItemsRefs,
        bool purchaseTicketsRefs,
      })
    >;
typedef $$PriceListItemsTableCreateCompanionBuilder =
    PriceListItemsCompanion Function({
      required String id,
      required String priceListId,
      required String materialId,
      required int pricePerKgCents,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$PriceListItemsTableUpdateCompanionBuilder =
    PriceListItemsCompanion Function({
      Value<String> id,
      Value<String> priceListId,
      Value<String> materialId,
      Value<int> pricePerKgCents,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

final class $$PriceListItemsTableReferences
    extends BaseReferences<_$AppDatabase, $PriceListItemsTable, PriceListItem> {
  $$PriceListItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PriceListsTable _priceListIdTable(_$AppDatabase db) => db.priceLists
      .createAlias('price_list_items__price_list_id__price_lists__id');

  $$PriceListsTableProcessedTableManager get priceListId {
    final $_column = $_itemColumn<String>('price_list_id')!;

    final manager = $$PriceListsTableTableManager(
      $_db,
      $_db.priceLists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_priceListIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CatalogMaterialsTable _materialIdTable(_$AppDatabase db) => db
      .catalogMaterials
      .createAlias('price_list_items__material_id__materials__id');

  $$CatalogMaterialsTableProcessedTableManager get materialId {
    final $_column = $_itemColumn<String>('material_id')!;

    final manager = $$CatalogMaterialsTableTableManager(
      $_db,
      $_db.catalogMaterials,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_materialIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PriceListItemsTableFilterComposer
    extends Composer<_$AppDatabase, $PriceListItemsTable> {
  $$PriceListItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pricePerKgCents => $composableBuilder(
    column: $table.pricePerKgCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PriceListsTableFilterComposer get priceListId {
    final $$PriceListsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.priceListId,
      referencedTable: $db.priceLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceListsTableFilterComposer(
            $db: $db,
            $table: $db.priceLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CatalogMaterialsTableFilterComposer get materialId {
    final $$CatalogMaterialsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.materialId,
      referencedTable: $db.catalogMaterials,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogMaterialsTableFilterComposer(
            $db: $db,
            $table: $db.catalogMaterials,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceListItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $PriceListItemsTable> {
  $$PriceListItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pricePerKgCents => $composableBuilder(
    column: $table.pricePerKgCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PriceListsTableOrderingComposer get priceListId {
    final $$PriceListsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.priceListId,
      referencedTable: $db.priceLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceListsTableOrderingComposer(
            $db: $db,
            $table: $db.priceLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CatalogMaterialsTableOrderingComposer get materialId {
    final $$CatalogMaterialsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.materialId,
      referencedTable: $db.catalogMaterials,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogMaterialsTableOrderingComposer(
            $db: $db,
            $table: $db.catalogMaterials,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceListItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PriceListItemsTable> {
  $$PriceListItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get pricePerKgCents => $composableBuilder(
    column: $table.pricePerKgCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PriceListsTableAnnotationComposer get priceListId {
    final $$PriceListsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.priceListId,
      referencedTable: $db.priceLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceListsTableAnnotationComposer(
            $db: $db,
            $table: $db.priceLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CatalogMaterialsTableAnnotationComposer get materialId {
    final $$CatalogMaterialsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.materialId,
      referencedTable: $db.catalogMaterials,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogMaterialsTableAnnotationComposer(
            $db: $db,
            $table: $db.catalogMaterials,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceListItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PriceListItemsTable,
          PriceListItem,
          $$PriceListItemsTableFilterComposer,
          $$PriceListItemsTableOrderingComposer,
          $$PriceListItemsTableAnnotationComposer,
          $$PriceListItemsTableCreateCompanionBuilder,
          $$PriceListItemsTableUpdateCompanionBuilder,
          (PriceListItem, $$PriceListItemsTableReferences),
          PriceListItem,
          PrefetchHooks Function({bool priceListId, bool materialId})
        > {
  $$PriceListItemsTableTableManager(
    _$AppDatabase db,
    $PriceListItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PriceListItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PriceListItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PriceListItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> priceListId = const Value.absent(),
                Value<String> materialId = const Value.absent(),
                Value<int> pricePerKgCents = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PriceListItemsCompanion(
                id: id,
                priceListId: priceListId,
                materialId: materialId,
                pricePerKgCents: pricePerKgCents,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String priceListId,
                required String materialId,
                required int pricePerKgCents,
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PriceListItemsCompanion.insert(
                id: id,
                priceListId: priceListId,
                materialId: materialId,
                pricePerKgCents: pricePerKgCents,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PriceListItemsTable, PriceListItem>(table),
                  $$PriceListItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({priceListId = false, materialId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (priceListId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.priceListId,
                        referencedTable: $$PriceListItemsTableReferences
                            ._priceListIdTable(db),
                        referencedColumn: $$PriceListItemsTableReferences
                            ._priceListIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (materialId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.materialId,
                        referencedTable: $$PriceListItemsTableReferences
                            ._materialIdTable(db),
                        referencedColumn: $$PriceListItemsTableReferences
                            ._materialIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PriceListItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PriceListItemsTable,
      PriceListItem,
      $$PriceListItemsTableFilterComposer,
      $$PriceListItemsTableOrderingComposer,
      $$PriceListItemsTableAnnotationComposer,
      $$PriceListItemsTableCreateCompanionBuilder,
      $$PriceListItemsTableUpdateCompanionBuilder,
      (PriceListItem, $$PriceListItemsTableReferences),
      PriceListItem,
      PrefetchHooks Function({bool priceListId, bool materialId})
    >;
typedef $$PurchaseTicketsTableCreateCompanionBuilder =
    PurchaseTicketsCompanion Function({
      required String id,
      required String folio,
      Value<String?> sellerId,
      Value<String?> sellerName,
      Value<String?> priceListId,
      required String purchaseDate,
      required int subtotalCents,
      required int totalPayableCents,
      Value<int> totalPaidCents,
      Value<int> totalGrossWeightGrams,
      Value<int> totalShrinkageWeightGrams,
      Value<int> totalNetWeightGrams,
      required String paymentMethod,
      Value<String?> paymentReference,
      required String status,
      Value<String?> notes,
      required String createdAt,
      Value<String?> paidAt,
      Value<String?> cancelledAt,
      Value<int> rowid,
    });
typedef $$PurchaseTicketsTableUpdateCompanionBuilder =
    PurchaseTicketsCompanion Function({
      Value<String> id,
      Value<String> folio,
      Value<String?> sellerId,
      Value<String?> sellerName,
      Value<String?> priceListId,
      Value<String> purchaseDate,
      Value<int> subtotalCents,
      Value<int> totalPayableCents,
      Value<int> totalPaidCents,
      Value<int> totalGrossWeightGrams,
      Value<int> totalShrinkageWeightGrams,
      Value<int> totalNetWeightGrams,
      Value<String> paymentMethod,
      Value<String?> paymentReference,
      Value<String> status,
      Value<String?> notes,
      Value<String> createdAt,
      Value<String?> paidAt,
      Value<String?> cancelledAt,
      Value<int> rowid,
    });

final class $$PurchaseTicketsTableReferences
    extends
        BaseReferences<_$AppDatabase, $PurchaseTicketsTable, PurchaseTicket> {
  $$PurchaseTicketsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SellersTable _sellerIdTable(_$AppDatabase db) =>
      db.sellers.createAlias('purchase_tickets__seller_id__sellers__id');

  $$SellersTableProcessedTableManager? get sellerId {
    final $_column = $_itemColumn<String>('seller_id');
    if ($_column == null) return null;
    final manager = $$SellersTableTableManager(
      $_db,
      $_db.sellers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sellerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PriceListsTable _priceListIdTable(_$AppDatabase db) => db.priceLists
      .createAlias('purchase_tickets__price_list_id__price_lists__id');

  $$PriceListsTableProcessedTableManager? get priceListId {
    final $_column = $_itemColumn<String>('price_list_id');
    if ($_column == null) return null;
    final manager = $$PriceListsTableTableManager(
      $_db,
      $_db.priceLists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_priceListIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $PurchaseTicketItemsTable,
    List<PurchaseTicketItem>
  >
  _purchaseTicketItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.purchaseTicketItems,
        aliasName:
            'purchase_tickets__id__purchase_ticket_items__purchase_ticket_id',
      );

  $$PurchaseTicketItemsTableProcessedTableManager get purchaseTicketItemsRefs {
    final manager =
        $$PurchaseTicketItemsTableTableManager(
          $_db,
          $_db.purchaseTicketItems,
        ).filter(
          (f) => f.purchaseTicketId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _purchaseTicketItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PurchaseTicketsTableFilterComposer
    extends Composer<_$AppDatabase, $PurchaseTicketsTable> {
  $$PurchaseTicketsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folio => $composableBuilder(
    column: $table.folio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sellerName => $composableBuilder(
    column: $table.sellerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get subtotalCents => $composableBuilder(
    column: $table.subtotalCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPayableCents => $composableBuilder(
    column: $table.totalPayableCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPaidCents => $composableBuilder(
    column: $table.totalPaidCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalGrossWeightGrams => $composableBuilder(
    column: $table.totalGrossWeightGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalShrinkageWeightGrams => $composableBuilder(
    column: $table.totalShrinkageWeightGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalNetWeightGrams => $composableBuilder(
    column: $table.totalNetWeightGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentReference => $composableBuilder(
    column: $table.paymentReference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SellersTableFilterComposer get sellerId {
    final $$SellersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sellerId,
      referencedTable: $db.sellers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SellersTableFilterComposer(
            $db: $db,
            $table: $db.sellers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PriceListsTableFilterComposer get priceListId {
    final $$PriceListsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.priceListId,
      referencedTable: $db.priceLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceListsTableFilterComposer(
            $db: $db,
            $table: $db.priceLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> purchaseTicketItemsRefs(
    Expression<bool> Function($$PurchaseTicketItemsTableFilterComposer f) f,
  ) {
    final $$PurchaseTicketItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchaseTicketItems,
      getReferencedColumn: (t) => t.purchaseTicketId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseTicketItemsTableFilterComposer(
            $db: $db,
            $table: $db.purchaseTicketItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PurchaseTicketsTableOrderingComposer
    extends Composer<_$AppDatabase, $PurchaseTicketsTable> {
  $$PurchaseTicketsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folio => $composableBuilder(
    column: $table.folio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sellerName => $composableBuilder(
    column: $table.sellerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get subtotalCents => $composableBuilder(
    column: $table.subtotalCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPayableCents => $composableBuilder(
    column: $table.totalPayableCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPaidCents => $composableBuilder(
    column: $table.totalPaidCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalGrossWeightGrams => $composableBuilder(
    column: $table.totalGrossWeightGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalShrinkageWeightGrams => $composableBuilder(
    column: $table.totalShrinkageWeightGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalNetWeightGrams => $composableBuilder(
    column: $table.totalNetWeightGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentReference => $composableBuilder(
    column: $table.paymentReference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SellersTableOrderingComposer get sellerId {
    final $$SellersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sellerId,
      referencedTable: $db.sellers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SellersTableOrderingComposer(
            $db: $db,
            $table: $db.sellers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PriceListsTableOrderingComposer get priceListId {
    final $$PriceListsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.priceListId,
      referencedTable: $db.priceLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceListsTableOrderingComposer(
            $db: $db,
            $table: $db.priceLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PurchaseTicketsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PurchaseTicketsTable> {
  $$PurchaseTicketsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get folio =>
      $composableBuilder(column: $table.folio, builder: (column) => column);

  GeneratedColumn<String> get sellerName => $composableBuilder(
    column: $table.sellerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get subtotalCents => $composableBuilder(
    column: $table.subtotalCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalPayableCents => $composableBuilder(
    column: $table.totalPayableCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalPaidCents => $composableBuilder(
    column: $table.totalPaidCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalGrossWeightGrams => $composableBuilder(
    column: $table.totalGrossWeightGrams,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalShrinkageWeightGrams => $composableBuilder(
    column: $table.totalShrinkageWeightGrams,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalNetWeightGrams => $composableBuilder(
    column: $table.totalNetWeightGrams,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentReference => $composableBuilder(
    column: $table.paymentReference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);

  GeneratedColumn<String> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => column,
  );

  $$SellersTableAnnotationComposer get sellerId {
    final $$SellersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sellerId,
      referencedTable: $db.sellers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SellersTableAnnotationComposer(
            $db: $db,
            $table: $db.sellers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PriceListsTableAnnotationComposer get priceListId {
    final $$PriceListsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.priceListId,
      referencedTable: $db.priceLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceListsTableAnnotationComposer(
            $db: $db,
            $table: $db.priceLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> purchaseTicketItemsRefs<T extends Object>(
    Expression<T> Function($$PurchaseTicketItemsTableAnnotationComposer a) f,
  ) {
    final $$PurchaseTicketItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.purchaseTicketItems,
          getReferencedColumn: (t) => t.purchaseTicketId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PurchaseTicketItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.purchaseTicketItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PurchaseTicketsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PurchaseTicketsTable,
          PurchaseTicket,
          $$PurchaseTicketsTableFilterComposer,
          $$PurchaseTicketsTableOrderingComposer,
          $$PurchaseTicketsTableAnnotationComposer,
          $$PurchaseTicketsTableCreateCompanionBuilder,
          $$PurchaseTicketsTableUpdateCompanionBuilder,
          (PurchaseTicket, $$PurchaseTicketsTableReferences),
          PurchaseTicket,
          PrefetchHooks Function({
            bool sellerId,
            bool priceListId,
            bool purchaseTicketItemsRefs,
          })
        > {
  $$PurchaseTicketsTableTableManager(
    _$AppDatabase db,
    $PurchaseTicketsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchaseTicketsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchaseTicketsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PurchaseTicketsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> folio = const Value.absent(),
                Value<String?> sellerId = const Value.absent(),
                Value<String?> sellerName = const Value.absent(),
                Value<String?> priceListId = const Value.absent(),
                Value<String> purchaseDate = const Value.absent(),
                Value<int> subtotalCents = const Value.absent(),
                Value<int> totalPayableCents = const Value.absent(),
                Value<int> totalPaidCents = const Value.absent(),
                Value<int> totalGrossWeightGrams = const Value.absent(),
                Value<int> totalShrinkageWeightGrams = const Value.absent(),
                Value<int> totalNetWeightGrams = const Value.absent(),
                Value<String> paymentMethod = const Value.absent(),
                Value<String?> paymentReference = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String?> paidAt = const Value.absent(),
                Value<String?> cancelledAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PurchaseTicketsCompanion(
                id: id,
                folio: folio,
                sellerId: sellerId,
                sellerName: sellerName,
                priceListId: priceListId,
                purchaseDate: purchaseDate,
                subtotalCents: subtotalCents,
                totalPayableCents: totalPayableCents,
                totalPaidCents: totalPaidCents,
                totalGrossWeightGrams: totalGrossWeightGrams,
                totalShrinkageWeightGrams: totalShrinkageWeightGrams,
                totalNetWeightGrams: totalNetWeightGrams,
                paymentMethod: paymentMethod,
                paymentReference: paymentReference,
                status: status,
                notes: notes,
                createdAt: createdAt,
                paidAt: paidAt,
                cancelledAt: cancelledAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String folio,
                Value<String?> sellerId = const Value.absent(),
                Value<String?> sellerName = const Value.absent(),
                Value<String?> priceListId = const Value.absent(),
                required String purchaseDate,
                required int subtotalCents,
                required int totalPayableCents,
                Value<int> totalPaidCents = const Value.absent(),
                Value<int> totalGrossWeightGrams = const Value.absent(),
                Value<int> totalShrinkageWeightGrams = const Value.absent(),
                Value<int> totalNetWeightGrams = const Value.absent(),
                required String paymentMethod,
                Value<String?> paymentReference = const Value.absent(),
                required String status,
                Value<String?> notes = const Value.absent(),
                required String createdAt,
                Value<String?> paidAt = const Value.absent(),
                Value<String?> cancelledAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PurchaseTicketsCompanion.insert(
                id: id,
                folio: folio,
                sellerId: sellerId,
                sellerName: sellerName,
                priceListId: priceListId,
                purchaseDate: purchaseDate,
                subtotalCents: subtotalCents,
                totalPayableCents: totalPayableCents,
                totalPaidCents: totalPaidCents,
                totalGrossWeightGrams: totalGrossWeightGrams,
                totalShrinkageWeightGrams: totalShrinkageWeightGrams,
                totalNetWeightGrams: totalNetWeightGrams,
                paymentMethod: paymentMethod,
                paymentReference: paymentReference,
                status: status,
                notes: notes,
                createdAt: createdAt,
                paidAt: paidAt,
                cancelledAt: cancelledAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PurchaseTicketsTable, PurchaseTicket>(table),
                  $$PurchaseTicketsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sellerId = false,
                priceListId = false,
                purchaseTicketItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (purchaseTicketItemsRefs) db.purchaseTicketItems,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (sellerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sellerId,
                            referencedTable: $$PurchaseTicketsTableReferences
                                ._sellerIdTable(db),
                            referencedColumn: $$PurchaseTicketsTableReferences
                                ._sellerIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (priceListId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.priceListId,
                            referencedTable: $$PurchaseTicketsTableReferences
                                ._priceListIdTable(db),
                            referencedColumn: $$PurchaseTicketsTableReferences
                                ._priceListIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (purchaseTicketItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          PurchaseTicket,
                          $PurchaseTicketsTable,
                          PurchaseTicketItem,
                          $PurchaseTicketItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PurchaseTicketsTableReferences
                              ._purchaseTicketItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PurchaseTicketsTableReferences(
                                db,
                                table,
                                p0,
                              ).purchaseTicketItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'purchase_ticket_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PurchaseTicketsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PurchaseTicketsTable,
      PurchaseTicket,
      $$PurchaseTicketsTableFilterComposer,
      $$PurchaseTicketsTableOrderingComposer,
      $$PurchaseTicketsTableAnnotationComposer,
      $$PurchaseTicketsTableCreateCompanionBuilder,
      $$PurchaseTicketsTableUpdateCompanionBuilder,
      (PurchaseTicket, $$PurchaseTicketsTableReferences),
      PurchaseTicket,
      PrefetchHooks Function({
        bool sellerId,
        bool priceListId,
        bool purchaseTicketItemsRefs,
      })
    >;
typedef $$PurchaseTicketItemsTableCreateCompanionBuilder =
    PurchaseTicketItemsCompanion Function({
      required String id,
      required String purchaseTicketId,
      required String materialId,
      Value<String?> materialCode,
      Value<String> materialName,
      Value<String?> classificationId,
      Value<String?> classificationName,
      Value<String?> qualityLabel,
      required int grossWeightGrams,
      Value<int> tareWeightGrams,
      required String shrinkageType,
      Value<int?> shrinkagePctBasisPoints,
      Value<int> shrinkageWeightGrams,
      required int netWeightGrams,
      required int pricePerKgCents,
      required int lineTotalCents,
      Value<String?> qualityNotes,
      required String createdAt,
      Value<int> rowid,
    });
typedef $$PurchaseTicketItemsTableUpdateCompanionBuilder =
    PurchaseTicketItemsCompanion Function({
      Value<String> id,
      Value<String> purchaseTicketId,
      Value<String> materialId,
      Value<String?> materialCode,
      Value<String> materialName,
      Value<String?> classificationId,
      Value<String?> classificationName,
      Value<String?> qualityLabel,
      Value<int> grossWeightGrams,
      Value<int> tareWeightGrams,
      Value<String> shrinkageType,
      Value<int?> shrinkagePctBasisPoints,
      Value<int> shrinkageWeightGrams,
      Value<int> netWeightGrams,
      Value<int> pricePerKgCents,
      Value<int> lineTotalCents,
      Value<String?> qualityNotes,
      Value<String> createdAt,
      Value<int> rowid,
    });

final class $$PurchaseTicketItemsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PurchaseTicketItemsTable,
          PurchaseTicketItem
        > {
  $$PurchaseTicketItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PurchaseTicketsTable _purchaseTicketIdTable(_$AppDatabase db) =>
      db.purchaseTickets.createAlias(
        'purchase_ticket_items__purchase_ticket_id__purchase_tickets__id',
      );

  $$PurchaseTicketsTableProcessedTableManager get purchaseTicketId {
    final $_column = $_itemColumn<String>('purchase_ticket_id')!;

    final manager = $$PurchaseTicketsTableTableManager(
      $_db,
      $_db.purchaseTickets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_purchaseTicketIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CatalogMaterialsTable _materialIdTable(_$AppDatabase db) => db
      .catalogMaterials
      .createAlias('purchase_ticket_items__material_id__materials__id');

  $$CatalogMaterialsTableProcessedTableManager get materialId {
    final $_column = $_itemColumn<String>('material_id')!;

    final manager = $$CatalogMaterialsTableTableManager(
      $_db,
      $_db.catalogMaterials,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_materialIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PurchaseTicketItemsTableFilterComposer
    extends Composer<_$AppDatabase, $PurchaseTicketItemsTable> {
  $$PurchaseTicketItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get materialCode => $composableBuilder(
    column: $table.materialCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get materialName => $composableBuilder(
    column: $table.materialName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get classificationId => $composableBuilder(
    column: $table.classificationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get classificationName => $composableBuilder(
    column: $table.classificationName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get qualityLabel => $composableBuilder(
    column: $table.qualityLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get grossWeightGrams => $composableBuilder(
    column: $table.grossWeightGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tareWeightGrams => $composableBuilder(
    column: $table.tareWeightGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shrinkageType => $composableBuilder(
    column: $table.shrinkageType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shrinkagePctBasisPoints => $composableBuilder(
    column: $table.shrinkagePctBasisPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shrinkageWeightGrams => $composableBuilder(
    column: $table.shrinkageWeightGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get netWeightGrams => $composableBuilder(
    column: $table.netWeightGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pricePerKgCents => $composableBuilder(
    column: $table.pricePerKgCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lineTotalCents => $composableBuilder(
    column: $table.lineTotalCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get qualityNotes => $composableBuilder(
    column: $table.qualityNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PurchaseTicketsTableFilterComposer get purchaseTicketId {
    final $$PurchaseTicketsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseTicketId,
      referencedTable: $db.purchaseTickets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseTicketsTableFilterComposer(
            $db: $db,
            $table: $db.purchaseTickets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CatalogMaterialsTableFilterComposer get materialId {
    final $$CatalogMaterialsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.materialId,
      referencedTable: $db.catalogMaterials,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogMaterialsTableFilterComposer(
            $db: $db,
            $table: $db.catalogMaterials,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PurchaseTicketItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $PurchaseTicketItemsTable> {
  $$PurchaseTicketItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get materialCode => $composableBuilder(
    column: $table.materialCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get materialName => $composableBuilder(
    column: $table.materialName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get classificationId => $composableBuilder(
    column: $table.classificationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get classificationName => $composableBuilder(
    column: $table.classificationName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qualityLabel => $composableBuilder(
    column: $table.qualityLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get grossWeightGrams => $composableBuilder(
    column: $table.grossWeightGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tareWeightGrams => $composableBuilder(
    column: $table.tareWeightGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shrinkageType => $composableBuilder(
    column: $table.shrinkageType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shrinkagePctBasisPoints => $composableBuilder(
    column: $table.shrinkagePctBasisPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shrinkageWeightGrams => $composableBuilder(
    column: $table.shrinkageWeightGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get netWeightGrams => $composableBuilder(
    column: $table.netWeightGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pricePerKgCents => $composableBuilder(
    column: $table.pricePerKgCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lineTotalCents => $composableBuilder(
    column: $table.lineTotalCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qualityNotes => $composableBuilder(
    column: $table.qualityNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PurchaseTicketsTableOrderingComposer get purchaseTicketId {
    final $$PurchaseTicketsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseTicketId,
      referencedTable: $db.purchaseTickets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseTicketsTableOrderingComposer(
            $db: $db,
            $table: $db.purchaseTickets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CatalogMaterialsTableOrderingComposer get materialId {
    final $$CatalogMaterialsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.materialId,
      referencedTable: $db.catalogMaterials,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogMaterialsTableOrderingComposer(
            $db: $db,
            $table: $db.catalogMaterials,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PurchaseTicketItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PurchaseTicketItemsTable> {
  $$PurchaseTicketItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get materialCode => $composableBuilder(
    column: $table.materialCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get materialName => $composableBuilder(
    column: $table.materialName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get classificationId => $composableBuilder(
    column: $table.classificationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get classificationName => $composableBuilder(
    column: $table.classificationName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get qualityLabel => $composableBuilder(
    column: $table.qualityLabel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get grossWeightGrams => $composableBuilder(
    column: $table.grossWeightGrams,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tareWeightGrams => $composableBuilder(
    column: $table.tareWeightGrams,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shrinkageType => $composableBuilder(
    column: $table.shrinkageType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get shrinkagePctBasisPoints => $composableBuilder(
    column: $table.shrinkagePctBasisPoints,
    builder: (column) => column,
  );

  GeneratedColumn<int> get shrinkageWeightGrams => $composableBuilder(
    column: $table.shrinkageWeightGrams,
    builder: (column) => column,
  );

  GeneratedColumn<int> get netWeightGrams => $composableBuilder(
    column: $table.netWeightGrams,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pricePerKgCents => $composableBuilder(
    column: $table.pricePerKgCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lineTotalCents => $composableBuilder(
    column: $table.lineTotalCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get qualityNotes => $composableBuilder(
    column: $table.qualityNotes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PurchaseTicketsTableAnnotationComposer get purchaseTicketId {
    final $$PurchaseTicketsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseTicketId,
      referencedTable: $db.purchaseTickets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseTicketsTableAnnotationComposer(
            $db: $db,
            $table: $db.purchaseTickets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CatalogMaterialsTableAnnotationComposer get materialId {
    final $$CatalogMaterialsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.materialId,
      referencedTable: $db.catalogMaterials,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogMaterialsTableAnnotationComposer(
            $db: $db,
            $table: $db.catalogMaterials,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PurchaseTicketItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PurchaseTicketItemsTable,
          PurchaseTicketItem,
          $$PurchaseTicketItemsTableFilterComposer,
          $$PurchaseTicketItemsTableOrderingComposer,
          $$PurchaseTicketItemsTableAnnotationComposer,
          $$PurchaseTicketItemsTableCreateCompanionBuilder,
          $$PurchaseTicketItemsTableUpdateCompanionBuilder,
          (PurchaseTicketItem, $$PurchaseTicketItemsTableReferences),
          PurchaseTicketItem,
          PrefetchHooks Function({bool purchaseTicketId, bool materialId})
        > {
  $$PurchaseTicketItemsTableTableManager(
    _$AppDatabase db,
    $PurchaseTicketItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchaseTicketItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchaseTicketItemsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PurchaseTicketItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> purchaseTicketId = const Value.absent(),
                Value<String> materialId = const Value.absent(),
                Value<String?> materialCode = const Value.absent(),
                Value<String> materialName = const Value.absent(),
                Value<String?> classificationId = const Value.absent(),
                Value<String?> classificationName = const Value.absent(),
                Value<String?> qualityLabel = const Value.absent(),
                Value<int> grossWeightGrams = const Value.absent(),
                Value<int> tareWeightGrams = const Value.absent(),
                Value<String> shrinkageType = const Value.absent(),
                Value<int?> shrinkagePctBasisPoints = const Value.absent(),
                Value<int> shrinkageWeightGrams = const Value.absent(),
                Value<int> netWeightGrams = const Value.absent(),
                Value<int> pricePerKgCents = const Value.absent(),
                Value<int> lineTotalCents = const Value.absent(),
                Value<String?> qualityNotes = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PurchaseTicketItemsCompanion(
                id: id,
                purchaseTicketId: purchaseTicketId,
                materialId: materialId,
                materialCode: materialCode,
                materialName: materialName,
                classificationId: classificationId,
                classificationName: classificationName,
                qualityLabel: qualityLabel,
                grossWeightGrams: grossWeightGrams,
                tareWeightGrams: tareWeightGrams,
                shrinkageType: shrinkageType,
                shrinkagePctBasisPoints: shrinkagePctBasisPoints,
                shrinkageWeightGrams: shrinkageWeightGrams,
                netWeightGrams: netWeightGrams,
                pricePerKgCents: pricePerKgCents,
                lineTotalCents: lineTotalCents,
                qualityNotes: qualityNotes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String purchaseTicketId,
                required String materialId,
                Value<String?> materialCode = const Value.absent(),
                Value<String> materialName = const Value.absent(),
                Value<String?> classificationId = const Value.absent(),
                Value<String?> classificationName = const Value.absent(),
                Value<String?> qualityLabel = const Value.absent(),
                required int grossWeightGrams,
                Value<int> tareWeightGrams = const Value.absent(),
                required String shrinkageType,
                Value<int?> shrinkagePctBasisPoints = const Value.absent(),
                Value<int> shrinkageWeightGrams = const Value.absent(),
                required int netWeightGrams,
                required int pricePerKgCents,
                required int lineTotalCents,
                Value<String?> qualityNotes = const Value.absent(),
                required String createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PurchaseTicketItemsCompanion.insert(
                id: id,
                purchaseTicketId: purchaseTicketId,
                materialId: materialId,
                materialCode: materialCode,
                materialName: materialName,
                classificationId: classificationId,
                classificationName: classificationName,
                qualityLabel: qualityLabel,
                grossWeightGrams: grossWeightGrams,
                tareWeightGrams: tareWeightGrams,
                shrinkageType: shrinkageType,
                shrinkagePctBasisPoints: shrinkagePctBasisPoints,
                shrinkageWeightGrams: shrinkageWeightGrams,
                netWeightGrams: netWeightGrams,
                pricePerKgCents: pricePerKgCents,
                lineTotalCents: lineTotalCents,
                qualityNotes: qualityNotes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PurchaseTicketItemsTable, PurchaseTicketItem>(
                    table,
                  ),
                  $$PurchaseTicketItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({purchaseTicketId = false, materialId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (purchaseTicketId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.purchaseTicketId,
                            referencedTable:
                                $$PurchaseTicketItemsTableReferences
                                    ._purchaseTicketIdTable(db),
                            referencedColumn:
                                $$PurchaseTicketItemsTableReferences
                                    ._purchaseTicketIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (materialId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.materialId,
                            referencedTable:
                                $$PurchaseTicketItemsTableReferences
                                    ._materialIdTable(db),
                            referencedColumn:
                                $$PurchaseTicketItemsTableReferences
                                    ._materialIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$PurchaseTicketItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PurchaseTicketItemsTable,
      PurchaseTicketItem,
      $$PurchaseTicketItemsTableFilterComposer,
      $$PurchaseTicketItemsTableOrderingComposer,
      $$PurchaseTicketItemsTableAnnotationComposer,
      $$PurchaseTicketItemsTableCreateCompanionBuilder,
      $$PurchaseTicketItemsTableUpdateCompanionBuilder,
      (PurchaseTicketItem, $$PurchaseTicketItemsTableReferences),
      PurchaseTicketItem,
      PrefetchHooks Function({bool purchaseTicketId, bool materialId})
    >;
typedef $$InventoryMovementsTableCreateCompanionBuilder =
    InventoryMovementsCompanion Function({
      required String id,
      required String materialId,
      required String movementType,
      required int quantityGrams,
      required String referenceType,
      required String referenceId,
      Value<String?> notes,
      required String createdAt,
      Value<int> rowid,
    });
typedef $$InventoryMovementsTableUpdateCompanionBuilder =
    InventoryMovementsCompanion Function({
      Value<String> id,
      Value<String> materialId,
      Value<String> movementType,
      Value<int> quantityGrams,
      Value<String> referenceType,
      Value<String> referenceId,
      Value<String?> notes,
      Value<String> createdAt,
      Value<int> rowid,
    });

final class $$InventoryMovementsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InventoryMovementsTable,
          InventoryMovement
        > {
  $$InventoryMovementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CatalogMaterialsTable _materialIdTable(_$AppDatabase db) => db
      .catalogMaterials
      .createAlias('inventory_movements__material_id__materials__id');

  $$CatalogMaterialsTableProcessedTableManager get materialId {
    final $_column = $_itemColumn<String>('material_id')!;

    final manager = $$CatalogMaterialsTableTableManager(
      $_db,
      $_db.catalogMaterials,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_materialIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InventoryMovementsTableFilterComposer
    extends Composer<_$AppDatabase, $InventoryMovementsTable> {
  $$InventoryMovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get movementType => $composableBuilder(
    column: $table.movementType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantityGrams => $composableBuilder(
    column: $table.quantityGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceType => $composableBuilder(
    column: $table.referenceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CatalogMaterialsTableFilterComposer get materialId {
    final $$CatalogMaterialsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.materialId,
      referencedTable: $db.catalogMaterials,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogMaterialsTableFilterComposer(
            $db: $db,
            $table: $db.catalogMaterials,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryMovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $InventoryMovementsTable> {
  $$InventoryMovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get movementType => $composableBuilder(
    column: $table.movementType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantityGrams => $composableBuilder(
    column: $table.quantityGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceType => $composableBuilder(
    column: $table.referenceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CatalogMaterialsTableOrderingComposer get materialId {
    final $$CatalogMaterialsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.materialId,
      referencedTable: $db.catalogMaterials,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogMaterialsTableOrderingComposer(
            $db: $db,
            $table: $db.catalogMaterials,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryMovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InventoryMovementsTable> {
  $$InventoryMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get movementType => $composableBuilder(
    column: $table.movementType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quantityGrams => $composableBuilder(
    column: $table.quantityGrams,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceType => $composableBuilder(
    column: $table.referenceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CatalogMaterialsTableAnnotationComposer get materialId {
    final $$CatalogMaterialsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.materialId,
      referencedTable: $db.catalogMaterials,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogMaterialsTableAnnotationComposer(
            $db: $db,
            $table: $db.catalogMaterials,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryMovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InventoryMovementsTable,
          InventoryMovement,
          $$InventoryMovementsTableFilterComposer,
          $$InventoryMovementsTableOrderingComposer,
          $$InventoryMovementsTableAnnotationComposer,
          $$InventoryMovementsTableCreateCompanionBuilder,
          $$InventoryMovementsTableUpdateCompanionBuilder,
          (InventoryMovement, $$InventoryMovementsTableReferences),
          InventoryMovement,
          PrefetchHooks Function({bool materialId})
        > {
  $$InventoryMovementsTableTableManager(
    _$AppDatabase db,
    $InventoryMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InventoryMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InventoryMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InventoryMovementsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> materialId = const Value.absent(),
                Value<String> movementType = const Value.absent(),
                Value<int> quantityGrams = const Value.absent(),
                Value<String> referenceType = const Value.absent(),
                Value<String> referenceId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryMovementsCompanion(
                id: id,
                materialId: materialId,
                movementType: movementType,
                quantityGrams: quantityGrams,
                referenceType: referenceType,
                referenceId: referenceId,
                notes: notes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String materialId,
                required String movementType,
                required int quantityGrams,
                required String referenceType,
                required String referenceId,
                Value<String?> notes = const Value.absent(),
                required String createdAt,
                Value<int> rowid = const Value.absent(),
              }) => InventoryMovementsCompanion.insert(
                id: id,
                materialId: materialId,
                movementType: movementType,
                quantityGrams: quantityGrams,
                referenceType: referenceType,
                referenceId: referenceId,
                notes: notes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InventoryMovementsTable, InventoryMovement>(
                    table,
                  ),
                  $$InventoryMovementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({materialId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (materialId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.materialId,
                        referencedTable: $$InventoryMovementsTableReferences
                            ._materialIdTable(db),
                        referencedColumn: $$InventoryMovementsTableReferences
                            ._materialIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$InventoryMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InventoryMovementsTable,
      InventoryMovement,
      $$InventoryMovementsTableFilterComposer,
      $$InventoryMovementsTableOrderingComposer,
      $$InventoryMovementsTableAnnotationComposer,
      $$InventoryMovementsTableCreateCompanionBuilder,
      $$InventoryMovementsTableUpdateCompanionBuilder,
      (InventoryMovement, $$InventoryMovementsTableReferences),
      InventoryMovement,
      PrefetchHooks Function({bool materialId})
    >;
typedef $$CashRegisterTableCreateCompanionBuilder =
    CashRegisterCompanion Function({
      required String id,
      required int openingBalanceCents,
      required String openedAt,
      Value<bool> isOpen,
      Value<String?> closedAt,
      required String createdAt,
      Value<int> rowid,
    });
typedef $$CashRegisterTableUpdateCompanionBuilder =
    CashRegisterCompanion Function({
      Value<String> id,
      Value<int> openingBalanceCents,
      Value<String> openedAt,
      Value<bool> isOpen,
      Value<String?> closedAt,
      Value<String> createdAt,
      Value<int> rowid,
    });

final class $$CashRegisterTableReferences
    extends
        BaseReferences<_$AppDatabase, $CashRegisterTable, CashRegisterData> {
  $$CashRegisterTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CashMovementsTable, List<CashMovement>>
  _cashMovementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cashMovements,
    aliasName: 'cash_register__id__cash_movements__cash_register_id',
  );

  $$CashMovementsTableProcessedTableManager get cashMovementsRefs {
    final manager = $$CashMovementsTableTableManager(
      $_db,
      $_db.cashMovements,
    ).filter((f) => f.cashRegisterId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cashMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CashCutsTable, List<CashCut>> _cashCutsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cashCuts,
    aliasName: 'cash_register__id__cash_cuts__cash_register_id',
  );

  $$CashCutsTableProcessedTableManager get cashCutsRefs {
    final manager = $$CashCutsTableTableManager(
      $_db,
      $_db.cashCuts,
    ).filter((f) => f.cashRegisterId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cashCutsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CashRegisterTableFilterComposer
    extends Composer<_$AppDatabase, $CashRegisterTable> {
  $$CashRegisterTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openingBalanceCents => $composableBuilder(
    column: $table.openingBalanceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOpen => $composableBuilder(
    column: $table.isOpen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> cashMovementsRefs(
    Expression<bool> Function($$CashMovementsTableFilterComposer f) f,
  ) {
    final $$CashMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cashMovements,
      getReferencedColumn: (t) => t.cashRegisterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashMovementsTableFilterComposer(
            $db: $db,
            $table: $db.cashMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cashCutsRefs(
    Expression<bool> Function($$CashCutsTableFilterComposer f) f,
  ) {
    final $$CashCutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cashCuts,
      getReferencedColumn: (t) => t.cashRegisterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashCutsTableFilterComposer(
            $db: $db,
            $table: $db.cashCuts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CashRegisterTableOrderingComposer
    extends Composer<_$AppDatabase, $CashRegisterTable> {
  $$CashRegisterTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openingBalanceCents => $composableBuilder(
    column: $table.openingBalanceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOpen => $composableBuilder(
    column: $table.isOpen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CashRegisterTableAnnotationComposer
    extends Composer<_$AppDatabase, $CashRegisterTable> {
  $$CashRegisterTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get openingBalanceCents => $composableBuilder(
    column: $table.openingBalanceCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);

  GeneratedColumn<bool> get isOpen =>
      $composableBuilder(column: $table.isOpen, builder: (column) => column);

  GeneratedColumn<String> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> cashMovementsRefs<T extends Object>(
    Expression<T> Function($$CashMovementsTableAnnotationComposer a) f,
  ) {
    final $$CashMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cashMovements,
      getReferencedColumn: (t) => t.cashRegisterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.cashMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cashCutsRefs<T extends Object>(
    Expression<T> Function($$CashCutsTableAnnotationComposer a) f,
  ) {
    final $$CashCutsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cashCuts,
      getReferencedColumn: (t) => t.cashRegisterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashCutsTableAnnotationComposer(
            $db: $db,
            $table: $db.cashCuts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CashRegisterTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CashRegisterTable,
          CashRegisterData,
          $$CashRegisterTableFilterComposer,
          $$CashRegisterTableOrderingComposer,
          $$CashRegisterTableAnnotationComposer,
          $$CashRegisterTableCreateCompanionBuilder,
          $$CashRegisterTableUpdateCompanionBuilder,
          (CashRegisterData, $$CashRegisterTableReferences),
          CashRegisterData,
          PrefetchHooks Function({bool cashMovementsRefs, bool cashCutsRefs})
        > {
  $$CashRegisterTableTableManager(_$AppDatabase db, $CashRegisterTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CashRegisterTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CashRegisterTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CashRegisterTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> openingBalanceCents = const Value.absent(),
                Value<String> openedAt = const Value.absent(),
                Value<bool> isOpen = const Value.absent(),
                Value<String?> closedAt = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashRegisterCompanion(
                id: id,
                openingBalanceCents: openingBalanceCents,
                openedAt: openedAt,
                isOpen: isOpen,
                closedAt: closedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int openingBalanceCents,
                required String openedAt,
                Value<bool> isOpen = const Value.absent(),
                Value<String?> closedAt = const Value.absent(),
                required String createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CashRegisterCompanion.insert(
                id: id,
                openingBalanceCents: openingBalanceCents,
                openedAt: openedAt,
                isOpen: isOpen,
                closedAt: closedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CashRegisterTable, CashRegisterData>(table),
                  $$CashRegisterTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({cashMovementsRefs = false, cashCutsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (cashMovementsRefs) db.cashMovements,
                    if (cashCutsRefs) db.cashCuts,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (cashMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          CashRegisterData,
                          $CashRegisterTable,
                          CashMovement,
                          $CashMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CashRegisterTableReferences
                              ._cashMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CashRegisterTableReferences(
                                db,
                                table,
                                p0,
                              ).cashMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cash_register_id',
                          typedResults: items,
                        ),
                      if (cashCutsRefs)
                        await $_getPrefetchedDataByColumns<
                          CashRegisterData,
                          $CashRegisterTable,
                          CashCut,
                          $CashCutsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CashRegisterTableReferences
                              ._cashCutsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CashRegisterTableReferences(
                                db,
                                table,
                                p0,
                              ).cashCutsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cash_register_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CashRegisterTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CashRegisterTable,
      CashRegisterData,
      $$CashRegisterTableFilterComposer,
      $$CashRegisterTableOrderingComposer,
      $$CashRegisterTableAnnotationComposer,
      $$CashRegisterTableCreateCompanionBuilder,
      $$CashRegisterTableUpdateCompanionBuilder,
      (CashRegisterData, $$CashRegisterTableReferences),
      CashRegisterData,
      PrefetchHooks Function({bool cashMovementsRefs, bool cashCutsRefs})
    >;
typedef $$CashMovementCategoriesTableCreateCompanionBuilder =
    CashMovementCategoriesCompanion Function({
      required String id,
      required String name,
      required String direction,
      Value<bool> isActive,
      Value<int> rowid,
    });
typedef $$CashMovementCategoriesTableUpdateCompanionBuilder =
    CashMovementCategoriesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> direction,
      Value<bool> isActive,
      Value<int> rowid,
    });

final class $$CashMovementCategoriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CashMovementCategoriesTable,
          CashMovementCategory
        > {
  $$CashMovementCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$CashMovementsTable, List<CashMovement>>
  _cashMovementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cashMovements,
    aliasName: 'cash_movement_categories__id__cash_movements__category_id',
  );

  $$CashMovementsTableProcessedTableManager get cashMovementsRefs {
    final manager = $$CashMovementsTableTableManager(
      $_db,
      $_db.cashMovements,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cashMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CashMovementCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CashMovementCategoriesTable> {
  $$CashMovementCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> cashMovementsRefs(
    Expression<bool> Function($$CashMovementsTableFilterComposer f) f,
  ) {
    final $$CashMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cashMovements,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashMovementsTableFilterComposer(
            $db: $db,
            $table: $db.cashMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CashMovementCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CashMovementCategoriesTable> {
  $$CashMovementCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CashMovementCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CashMovementCategoriesTable> {
  $$CashMovementCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  Expression<T> cashMovementsRefs<T extends Object>(
    Expression<T> Function($$CashMovementsTableAnnotationComposer a) f,
  ) {
    final $$CashMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cashMovements,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.cashMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CashMovementCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CashMovementCategoriesTable,
          CashMovementCategory,
          $$CashMovementCategoriesTableFilterComposer,
          $$CashMovementCategoriesTableOrderingComposer,
          $$CashMovementCategoriesTableAnnotationComposer,
          $$CashMovementCategoriesTableCreateCompanionBuilder,
          $$CashMovementCategoriesTableUpdateCompanionBuilder,
          (CashMovementCategory, $$CashMovementCategoriesTableReferences),
          CashMovementCategory,
          PrefetchHooks Function({bool cashMovementsRefs})
        > {
  $$CashMovementCategoriesTableTableManager(
    _$AppDatabase db,
    $CashMovementCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CashMovementCategoriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CashMovementCategoriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CashMovementCategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashMovementCategoriesCompanion(
                id: id,
                name: name,
                direction: direction,
                isActive: isActive,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String direction,
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashMovementCategoriesCompanion.insert(
                id: id,
                name: name,
                direction: direction,
                isActive: isActive,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $CashMovementCategoriesTable,
                    CashMovementCategory
                  >(table),
                  $$CashMovementCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cashMovementsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (cashMovementsRefs) db.cashMovements,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (cashMovementsRefs)
                    await $_getPrefetchedDataByColumns<
                      CashMovementCategory,
                      $CashMovementCategoriesTable,
                      CashMovement,
                      $CashMovementsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CashMovementCategoriesTableReferences
                          ._cashMovementsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CashMovementCategoriesTableReferences(
                            db,
                            table,
                            p0,
                          ).cashMovementsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'category_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CashMovementCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CashMovementCategoriesTable,
      CashMovementCategory,
      $$CashMovementCategoriesTableFilterComposer,
      $$CashMovementCategoriesTableOrderingComposer,
      $$CashMovementCategoriesTableAnnotationComposer,
      $$CashMovementCategoriesTableCreateCompanionBuilder,
      $$CashMovementCategoriesTableUpdateCompanionBuilder,
      (CashMovementCategory, $$CashMovementCategoriesTableReferences),
      CashMovementCategory,
      PrefetchHooks Function({bool cashMovementsRefs})
    >;
typedef $$CashMovementsTableCreateCompanionBuilder =
    CashMovementsCompanion Function({
      required String id,
      required String folio,
      required String cashRegisterId,
      Value<String?> categoryId,
      required String direction,
      required int amountCents,
      Value<String?> paymentMethod,
      Value<String?> referenceType,
      Value<String?> referenceId,
      required String title,
      required String description,
      required String movementAt,
      required String createdAt,
      Value<int> rowid,
    });
typedef $$CashMovementsTableUpdateCompanionBuilder =
    CashMovementsCompanion Function({
      Value<String> id,
      Value<String> folio,
      Value<String> cashRegisterId,
      Value<String?> categoryId,
      Value<String> direction,
      Value<int> amountCents,
      Value<String?> paymentMethod,
      Value<String?> referenceType,
      Value<String?> referenceId,
      Value<String> title,
      Value<String> description,
      Value<String> movementAt,
      Value<String> createdAt,
      Value<int> rowid,
    });

final class $$CashMovementsTableReferences
    extends BaseReferences<_$AppDatabase, $CashMovementsTable, CashMovement> {
  $$CashMovementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CashRegisterTable _cashRegisterIdTable(_$AppDatabase db) => db
      .cashRegister
      .createAlias('cash_movements__cash_register_id__cash_register__id');

  $$CashRegisterTableProcessedTableManager get cashRegisterId {
    final $_column = $_itemColumn<String>('cash_register_id')!;

    final manager = $$CashRegisterTableTableManager(
      $_db,
      $_db.cashRegister,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cashRegisterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CashMovementCategoriesTable _categoryIdTable(_$AppDatabase db) => db
      .cashMovementCategories
      .createAlias('cash_movements__category_id__cash_movement_categories__id');

  $$CashMovementCategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<String>('category_id');
    if ($_column == null) return null;
    final manager = $$CashMovementCategoriesTableTableManager(
      $_db,
      $_db.cashMovementCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CashMovementsTableFilterComposer
    extends Composer<_$AppDatabase, $CashMovementsTable> {
  $$CashMovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folio => $composableBuilder(
    column: $table.folio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceType => $composableBuilder(
    column: $table.referenceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get movementAt => $composableBuilder(
    column: $table.movementAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CashRegisterTableFilterComposer get cashRegisterId {
    final $$CashRegisterTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cashRegisterId,
      referencedTable: $db.cashRegister,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashRegisterTableFilterComposer(
            $db: $db,
            $table: $db.cashRegister,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CashMovementCategoriesTableFilterComposer get categoryId {
    final $$CashMovementCategoriesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryId,
          referencedTable: $db.cashMovementCategories,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CashMovementCategoriesTableFilterComposer(
                $db: $db,
                $table: $db.cashMovementCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$CashMovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $CashMovementsTable> {
  $$CashMovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folio => $composableBuilder(
    column: $table.folio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceType => $composableBuilder(
    column: $table.referenceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get movementAt => $composableBuilder(
    column: $table.movementAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CashRegisterTableOrderingComposer get cashRegisterId {
    final $$CashRegisterTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cashRegisterId,
      referencedTable: $db.cashRegister,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashRegisterTableOrderingComposer(
            $db: $db,
            $table: $db.cashRegister,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CashMovementCategoriesTableOrderingComposer get categoryId {
    final $$CashMovementCategoriesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryId,
          referencedTable: $db.cashMovementCategories,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CashMovementCategoriesTableOrderingComposer(
                $db: $db,
                $table: $db.cashMovementCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$CashMovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CashMovementsTable> {
  $$CashMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get folio =>
      $composableBuilder(column: $table.folio, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceType => $composableBuilder(
    column: $table.referenceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get movementAt => $composableBuilder(
    column: $table.movementAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CashRegisterTableAnnotationComposer get cashRegisterId {
    final $$CashRegisterTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cashRegisterId,
      referencedTable: $db.cashRegister,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashRegisterTableAnnotationComposer(
            $db: $db,
            $table: $db.cashRegister,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CashMovementCategoriesTableAnnotationComposer get categoryId {
    final $$CashMovementCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryId,
          referencedTable: $db.cashMovementCategories,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CashMovementCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.cashMovementCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$CashMovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CashMovementsTable,
          CashMovement,
          $$CashMovementsTableFilterComposer,
          $$CashMovementsTableOrderingComposer,
          $$CashMovementsTableAnnotationComposer,
          $$CashMovementsTableCreateCompanionBuilder,
          $$CashMovementsTableUpdateCompanionBuilder,
          (CashMovement, $$CashMovementsTableReferences),
          CashMovement,
          PrefetchHooks Function({bool cashRegisterId, bool categoryId})
        > {
  $$CashMovementsTableTableManager(_$AppDatabase db, $CashMovementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CashMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CashMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CashMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> folio = const Value.absent(),
                Value<String> cashRegisterId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<int> amountCents = const Value.absent(),
                Value<String?> paymentMethod = const Value.absent(),
                Value<String?> referenceType = const Value.absent(),
                Value<String?> referenceId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> movementAt = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashMovementsCompanion(
                id: id,
                folio: folio,
                cashRegisterId: cashRegisterId,
                categoryId: categoryId,
                direction: direction,
                amountCents: amountCents,
                paymentMethod: paymentMethod,
                referenceType: referenceType,
                referenceId: referenceId,
                title: title,
                description: description,
                movementAt: movementAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String folio,
                required String cashRegisterId,
                Value<String?> categoryId = const Value.absent(),
                required String direction,
                required int amountCents,
                Value<String?> paymentMethod = const Value.absent(),
                Value<String?> referenceType = const Value.absent(),
                Value<String?> referenceId = const Value.absent(),
                required String title,
                required String description,
                required String movementAt,
                required String createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CashMovementsCompanion.insert(
                id: id,
                folio: folio,
                cashRegisterId: cashRegisterId,
                categoryId: categoryId,
                direction: direction,
                amountCents: amountCents,
                paymentMethod: paymentMethod,
                referenceType: referenceType,
                referenceId: referenceId,
                title: title,
                description: description,
                movementAt: movementAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CashMovementsTable, CashMovement>(table),
                  $$CashMovementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({cashRegisterId = false, categoryId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (cashRegisterId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cashRegisterId,
                            referencedTable: $$CashMovementsTableReferences
                                ._cashRegisterIdTable(db),
                            referencedColumn: $$CashMovementsTableReferences
                                ._cashRegisterIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$CashMovementsTableReferences
                                ._categoryIdTable(db),
                            referencedColumn: $$CashMovementsTableReferences
                                ._categoryIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$CashMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CashMovementsTable,
      CashMovement,
      $$CashMovementsTableFilterComposer,
      $$CashMovementsTableOrderingComposer,
      $$CashMovementsTableAnnotationComposer,
      $$CashMovementsTableCreateCompanionBuilder,
      $$CashMovementsTableUpdateCompanionBuilder,
      (CashMovement, $$CashMovementsTableReferences),
      CashMovement,
      PrefetchHooks Function({bool cashRegisterId, bool categoryId})
    >;
typedef $$CashCutsTableCreateCompanionBuilder = CashCutsCompanion Function({
  required String id,
  required String folio,
  required String cashRegisterId,
  required String cutDate,
  required int openingBalanceCents,
  required int totalInflowsCents,
  required int totalOutflowsCents,
  required int expectedBalanceCents,
  Value<int?> countedCashCents,
  Value<int?> differenceCents,
  Value<String?> notes,
  required String createdAt,
  Value<int> rowid,
});
typedef $$CashCutsTableUpdateCompanionBuilder = CashCutsCompanion Function({
  Value<String> id,
  Value<String> folio,
  Value<String> cashRegisterId,
  Value<String> cutDate,
  Value<int> openingBalanceCents,
  Value<int> totalInflowsCents,
  Value<int> totalOutflowsCents,
  Value<int> expectedBalanceCents,
  Value<int?> countedCashCents,
  Value<int?> differenceCents,
  Value<String?> notes,
  Value<String> createdAt,
  Value<int> rowid,
});

final class $$CashCutsTableReferences
    extends BaseReferences<_$AppDatabase, $CashCutsTable, CashCut> {
  $$CashCutsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CashRegisterTable _cashRegisterIdTable(_$AppDatabase db) => db
      .cashRegister
      .createAlias('cash_cuts__cash_register_id__cash_register__id');

  $$CashRegisterTableProcessedTableManager get cashRegisterId {
    final $_column = $_itemColumn<String>('cash_register_id')!;

    final manager = $$CashRegisterTableTableManager(
      $_db,
      $_db.cashRegister,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cashRegisterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CashCutsTableFilterComposer
    extends Composer<_$AppDatabase, $CashCutsTable> {
  $$CashCutsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folio => $composableBuilder(
    column: $table.folio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cutDate => $composableBuilder(
    column: $table.cutDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openingBalanceCents => $composableBuilder(
    column: $table.openingBalanceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalInflowsCents => $composableBuilder(
    column: $table.totalInflowsCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalOutflowsCents => $composableBuilder(
    column: $table.totalOutflowsCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedBalanceCents => $composableBuilder(
    column: $table.expectedBalanceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get countedCashCents => $composableBuilder(
    column: $table.countedCashCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get differenceCents => $composableBuilder(
    column: $table.differenceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CashRegisterTableFilterComposer get cashRegisterId {
    final $$CashRegisterTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cashRegisterId,
      referencedTable: $db.cashRegister,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashRegisterTableFilterComposer(
            $db: $db,
            $table: $db.cashRegister,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CashCutsTableOrderingComposer
    extends Composer<_$AppDatabase, $CashCutsTable> {
  $$CashCutsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folio => $composableBuilder(
    column: $table.folio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cutDate => $composableBuilder(
    column: $table.cutDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openingBalanceCents => $composableBuilder(
    column: $table.openingBalanceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalInflowsCents => $composableBuilder(
    column: $table.totalInflowsCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalOutflowsCents => $composableBuilder(
    column: $table.totalOutflowsCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedBalanceCents => $composableBuilder(
    column: $table.expectedBalanceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get countedCashCents => $composableBuilder(
    column: $table.countedCashCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get differenceCents => $composableBuilder(
    column: $table.differenceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CashRegisterTableOrderingComposer get cashRegisterId {
    final $$CashRegisterTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cashRegisterId,
      referencedTable: $db.cashRegister,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashRegisterTableOrderingComposer(
            $db: $db,
            $table: $db.cashRegister,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CashCutsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CashCutsTable> {
  $$CashCutsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get folio =>
      $composableBuilder(column: $table.folio, builder: (column) => column);

  GeneratedColumn<String> get cutDate =>
      $composableBuilder(column: $table.cutDate, builder: (column) => column);

  GeneratedColumn<int> get openingBalanceCents => $composableBuilder(
    column: $table.openingBalanceCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalInflowsCents => $composableBuilder(
    column: $table.totalInflowsCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalOutflowsCents => $composableBuilder(
    column: $table.totalOutflowsCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expectedBalanceCents => $composableBuilder(
    column: $table.expectedBalanceCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get countedCashCents => $composableBuilder(
    column: $table.countedCashCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get differenceCents => $composableBuilder(
    column: $table.differenceCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CashRegisterTableAnnotationComposer get cashRegisterId {
    final $$CashRegisterTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cashRegisterId,
      referencedTable: $db.cashRegister,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashRegisterTableAnnotationComposer(
            $db: $db,
            $table: $db.cashRegister,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CashCutsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CashCutsTable,
          CashCut,
          $$CashCutsTableFilterComposer,
          $$CashCutsTableOrderingComposer,
          $$CashCutsTableAnnotationComposer,
          $$CashCutsTableCreateCompanionBuilder,
          $$CashCutsTableUpdateCompanionBuilder,
          (CashCut, $$CashCutsTableReferences),
          CashCut,
          PrefetchHooks Function({bool cashRegisterId})
        > {
  $$CashCutsTableTableManager(_$AppDatabase db, $CashCutsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CashCutsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CashCutsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CashCutsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> folio = const Value.absent(),
                Value<String> cashRegisterId = const Value.absent(),
                Value<String> cutDate = const Value.absent(),
                Value<int> openingBalanceCents = const Value.absent(),
                Value<int> totalInflowsCents = const Value.absent(),
                Value<int> totalOutflowsCents = const Value.absent(),
                Value<int> expectedBalanceCents = const Value.absent(),
                Value<int?> countedCashCents = const Value.absent(),
                Value<int?> differenceCents = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashCutsCompanion(
                id: id,
                folio: folio,
                cashRegisterId: cashRegisterId,
                cutDate: cutDate,
                openingBalanceCents: openingBalanceCents,
                totalInflowsCents: totalInflowsCents,
                totalOutflowsCents: totalOutflowsCents,
                expectedBalanceCents: expectedBalanceCents,
                countedCashCents: countedCashCents,
                differenceCents: differenceCents,
                notes: notes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String folio,
                required String cashRegisterId,
                required String cutDate,
                required int openingBalanceCents,
                required int totalInflowsCents,
                required int totalOutflowsCents,
                required int expectedBalanceCents,
                Value<int?> countedCashCents = const Value.absent(),
                Value<int?> differenceCents = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required String createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CashCutsCompanion.insert(
                id: id,
                folio: folio,
                cashRegisterId: cashRegisterId,
                cutDate: cutDate,
                openingBalanceCents: openingBalanceCents,
                totalInflowsCents: totalInflowsCents,
                totalOutflowsCents: totalOutflowsCents,
                expectedBalanceCents: expectedBalanceCents,
                countedCashCents: countedCashCents,
                differenceCents: differenceCents,
                notes: notes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CashCutsTable, CashCut>(table),
                  $$CashCutsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cashRegisterId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (cashRegisterId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cashRegisterId,
                        referencedTable: $$CashCutsTableReferences
                            ._cashRegisterIdTable(db),
                        referencedColumn: $$CashCutsTableReferences
                            ._cashRegisterIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CashCutsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CashCutsTable,
      CashCut,
      $$CashCutsTableFilterComposer,
      $$CashCutsTableOrderingComposer,
      $$CashCutsTableAnnotationComposer,
      $$CashCutsTableCreateCompanionBuilder,
      $$CashCutsTableUpdateCompanionBuilder,
      (CashCut, $$CashCutsTableReferences),
      CashCut,
      PrefetchHooks Function({bool cashRegisterId})
    >;
typedef $$DeliveryCutoffsTableCreateCompanionBuilder =
    DeliveryCutoffsCompanion Function({
      required String id,
      required String folio,
      Value<String?> buyerId,
      Value<String?> buyerName,
      required String destinationName,
      required String deliveryDate,
      required String status,
      Value<String?> notes,
      required String createdAt,
      Value<String?> confirmedAt,
      Value<int> rowid,
    });
typedef $$DeliveryCutoffsTableUpdateCompanionBuilder =
    DeliveryCutoffsCompanion Function({
      Value<String> id,
      Value<String> folio,
      Value<String?> buyerId,
      Value<String?> buyerName,
      Value<String> destinationName,
      Value<String> deliveryDate,
      Value<String> status,
      Value<String?> notes,
      Value<String> createdAt,
      Value<String?> confirmedAt,
      Value<int> rowid,
    });

final class $$DeliveryCutoffsTableReferences
    extends
        BaseReferences<_$AppDatabase, $DeliveryCutoffsTable, DeliveryCutoff> {
  $$DeliveryCutoffsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BuyersTable _buyerIdTable(_$AppDatabase db) =>
      db.buyers.createAlias('delivery_cutoffs__buyer_id__buyers__id');

  $$BuyersTableProcessedTableManager? get buyerId {
    final $_column = $_itemColumn<String>('buyer_id');
    if ($_column == null) return null;
    final manager = $$BuyersTableTableManager(
      $_db,
      $_db.buyers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_buyerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DeliveryPackagesTable, List<DeliveryPackage>>
  _deliveryPackagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.deliveryPackages,
    aliasName: 'delivery_cutoffs__id__delivery_packages__delivery_cutoff_id',
  );

  $$DeliveryPackagesTableProcessedTableManager get deliveryPackagesRefs {
    final manager =
        $$DeliveryPackagesTableTableManager($_db, $_db.deliveryPackages).filter(
          (f) => f.deliveryCutoffId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _deliveryPackagesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DeliveryCutoffsTableFilterComposer
    extends Composer<_$AppDatabase, $DeliveryCutoffsTable> {
  $$DeliveryCutoffsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folio => $composableBuilder(
    column: $table.folio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buyerName => $composableBuilder(
    column: $table.buyerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get destinationName => $composableBuilder(
    column: $table.destinationName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deliveryDate => $composableBuilder(
    column: $table.deliveryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get confirmedAt => $composableBuilder(
    column: $table.confirmedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BuyersTableFilterComposer get buyerId {
    final $$BuyersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.buyerId,
      referencedTable: $db.buyers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BuyersTableFilterComposer(
            $db: $db,
            $table: $db.buyers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> deliveryPackagesRefs(
    Expression<bool> Function($$DeliveryPackagesTableFilterComposer f) f,
  ) {
    final $$DeliveryPackagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deliveryPackages,
      getReferencedColumn: (t) => t.deliveryCutoffId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeliveryPackagesTableFilterComposer(
            $db: $db,
            $table: $db.deliveryPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DeliveryCutoffsTableOrderingComposer
    extends Composer<_$AppDatabase, $DeliveryCutoffsTable> {
  $$DeliveryCutoffsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folio => $composableBuilder(
    column: $table.folio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buyerName => $composableBuilder(
    column: $table.buyerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destinationName => $composableBuilder(
    column: $table.destinationName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deliveryDate => $composableBuilder(
    column: $table.deliveryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confirmedAt => $composableBuilder(
    column: $table.confirmedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BuyersTableOrderingComposer get buyerId {
    final $$BuyersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.buyerId,
      referencedTable: $db.buyers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BuyersTableOrderingComposer(
            $db: $db,
            $table: $db.buyers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeliveryCutoffsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeliveryCutoffsTable> {
  $$DeliveryCutoffsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get folio =>
      $composableBuilder(column: $table.folio, builder: (column) => column);

  GeneratedColumn<String> get buyerName =>
      $composableBuilder(column: $table.buyerName, builder: (column) => column);

  GeneratedColumn<String> get destinationName => $composableBuilder(
    column: $table.destinationName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deliveryDate => $composableBuilder(
    column: $table.deliveryDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get confirmedAt => $composableBuilder(
    column: $table.confirmedAt,
    builder: (column) => column,
  );

  $$BuyersTableAnnotationComposer get buyerId {
    final $$BuyersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.buyerId,
      referencedTable: $db.buyers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BuyersTableAnnotationComposer(
            $db: $db,
            $table: $db.buyers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> deliveryPackagesRefs<T extends Object>(
    Expression<T> Function($$DeliveryPackagesTableAnnotationComposer a) f,
  ) {
    final $$DeliveryPackagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deliveryPackages,
      getReferencedColumn: (t) => t.deliveryCutoffId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeliveryPackagesTableAnnotationComposer(
            $db: $db,
            $table: $db.deliveryPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DeliveryCutoffsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeliveryCutoffsTable,
          DeliveryCutoff,
          $$DeliveryCutoffsTableFilterComposer,
          $$DeliveryCutoffsTableOrderingComposer,
          $$DeliveryCutoffsTableAnnotationComposer,
          $$DeliveryCutoffsTableCreateCompanionBuilder,
          $$DeliveryCutoffsTableUpdateCompanionBuilder,
          (DeliveryCutoff, $$DeliveryCutoffsTableReferences),
          DeliveryCutoff,
          PrefetchHooks Function({bool buyerId, bool deliveryPackagesRefs})
        > {
  $$DeliveryCutoffsTableTableManager(
    _$AppDatabase db,
    $DeliveryCutoffsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeliveryCutoffsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeliveryCutoffsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeliveryCutoffsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> folio = const Value.absent(),
                Value<String?> buyerId = const Value.absent(),
                Value<String?> buyerName = const Value.absent(),
                Value<String> destinationName = const Value.absent(),
                Value<String> deliveryDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String?> confirmedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeliveryCutoffsCompanion(
                id: id,
                folio: folio,
                buyerId: buyerId,
                buyerName: buyerName,
                destinationName: destinationName,
                deliveryDate: deliveryDate,
                status: status,
                notes: notes,
                createdAt: createdAt,
                confirmedAt: confirmedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String folio,
                Value<String?> buyerId = const Value.absent(),
                Value<String?> buyerName = const Value.absent(),
                required String destinationName,
                required String deliveryDate,
                required String status,
                Value<String?> notes = const Value.absent(),
                required String createdAt,
                Value<String?> confirmedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeliveryCutoffsCompanion.insert(
                id: id,
                folio: folio,
                buyerId: buyerId,
                buyerName: buyerName,
                destinationName: destinationName,
                deliveryDate: deliveryDate,
                status: status,
                notes: notes,
                createdAt: createdAt,
                confirmedAt: confirmedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeliveryCutoffsTable, DeliveryCutoff>(table),
                  $$DeliveryCutoffsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({buyerId = false, deliveryPackagesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (deliveryPackagesRefs) db.deliveryPackages,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (buyerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.buyerId,
                            referencedTable: $$DeliveryCutoffsTableReferences
                                ._buyerIdTable(db),
                            referencedColumn: $$DeliveryCutoffsTableReferences
                                ._buyerIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (deliveryPackagesRefs)
                        await $_getPrefetchedDataByColumns<
                          DeliveryCutoff,
                          $DeliveryCutoffsTable,
                          DeliveryPackage,
                          $DeliveryPackagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DeliveryCutoffsTableReferences
                              ._deliveryPackagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DeliveryCutoffsTableReferences(
                                db,
                                table,
                                p0,
                              ).deliveryPackagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'delivery_cutoff_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DeliveryCutoffsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeliveryCutoffsTable,
      DeliveryCutoff,
      $$DeliveryCutoffsTableFilterComposer,
      $$DeliveryCutoffsTableOrderingComposer,
      $$DeliveryCutoffsTableAnnotationComposer,
      $$DeliveryCutoffsTableCreateCompanionBuilder,
      $$DeliveryCutoffsTableUpdateCompanionBuilder,
      (DeliveryCutoff, $$DeliveryCutoffsTableReferences),
      DeliveryCutoff,
      PrefetchHooks Function({bool buyerId, bool deliveryPackagesRefs})
    >;
typedef $$DeliveryPackagesTableCreateCompanionBuilder =
    DeliveryPackagesCompanion Function({
      required String id,
      required String deliveryCutoffId,
      required String materialId,
      required String materialName,
      required String materialSymbol,
      Value<String> classificationLabel,
      required String packageType,
      Value<int> packageCount,
      required int netWeightGrams,
      Value<int> shrinkagePctBasisPoints,
      Value<int> referencePricePerKgCents,
      Value<int> salePricePerKgCents,
      Value<String?> notes,
      required String createdAt,
      Value<int> rowid,
    });
typedef $$DeliveryPackagesTableUpdateCompanionBuilder =
    DeliveryPackagesCompanion Function({
      Value<String> id,
      Value<String> deliveryCutoffId,
      Value<String> materialId,
      Value<String> materialName,
      Value<String> materialSymbol,
      Value<String> classificationLabel,
      Value<String> packageType,
      Value<int> packageCount,
      Value<int> netWeightGrams,
      Value<int> shrinkagePctBasisPoints,
      Value<int> referencePricePerKgCents,
      Value<int> salePricePerKgCents,
      Value<String?> notes,
      Value<String> createdAt,
      Value<int> rowid,
    });

final class $$DeliveryPackagesTableReferences
    extends
        BaseReferences<_$AppDatabase, $DeliveryPackagesTable, DeliveryPackage> {
  $$DeliveryPackagesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DeliveryCutoffsTable _deliveryCutoffIdTable(_$AppDatabase db) =>
      db.deliveryCutoffs.createAlias(
        'delivery_packages__delivery_cutoff_id__delivery_cutoffs__id',
      );

  $$DeliveryCutoffsTableProcessedTableManager get deliveryCutoffId {
    final $_column = $_itemColumn<String>('delivery_cutoff_id')!;

    final manager = $$DeliveryCutoffsTableTableManager(
      $_db,
      $_db.deliveryCutoffs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deliveryCutoffIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CatalogMaterialsTable _materialIdTable(_$AppDatabase db) => db
      .catalogMaterials
      .createAlias('delivery_packages__material_id__materials__id');

  $$CatalogMaterialsTableProcessedTableManager get materialId {
    final $_column = $_itemColumn<String>('material_id')!;

    final manager = $$CatalogMaterialsTableTableManager(
      $_db,
      $_db.catalogMaterials,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_materialIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DeliveryPackagesTableFilterComposer
    extends Composer<_$AppDatabase, $DeliveryPackagesTable> {
  $$DeliveryPackagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get materialName => $composableBuilder(
    column: $table.materialName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get materialSymbol => $composableBuilder(
    column: $table.materialSymbol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get classificationLabel => $composableBuilder(
    column: $table.classificationLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packageType => $composableBuilder(
    column: $table.packageType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get packageCount => $composableBuilder(
    column: $table.packageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get netWeightGrams => $composableBuilder(
    column: $table.netWeightGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shrinkagePctBasisPoints => $composableBuilder(
    column: $table.shrinkagePctBasisPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get referencePricePerKgCents => $composableBuilder(
    column: $table.referencePricePerKgCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get salePricePerKgCents => $composableBuilder(
    column: $table.salePricePerKgCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DeliveryCutoffsTableFilterComposer get deliveryCutoffId {
    final $$DeliveryCutoffsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deliveryCutoffId,
      referencedTable: $db.deliveryCutoffs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeliveryCutoffsTableFilterComposer(
            $db: $db,
            $table: $db.deliveryCutoffs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CatalogMaterialsTableFilterComposer get materialId {
    final $$CatalogMaterialsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.materialId,
      referencedTable: $db.catalogMaterials,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogMaterialsTableFilterComposer(
            $db: $db,
            $table: $db.catalogMaterials,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeliveryPackagesTableOrderingComposer
    extends Composer<_$AppDatabase, $DeliveryPackagesTable> {
  $$DeliveryPackagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get materialName => $composableBuilder(
    column: $table.materialName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get materialSymbol => $composableBuilder(
    column: $table.materialSymbol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get classificationLabel => $composableBuilder(
    column: $table.classificationLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packageType => $composableBuilder(
    column: $table.packageType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get packageCount => $composableBuilder(
    column: $table.packageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get netWeightGrams => $composableBuilder(
    column: $table.netWeightGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shrinkagePctBasisPoints => $composableBuilder(
    column: $table.shrinkagePctBasisPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get referencePricePerKgCents => $composableBuilder(
    column: $table.referencePricePerKgCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get salePricePerKgCents => $composableBuilder(
    column: $table.salePricePerKgCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DeliveryCutoffsTableOrderingComposer get deliveryCutoffId {
    final $$DeliveryCutoffsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deliveryCutoffId,
      referencedTable: $db.deliveryCutoffs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeliveryCutoffsTableOrderingComposer(
            $db: $db,
            $table: $db.deliveryCutoffs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CatalogMaterialsTableOrderingComposer get materialId {
    final $$CatalogMaterialsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.materialId,
      referencedTable: $db.catalogMaterials,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogMaterialsTableOrderingComposer(
            $db: $db,
            $table: $db.catalogMaterials,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeliveryPackagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeliveryPackagesTable> {
  $$DeliveryPackagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get materialName => $composableBuilder(
    column: $table.materialName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get materialSymbol => $composableBuilder(
    column: $table.materialSymbol,
    builder: (column) => column,
  );

  GeneratedColumn<String> get classificationLabel => $composableBuilder(
    column: $table.classificationLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get packageType => $composableBuilder(
    column: $table.packageType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get packageCount => $composableBuilder(
    column: $table.packageCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get netWeightGrams => $composableBuilder(
    column: $table.netWeightGrams,
    builder: (column) => column,
  );

  GeneratedColumn<int> get shrinkagePctBasisPoints => $composableBuilder(
    column: $table.shrinkagePctBasisPoints,
    builder: (column) => column,
  );

  GeneratedColumn<int> get referencePricePerKgCents => $composableBuilder(
    column: $table.referencePricePerKgCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get salePricePerKgCents => $composableBuilder(
    column: $table.salePricePerKgCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$DeliveryCutoffsTableAnnotationComposer get deliveryCutoffId {
    final $$DeliveryCutoffsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deliveryCutoffId,
      referencedTable: $db.deliveryCutoffs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeliveryCutoffsTableAnnotationComposer(
            $db: $db,
            $table: $db.deliveryCutoffs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CatalogMaterialsTableAnnotationComposer get materialId {
    final $$CatalogMaterialsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.materialId,
      referencedTable: $db.catalogMaterials,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogMaterialsTableAnnotationComposer(
            $db: $db,
            $table: $db.catalogMaterials,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeliveryPackagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeliveryPackagesTable,
          DeliveryPackage,
          $$DeliveryPackagesTableFilterComposer,
          $$DeliveryPackagesTableOrderingComposer,
          $$DeliveryPackagesTableAnnotationComposer,
          $$DeliveryPackagesTableCreateCompanionBuilder,
          $$DeliveryPackagesTableUpdateCompanionBuilder,
          (DeliveryPackage, $$DeliveryPackagesTableReferences),
          DeliveryPackage,
          PrefetchHooks Function({bool deliveryCutoffId, bool materialId})
        > {
  $$DeliveryPackagesTableTableManager(
    _$AppDatabase db,
    $DeliveryPackagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeliveryPackagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeliveryPackagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeliveryPackagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> deliveryCutoffId = const Value.absent(),
                Value<String> materialId = const Value.absent(),
                Value<String> materialName = const Value.absent(),
                Value<String> materialSymbol = const Value.absent(),
                Value<String> classificationLabel = const Value.absent(),
                Value<String> packageType = const Value.absent(),
                Value<int> packageCount = const Value.absent(),
                Value<int> netWeightGrams = const Value.absent(),
                Value<int> shrinkagePctBasisPoints = const Value.absent(),
                Value<int> referencePricePerKgCents = const Value.absent(),
                Value<int> salePricePerKgCents = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeliveryPackagesCompanion(
                id: id,
                deliveryCutoffId: deliveryCutoffId,
                materialId: materialId,
                materialName: materialName,
                materialSymbol: materialSymbol,
                classificationLabel: classificationLabel,
                packageType: packageType,
                packageCount: packageCount,
                netWeightGrams: netWeightGrams,
                shrinkagePctBasisPoints: shrinkagePctBasisPoints,
                referencePricePerKgCents: referencePricePerKgCents,
                salePricePerKgCents: salePricePerKgCents,
                notes: notes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String deliveryCutoffId,
                required String materialId,
                required String materialName,
                required String materialSymbol,
                Value<String> classificationLabel = const Value.absent(),
                required String packageType,
                Value<int> packageCount = const Value.absent(),
                required int netWeightGrams,
                Value<int> shrinkagePctBasisPoints = const Value.absent(),
                Value<int> referencePricePerKgCents = const Value.absent(),
                Value<int> salePricePerKgCents = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required String createdAt,
                Value<int> rowid = const Value.absent(),
              }) => DeliveryPackagesCompanion.insert(
                id: id,
                deliveryCutoffId: deliveryCutoffId,
                materialId: materialId,
                materialName: materialName,
                materialSymbol: materialSymbol,
                classificationLabel: classificationLabel,
                packageType: packageType,
                packageCount: packageCount,
                netWeightGrams: netWeightGrams,
                shrinkagePctBasisPoints: shrinkagePctBasisPoints,
                referencePricePerKgCents: referencePricePerKgCents,
                salePricePerKgCents: salePricePerKgCents,
                notes: notes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeliveryPackagesTable, DeliveryPackage>(table),
                  $$DeliveryPackagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({deliveryCutoffId = false, materialId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (deliveryCutoffId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.deliveryCutoffId,
                            referencedTable: $$DeliveryPackagesTableReferences
                                ._deliveryCutoffIdTable(db),
                            referencedColumn: $$DeliveryPackagesTableReferences
                                ._deliveryCutoffIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (materialId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.materialId,
                            referencedTable: $$DeliveryPackagesTableReferences
                                ._materialIdTable(db),
                            referencedColumn: $$DeliveryPackagesTableReferences
                                ._materialIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$DeliveryPackagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeliveryPackagesTable,
      DeliveryPackage,
      $$DeliveryPackagesTableFilterComposer,
      $$DeliveryPackagesTableOrderingComposer,
      $$DeliveryPackagesTableAnnotationComposer,
      $$DeliveryPackagesTableCreateCompanionBuilder,
      $$DeliveryPackagesTableUpdateCompanionBuilder,
      (DeliveryPackage, $$DeliveryPackagesTableReferences),
      DeliveryPackage,
      PrefetchHooks Function({bool deliveryCutoffId, bool materialId})
    >;
typedef $$BackupHistoryTableCreateCompanionBuilder =
    BackupHistoryCompanion Function({
      required String id,
      required String code,
      required String fileName,
      required String filePath,
      required String createdAt,
      Value<int?> fileSizeBytes,
      required String status,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$BackupHistoryTableUpdateCompanionBuilder =
    BackupHistoryCompanion Function({
      Value<String> id,
      Value<String> code,
      Value<String> fileName,
      Value<String> filePath,
      Value<String> createdAt,
      Value<int?> fileSizeBytes,
      Value<String> status,
      Value<String?> notes,
      Value<int> rowid,
    });

class $$BackupHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $BackupHistoryTable> {
  $$BackupHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BackupHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $BackupHistoryTable> {
  $$BackupHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BackupHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $BackupHistoryTable> {
  $$BackupHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$BackupHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BackupHistoryTable,
          BackupHistoryData,
          $$BackupHistoryTableFilterComposer,
          $$BackupHistoryTableOrderingComposer,
          $$BackupHistoryTableAnnotationComposer,
          $$BackupHistoryTableCreateCompanionBuilder,
          $$BackupHistoryTableUpdateCompanionBuilder,
          (
            BackupHistoryData,
            BaseReferences<
              _$AppDatabase,
              $BackupHistoryTable,
              BackupHistoryData
            >,
          ),
          BackupHistoryData,
          PrefetchHooks Function()
        > {
  $$BackupHistoryTableTableManager(_$AppDatabase db, $BackupHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BackupHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BackupHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BackupHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int?> fileSizeBytes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BackupHistoryCompanion(
                id: id,
                code: code,
                fileName: fileName,
                filePath: filePath,
                createdAt: createdAt,
                fileSizeBytes: fileSizeBytes,
                status: status,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String code,
                required String fileName,
                required String filePath,
                required String createdAt,
                Value<int?> fileSizeBytes = const Value.absent(),
                required String status,
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BackupHistoryCompanion.insert(
                id: id,
                code: code,
                fileName: fileName,
                filePath: filePath,
                createdAt: createdAt,
                fileSizeBytes: fileSizeBytes,
                status: status,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BackupHistoryTable, BackupHistoryData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BackupHistoryTable,
                    BackupHistoryData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BackupHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BackupHistoryTable,
      BackupHistoryData,
      $$BackupHistoryTableFilterComposer,
      $$BackupHistoryTableOrderingComposer,
      $$BackupHistoryTableAnnotationComposer,
      $$BackupHistoryTableCreateCompanionBuilder,
      $$BackupHistoryTableUpdateCompanionBuilder,
      (
        BackupHistoryData,
        BaseReferences<_$AppDatabase, $BackupHistoryTable, BackupHistoryData>,
      ),
      BackupHistoryData,
      PrefetchHooks Function()
    >;
typedef $$ReportExportsTableCreateCompanionBuilder =
    ReportExportsCompanion Function({
      required String id,
      required String format,
      required String periodType,
      Value<String?> startDate,
      Value<String?> endDate,
      Value<String?> classificationFilter,
      Value<String?> materialFilter,
      Value<bool> includeFinancialSummary,
      Value<bool> includeSellerAndRateDetail,
      Value<int> recordCount,
      Value<int> totalSpentCents,
      required String fileName,
      required String filePath,
      Value<String?> sharedVia,
      required String createdAt,
      Value<int> rowid,
    });
typedef $$ReportExportsTableUpdateCompanionBuilder =
    ReportExportsCompanion Function({
      Value<String> id,
      Value<String> format,
      Value<String> periodType,
      Value<String?> startDate,
      Value<String?> endDate,
      Value<String?> classificationFilter,
      Value<String?> materialFilter,
      Value<bool> includeFinancialSummary,
      Value<bool> includeSellerAndRateDetail,
      Value<int> recordCount,
      Value<int> totalSpentCents,
      Value<String> fileName,
      Value<String> filePath,
      Value<String?> sharedVia,
      Value<String> createdAt,
      Value<int> rowid,
    });

class $$ReportExportsTableFilterComposer
    extends Composer<_$AppDatabase, $ReportExportsTable> {
  $$ReportExportsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periodType => $composableBuilder(
    column: $table.periodType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get classificationFilter => $composableBuilder(
    column: $table.classificationFilter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get materialFilter => $composableBuilder(
    column: $table.materialFilter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get includeFinancialSummary => $composableBuilder(
    column: $table.includeFinancialSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get includeSellerAndRateDetail => $composableBuilder(
    column: $table.includeSellerAndRateDetail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordCount => $composableBuilder(
    column: $table.recordCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSpentCents => $composableBuilder(
    column: $table.totalSpentCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sharedVia => $composableBuilder(
    column: $table.sharedVia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReportExportsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReportExportsTable> {
  $$ReportExportsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodType => $composableBuilder(
    column: $table.periodType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get classificationFilter => $composableBuilder(
    column: $table.classificationFilter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get materialFilter => $composableBuilder(
    column: $table.materialFilter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get includeFinancialSummary => $composableBuilder(
    column: $table.includeFinancialSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get includeSellerAndRateDetail => $composableBuilder(
    column: $table.includeSellerAndRateDetail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordCount => $composableBuilder(
    column: $table.recordCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSpentCents => $composableBuilder(
    column: $table.totalSpentCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sharedVia => $composableBuilder(
    column: $table.sharedVia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReportExportsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReportExportsTable> {
  $$ReportExportsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get periodType => $composableBuilder(
    column: $table.periodType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get classificationFilter => $composableBuilder(
    column: $table.classificationFilter,
    builder: (column) => column,
  );

  GeneratedColumn<String> get materialFilter => $composableBuilder(
    column: $table.materialFilter,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get includeFinancialSummary => $composableBuilder(
    column: $table.includeFinancialSummary,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get includeSellerAndRateDetail => $composableBuilder(
    column: $table.includeSellerAndRateDetail,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recordCount => $composableBuilder(
    column: $table.recordCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalSpentCents => $composableBuilder(
    column: $table.totalSpentCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get sharedVia =>
      $composableBuilder(column: $table.sharedVia, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ReportExportsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReportExportsTable,
          ReportExport,
          $$ReportExportsTableFilterComposer,
          $$ReportExportsTableOrderingComposer,
          $$ReportExportsTableAnnotationComposer,
          $$ReportExportsTableCreateCompanionBuilder,
          $$ReportExportsTableUpdateCompanionBuilder,
          (
            ReportExport,
            BaseReferences<_$AppDatabase, $ReportExportsTable, ReportExport>,
          ),
          ReportExport,
          PrefetchHooks Function()
        > {
  $$ReportExportsTableTableManager(_$AppDatabase db, $ReportExportsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReportExportsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReportExportsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReportExportsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<String> periodType = const Value.absent(),
                Value<String?> startDate = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<String?> classificationFilter = const Value.absent(),
                Value<String?> materialFilter = const Value.absent(),
                Value<bool> includeFinancialSummary = const Value.absent(),
                Value<bool> includeSellerAndRateDetail = const Value.absent(),
                Value<int> recordCount = const Value.absent(),
                Value<int> totalSpentCents = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String?> sharedVia = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReportExportsCompanion(
                id: id,
                format: format,
                periodType: periodType,
                startDate: startDate,
                endDate: endDate,
                classificationFilter: classificationFilter,
                materialFilter: materialFilter,
                includeFinancialSummary: includeFinancialSummary,
                includeSellerAndRateDetail: includeSellerAndRateDetail,
                recordCount: recordCount,
                totalSpentCents: totalSpentCents,
                fileName: fileName,
                filePath: filePath,
                sharedVia: sharedVia,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String format,
                required String periodType,
                Value<String?> startDate = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<String?> classificationFilter = const Value.absent(),
                Value<String?> materialFilter = const Value.absent(),
                Value<bool> includeFinancialSummary = const Value.absent(),
                Value<bool> includeSellerAndRateDetail = const Value.absent(),
                Value<int> recordCount = const Value.absent(),
                Value<int> totalSpentCents = const Value.absent(),
                required String fileName,
                required String filePath,
                Value<String?> sharedVia = const Value.absent(),
                required String createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ReportExportsCompanion.insert(
                id: id,
                format: format,
                periodType: periodType,
                startDate: startDate,
                endDate: endDate,
                classificationFilter: classificationFilter,
                materialFilter: materialFilter,
                includeFinancialSummary: includeFinancialSummary,
                includeSellerAndRateDetail: includeSellerAndRateDetail,
                recordCount: recordCount,
                totalSpentCents: totalSpentCents,
                fileName: fileName,
                filePath: filePath,
                sharedVia: sharedVia,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReportExportsTable, ReportExport>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ReportExportsTable,
                    ReportExport
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReportExportsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReportExportsTable,
      ReportExport,
      $$ReportExportsTableFilterComposer,
      $$ReportExportsTableOrderingComposer,
      $$ReportExportsTableAnnotationComposer,
      $$ReportExportsTableCreateCompanionBuilder,
      $$ReportExportsTableUpdateCompanionBuilder,
      (
        ReportExport,
        BaseReferences<_$AppDatabase, $ReportExportsTable, ReportExport>,
      ),
      ReportExport,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MaterialsTableTableTableManager get materialsTable =>
      $$MaterialsTableTableTableManager(_db, _db.materialsTable);
  $$PurchasesTableTableTableManager get purchasesTable =>
      $$PurchasesTableTableTableManager(_db, _db.purchasesTable);
  $$WasteRecordsTableTableTableManager get wasteRecordsTable =>
      $$WasteRecordsTableTableTableManager(_db, _db.wasteRecordsTable);
  $$MaterialClassificationsTableTableManager get materialClassifications =>
      $$MaterialClassificationsTableTableManager(
        _db,
        _db.materialClassifications,
      );
  $$CatalogMaterialsTableTableManager get catalogMaterials =>
      $$CatalogMaterialsTableTableManager(_db, _db.catalogMaterials);
  $$SellersTableTableManager get sellers =>
      $$SellersTableTableManager(_db, _db.sellers);
  $$BuyersTableTableManager get buyers =>
      $$BuyersTableTableManager(_db, _db.buyers);
  $$PriceListsTableTableManager get priceLists =>
      $$PriceListsTableTableManager(_db, _db.priceLists);
  $$PriceListItemsTableTableManager get priceListItems =>
      $$PriceListItemsTableTableManager(_db, _db.priceListItems);
  $$PurchaseTicketsTableTableManager get purchaseTickets =>
      $$PurchaseTicketsTableTableManager(_db, _db.purchaseTickets);
  $$PurchaseTicketItemsTableTableManager get purchaseTicketItems =>
      $$PurchaseTicketItemsTableTableManager(_db, _db.purchaseTicketItems);
  $$InventoryMovementsTableTableManager get inventoryMovements =>
      $$InventoryMovementsTableTableManager(_db, _db.inventoryMovements);
  $$CashRegisterTableTableManager get cashRegister =>
      $$CashRegisterTableTableManager(_db, _db.cashRegister);
  $$CashMovementCategoriesTableTableManager get cashMovementCategories =>
      $$CashMovementCategoriesTableTableManager(
        _db,
        _db.cashMovementCategories,
      );
  $$CashMovementsTableTableManager get cashMovements =>
      $$CashMovementsTableTableManager(_db, _db.cashMovements);
  $$CashCutsTableTableManager get cashCuts =>
      $$CashCutsTableTableManager(_db, _db.cashCuts);
  $$DeliveryCutoffsTableTableManager get deliveryCutoffs =>
      $$DeliveryCutoffsTableTableManager(_db, _db.deliveryCutoffs);
  $$DeliveryPackagesTableTableManager get deliveryPackages =>
      $$DeliveryPackagesTableTableManager(_db, _db.deliveryPackages);
  $$BackupHistoryTableTableManager get backupHistory =>
      $$BackupHistoryTableTableManager(_db, _db.backupHistory);
  $$ReportExportsTableTableManager get reportExports =>
      $$ReportExportsTableTableManager(_db, _db.reportExports);
}

/// Dirección del movimiento en la caja única (`cash_movements.direction` MVP v1.0).
enum CashMovementDirection {
  inflow('INFLOW', 'Ingreso'),
  outflow('OUTFLOW', 'Egreso');

  final String code;
  final String displayName;

  const CashMovementDirection(this.code, this.displayName);

  static CashMovementDirection fromCode(String? code) {
    return code == 'INFLOW'
        ? CashMovementDirection.inflow
        : CashMovementDirection.outflow;
  }
}

/// Método de pago permitido en el MVP v1.0 (`CASH` o `SPEI_TRANSFER`, prohibido crédito).
enum CashPaymentMethod {
  cash('CASH', 'Efectivo • Caja Única'),
  speiTransfer('SPEI_TRANSFER', 'Transferencia SPEI');

  final String code;
  final String displayName;

  const CashPaymentMethod(this.code, this.displayName);

  static CashPaymentMethod fromCode(String? code) {
    return code == 'SPEI_TRANSFER'
        ? CashPaymentMethod.speiTransfer
        : CashPaymentMethod.cash;
  }
}

/// Movimiento monetario individual en caja única (`cash_movements` MVP v1.0).
/// Almacena importes estrictamente en centavos enteros (`amountCents > 0`, `rounding = none`).
class CashMovementRecord {
  final String id;
  final String folio;
  final CashMovementDirection direction;
  final int amountCents;
  final CashPaymentMethod paymentMethod;
  final String category;
  final String title;
  final String description;
  final String? referenceType; // 'PURCHASE_TICKET', 'MANUAL_INFLOW', 'MANUAL_EXPENSE'
  final String? referenceId;
  final DateTime createdAt;

  const CashMovementRecord({
    required this.id,
    required this.folio,
    required this.direction,
    required this.amountCents,
    required this.paymentMethod,
    required this.category,
    required this.title,
    this.description = '',
    this.referenceType,
    this.referenceId,
    required this.createdAt,
  });

  bool get isPurchaseOutflow => referenceType == 'PURCHASE_TICKET';

  Map<String, dynamic> toJson() => {
        'id': id,
        'folio': folio,
        'direction': direction.code,
        'amount_cents': amountCents,
        'payment_method': paymentMethod.code,
        'category': category,
        'title': title,
        'description': description,
        'reference_type': referenceType,
        'reference_id': referenceId,
        'created_at': createdAt.toIso8601String(),
      };

  factory CashMovementRecord.fromJson(Map<String, dynamic> json) {
    return CashMovementRecord(
      id: json['id'] as String? ?? '',
      folio: json['folio'] as String? ?? 'MOV-001',
      direction: CashMovementDirection.fromCode(json['direction'] as String?),
      amountCents: (json['amount_cents'] as num?)?.toInt() ?? 0,
      paymentMethod:
          CashPaymentMethod.fromCode(json['payment_method'] as String?),
      category: json['category'] as String? ?? 'Gasto Operativo',
      title: json['title'] as String? ?? 'Movimiento de Caja',
      description: json['description'] as String? ?? '',
      referenceType: json['reference_type'] as String?,
      referenceId: json['reference_id'] as String?,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

/// Corte de caja manual diario (`cash_cuts` MVP v1.0).
class CashCutRecord {
  final String id;
  final String folio; // CAJ-YYYYMMDD-####
  final DateTime cutDate;
  final int openingBalanceCents;
  final int totalInflowsCents;
  final int totalOutflowsCents;
  final int expectedBalanceCents;
  final int countedCashCents;
  final int differenceCents;
  final String notes;
  final DateTime createdAt;

  const CashCutRecord({
    required this.id,
    required this.folio,
    required this.cutDate,
    required this.openingBalanceCents,
    required this.totalInflowsCents,
    required this.totalOutflowsCents,
    required this.expectedBalanceCents,
    required this.countedCashCents,
    required this.differenceCents,
    this.notes = '',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'folio': folio,
        'cut_date': cutDate.toIso8601String(),
        'opening_balance_cents': openingBalanceCents,
        'total_inflows_cents': totalInflowsCents,
        'total_outflows_cents': totalOutflowsCents,
        'expected_balance_cents': expectedBalanceCents,
        'counted_cash_cents': countedCashCents,
        'difference_cents': differenceCents,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
      };

  factory CashCutRecord.fromJson(Map<String, dynamic> json) {
    return CashCutRecord(
      id: json['id'] as String? ?? '',
      folio: json['folio'] as String? ?? 'CAJ-20261208-0001',
      cutDate: DateTime.tryParse(json['cut_date'] as String? ?? '') ??
          DateTime.now(),
      openingBalanceCents: (json['opening_balance_cents'] as num?)?.toInt() ?? 0,
      totalInflowsCents: (json['total_inflows_cents'] as num?)?.toInt() ?? 0,
      totalOutflowsCents: (json['total_outflows_cents'] as num?)?.toInt() ?? 0,
      expectedBalanceCents:
          (json['expected_balance_cents'] as num?)?.toInt() ?? 0,
      countedCashCents: (json['counted_cash_cents'] as num?)?.toInt() ?? 0,
      differenceCents: (json['difference_cents'] as num?)?.toInt() ?? 0,
      notes: json['notes'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

/// Fórmulas exactas e invariantes de dominio para Caja Única (`cash_register` & `cash_cuts` MVP v1.0).
class CashRegisterDomain {
  const CashRegisterDomain._();

  /// Fórmula oficial: `saldo_esperado = saldo_inicial + ingresos - egresos`.
  static int computeExpectedBalanceCents({
    required int openingBalanceCents,
    required int totalInflowsCents,
    required int totalOutflowsCents,
  }) {
    return openingBalanceCents + totalInflowsCents - totalOutflowsCents;
  }

  /// Fórmula oficial: `diferencia = efectivo_contado - saldo_esperado`.
  static int computeCutDifferenceCents({
    required int countedCashCents,
    required int expectedBalanceCents,
  }) {
    return countedCashCents - expectedBalanceCents;
  }

  /// Valida que todo movimiento monetario tenga importe estrictamente mayor a 0 (`amount_cents > 0`).
  static bool isValidMovementAmountCents(int amountCents) => amountCents > 0;

  /// Genera folio oficial `CAJ-YYYYMMDD-####`.
  static String generateCutFolio(DateTime date, int sequenceNumber) {
    final yyyy = date.year.toString().padLeft(4, '0');
    final mm = date.month.toString().padLeft(2, '0');
    final dd = date.day.toString().padLeft(2, '0');
    final seq = sequenceNumber.toString().padLeft(4, '0');
    return 'CAJ-$yyyy$mm$dd-$seq';
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:matapp/features/admin/domain/entities/cash_register_models.dart';

void main() {
  group('CashRegisterDomain MVP v1.0 Tests', () {
    test('Calcula saldo esperado y diferencia de arqueo exactamente en centavos', () {
      final expected = CashRegisterDomain.computeExpectedBalanceCents(
        openingBalanceCents: 2000000, // $20,000.00
        totalInflowsCents: 3500000, // +$35,000.00
        totalOutflowsCents: 635000, // -$6,350.00
      );
      expect(expected, 4865000); // $48,650.00

      final exactDiff = CashRegisterDomain.computeCutDifferenceCents(
        countedCashCents: 4865000,
        expectedBalanceCents: expected,
      );
      expect(exactDiff, 0);

      final shortDiff = CashRegisterDomain.computeCutDifferenceCents(
        countedCashCents: 4850050, // $48,500.50
        expectedBalanceCents: expected,
      );
      expect(shortDiff, -14950); // -$149.50
    });

    test('Valida que todo movimiento monetario sea estrictamente mayor a 0', () {
      expect(CashRegisterDomain.isValidMovementAmountCents(0), isFalse);
      expect(CashRegisterDomain.isValidMovementAmountCents(-100), isFalse);
      expect(CashRegisterDomain.isValidMovementAmountCents(1), isTrue);
    });

    test('Genera folio transaccional CAJ-YYYYMMDD-#### correctamente', () {
      final folio = CashRegisterDomain.generateCutFolio(DateTime(2026, 12, 8), 12);
      expect(folio, 'CAJ-20261208-0012');
    });
  });
}

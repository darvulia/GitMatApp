import 'package:flutter_test/flutter_test.dart';
import 'package:matapp/features/delivery/domain/entities/delivery_cutoff.dart';

void main() {
  group('DeliveryCutoffDomain MVP v1.0 Tests', () {
    test('Genera folio transaccional ENT-YYYYMMDD-#### correctamente', () {
      final date = DateTime(2026, 12, 8);
      final folio = DeliveryCutoffDomain.generateFolio(date, 89);
      expect(folio, 'ENT-20261208-0089');
    });

    test('Calcula totales en gramos/centavos exactos (0% merma, sin redondeo comercial)', () {
      final now = DateTime(2026, 12, 8, 10, 15);
      final cutoff = DeliveryCutoffRecord(
        id: 'ent-1',
        folio: 'ENT-20261208-0089',
        destinationName: 'Fundidora Metales del Norte S.A.',
        deliveryDate: now,
        status: DeliveryCutoffStatus.confirmed,
        createdAt: now,
        packages: [
          DeliveryPackageRecord(
            id: 'p1',
            materialId: 'cobre',
            materialName: 'Cobre de 1ra',
            materialSymbol: 'Cu',
            packageType: DeliveryPackageType.bale,
            packageCount: 3,
            netWeightGrams: 1850000, // 1,850 kg
            shrinkagePctBasisPoints: 0,
            referencePricePerKgCents: 17000, // $170.00/kg
            createdAt: now,
          ),
          DeliveryPackageRecord(
            id: 'p2',
            materialId: 'acero',
            materialName: 'Acero Inox 304',
            materialSymbol: 'SS',
            packageType: DeliveryPackageType.cube,
            packageCount: 4,
            netWeightGrams: 95060, // 95.06 kg
            shrinkagePctBasisPoints: 0,
            referencePricePerKgCents: 15000, // $150.00/kg -> $14,259.00 exactos
            createdAt: now,
          ),
        ],
      );

      expect(cutoff.totalNetWeightGrams, 1945060);
      expect(cutoff.totalPackageUnits, 7);
      expect(cutoff.packages[1].estimatedValueCents, 1425900);
      expect(cutoff.totalEstimatedValueCents, 31450000 + 1425900);
    });

    test('Devuelve advertencia no bloqueante cuando entrega genera inventario negativo', () {
      final now = DateTime(2026, 12, 8, 10, 15);
      final warnings = DeliveryCutoffDomain.evaluateInventoryShortages(
        currentStockByMaterialGrams: {'cobre': 500000, 'aluminio': 3000000},
        packages: [
          DeliveryPackageRecord(
            id: 'p1',
            materialId: 'cobre',
            materialName: 'Cobre de 1ra',
            materialSymbol: 'Cu',
            packageType: DeliveryPackageType.sack,
            packageCount: 2,
            netWeightGrams: 800000,
            referencePricePerKgCents: 17000,
            createdAt: now,
          ),
          DeliveryPackageRecord(
            id: 'p2',
            materialId: 'aluminio',
            materialName: 'Aluminio Perfil',
            materialSymbol: 'Al',
            packageType: DeliveryPackageType.drum,
            packageCount: 1,
            netWeightGrams: 1000000,
            referencePricePerKgCents: 5000,
            createdAt: now,
          ),
        ],
      );

      expect(warnings.length, 1);
      expect(warnings.first.materialId, 'cobre');
      expect(warnings.first.currentStockGrams, 500000);
      expect(warnings.first.requestedGrams, 800000);
      expect(warnings.first.resultingBalanceGrams, -300000);
    });
  });
}

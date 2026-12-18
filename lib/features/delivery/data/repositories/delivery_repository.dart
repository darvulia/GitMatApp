import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/utils/uuid_generator.dart';
import '../../domain/entities/delivery_cutoff.dart';

final deliveryRepositoryProvider = Provider<DeliveryRepository>((ref) {
  return DeliveryRepository(ref.watch(databaseProvider));
});

/// Repositorio transaccional de cortes de entrega a fundición y salidas de inventario.
class DeliveryRepository {
  final AppDatabase db;

  DeliveryRepository(this.db);

  Future<List<DeliveryCutoffRecord>> getDeliveryCutoffs() async {
    final cutoffs = await (db.select(db.deliveryCutoffs)
          ..orderBy([(t) => OrderingTerm.desc(t.deliveryDate)]))
        .get();
    final packages = await db.select(db.deliveryPackages).get();

    return cutoffs.map((c) {
      final pkgs = packages
          .where((p) => p.deliveryCutoffId == c.id)
          .map(
            (p) => DeliveryPackageRecord(
              id: p.id,
              materialId: p.materialId,
              materialName: p.materialName,
              materialSymbol: p.materialSymbol,
              classificationLabel: p.classificationLabel,
              packageType: DeliveryPackageType.fromCode(p.packageType),
              packageCount: p.packageCount,
              netWeightGrams: p.netWeightGrams,
              shrinkagePctBasisPoints: p.shrinkagePctBasisPoints,
              referencePricePerKgCents: p.referencePricePerKgCents,
              salePricePerKgCents: p.salePricePerKgCents > 0
                  ? p.salePricePerKgCents
                  : p.referencePricePerKgCents,
              notes: p.notes ?? '',
              createdAt: DateTime.tryParse(p.createdAt) ?? DateTime.now(),
            ),
          )
          .toList();

      return DeliveryCutoffRecord(
        id: c.id,
        folio: c.folio,
        buyerId: c.buyerId,
        buyerName: c.buyerName,
        destinationName: c.destinationName,
        deliveryDate: DateTime.tryParse(c.deliveryDate) ?? DateTime.now(),
        status: DeliveryCutoffStatus.fromCode(c.status),
        notes: c.notes ?? '',
        packages: pkgs,
        createdAt: DateTime.tryParse(c.createdAt) ?? DateTime.now(),
        confirmedAt:
            c.confirmedAt != null ? DateTime.tryParse(c.confirmedAt!) : null,
      );
    }).toList();
  }

  Future<void> saveDeliveryCutoff(DeliveryCutoffRecord record) async {
    await db.transaction(() async {
      final existing = await (db.select(db.deliveryCutoffs)
            ..where((t) => t.id.equals(record.id)))
          .getSingleOrNull();

      if (existing == null) {
        await db.into(db.deliveryCutoffs).insert(
              DeliveryCutoffsCompanion.insert(
                id: record.id,
                folio: record.folio,
                buyerId: Value(record.buyerId),
                buyerName: Value(record.buyerName),
                destinationName: record.destinationName,
                deliveryDate: record.deliveryDate.toIso8601String(),
                status: record.status.code,
                notes: Value(record.notes),
                createdAt: record.createdAt.toIso8601String(),
                confirmedAt: Value(record.confirmedAt?.toIso8601String()),
              ),
            );
      } else {
        await (db.update(db.deliveryCutoffs)
              ..where((t) => t.id.equals(record.id)))
            .write(
          DeliveryCutoffsCompanion(
            buyerId: Value(record.buyerId),
            buyerName: Value(record.buyerName),
            destinationName: Value(record.destinationName),
            deliveryDate: Value(record.deliveryDate.toIso8601String()),
            status: Value(record.status.code),
            notes: Value(record.notes),
            confirmedAt: Value(record.confirmedAt?.toIso8601String()),
          ),
        );
      }

      await (db.delete(db.deliveryPackages)
            ..where((t) => t.deliveryCutoffId.equals(record.id)))
          .go();

      final nowIso = DateTime.now().toIso8601String();
      for (final pkg in record.packages) {
        await db.into(db.deliveryPackages).insert(
              DeliveryPackagesCompanion.insert(
                id: pkg.id,
                deliveryCutoffId: record.id,
                materialId: pkg.materialId,
                materialName: pkg.materialName,
                materialSymbol: pkg.materialSymbol,
                classificationLabel: Value(pkg.classificationLabel),
                packageType: pkg.packageType.code,
                packageCount: Value(pkg.packageCount),
                netWeightGrams: pkg.netWeightGrams,
                shrinkagePctBasisPoints: Value(pkg.shrinkagePctBasisPoints),
                referencePricePerKgCents: Value(pkg.referencePricePerKgCents),
                salePricePerKgCents: Value(pkg.salePricePerKgCents),
                notes: Value(pkg.notes),
                createdAt: pkg.createdAt.toIso8601String(),
              ),
            );

        if (record.status == DeliveryCutoffStatus.confirmed &&
            existing?.status != 'CONFIRMED') {
          await db.into(db.inventoryMovements).insert(
                InventoryMovementsCompanion.insert(
                  id: UuidGenerator.v4(),
                  materialId: pkg.materialId,
                  movementType: 'DELIVERY_OUT',
                  quantityGrams: pkg.netWeightGrams > 0 ? pkg.netWeightGrams : 1,
                  referenceType: 'DELIVERY_CUTOFF',
                  referenceId: record.id,
                  notes: Value(
                    'Entrega ${record.folio} a ${record.destinationName}',
                  ),
                  createdAt: nowIso,
                ),
              );
        }
      }

      if (record.status == DeliveryCutoffStatus.cancelled &&
          existing?.status == 'CONFIRMED') {
        for (final pkg in record.packages) {
          await db.into(db.inventoryMovements).insert(
                InventoryMovementsCompanion.insert(
                  id: UuidGenerator.v4(),
                  materialId: pkg.materialId,
                  movementType: 'CANCELLATION_IN',
                  quantityGrams: pkg.netWeightGrams > 0 ? pkg.netWeightGrams : 1,
                  referenceType: 'DELIVERY_CUTOFF_CANCEL',
                  referenceId: record.id,
                  notes: Value('Reversión por cancelación de ${record.folio}'),
                  createdAt: nowIso,
                ),
              );
        }
      }
    });
  }
}

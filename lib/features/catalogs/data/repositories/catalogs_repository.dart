import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_provider.dart';

final catalogsRepositoryProvider = Provider<CatalogsRepository>((ref) {
  return CatalogsRepository(ref.watch(databaseProvider));
});

/// Repositorio de catálogos maestros (`sellers`, `buyers`, `material_classifications`, `materials`).
class CatalogsRepository {
  final AppDatabase db;

  CatalogsRepository(this.db);

  // ── Vendedores ─────────────────────────────────────────────────────────────

  Stream<List<Seller>> watchSellers() {
    return (db.select(db.sellers)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  Future<List<Seller>> getSellers() {
    return (db.select(db.sellers)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Future<void> upsertSeller({
    required String id,
    required String name,
    String? phone,
    String? notes,
    bool isActive = true,
  }) async {
    final nowIso = DateTime.now().toIso8601String();
    final existing =
        await (db.select(db.sellers)..where((t) => t.id.equals(id)))
            .getSingleOrNull();
    if (existing == null) {
      await db.into(db.sellers).insert(
            SellersCompanion.insert(
              id: id,
              name: name,
              phone: Value(phone),
              notes: Value(notes),
              isActive: Value(isActive),
              createdAt: nowIso,
              updatedAt: nowIso,
            ),
          );
    } else {
      await (db.update(db.sellers)..where((t) => t.id.equals(id))).write(
        SellersCompanion(
          name: Value(name),
          phone: Value(phone),
          notes: Value(notes),
          isActive: Value(isActive),
          updatedAt: Value(nowIso),
        ),
      );
    }
  }

  Future<void> setSellerActive(String id, bool isActive) async {
    await (db.update(db.sellers)..where((t) => t.id.equals(id))).write(
      SellersCompanion(
        isActive: Value(isActive),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  // ── Compradores ────────────────────────────────────────────────────────────

  Stream<List<Buyer>> watchBuyers() {
    return (db.select(db.buyers)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  Future<List<Buyer>> getBuyers() {
    return (db.select(db.buyers)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Future<void> upsertBuyer({
    required String id,
    required String name,
    String? phone,
    String? notes,
    bool isActive = true,
  }) async {
    final nowIso = DateTime.now().toIso8601String();
    final existing =
        await (db.select(db.buyers)..where((t) => t.id.equals(id)))
            .getSingleOrNull();
    if (existing == null) {
      await db.into(db.buyers).insert(
            BuyersCompanion.insert(
              id: id,
              name: name,
              phone: Value(phone),
              notes: Value(notes),
              isActive: Value(isActive),
              createdAt: nowIso,
              updatedAt: nowIso,
            ),
          );
    } else {
      await (db.update(db.buyers)..where((t) => t.id.equals(id))).write(
        BuyersCompanion(
          name: Value(name),
          phone: Value(phone),
          notes: Value(notes),
          isActive: Value(isActive),
          updatedAt: Value(nowIso),
        ),
      );
    }
  }

  Future<void> setBuyerActive(String id, bool isActive) async {
    await (db.update(db.buyers)..where((t) => t.id.equals(id))).write(
      BuyersCompanion(
        isActive: Value(isActive),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  // ── Clasificaciones y Materiales ───────────────────────────────────────────

  Future<List<MaterialClassification>> getMaterialClassifications() {
    return (db.select(db.materialClassifications)
          ..where((t) => t.isActive.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Future<List<CatalogMaterial>> getCatalogMaterials({
    String? classificationId,
    String? query,
  }) async {
    final rows = await (db.select(db.catalogMaterials)
          ..where((t) => t.isActive.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();

    final normalizedQuery = query?.trim().toLowerCase() ?? '';
    return rows.where((m) {
      final matchesClass =
          classificationId == null || m.classificationId == classificationId;
      final matchesQuery = normalizedQuery.isEmpty ||
          m.name.toLowerCase().contains(normalizedQuery) ||
          (m.code?.toLowerCase().contains(normalizedQuery) ?? false);
      return matchesClass && matchesQuery;
    }).toList();
  }
}

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/utils/uuid_generator.dart';

final priceListsRepositoryProvider = Provider<PriceListsRepository>((ref) {
  return PriceListsRepository(ref.watch(databaseProvider));
});

/// DTO de lista de precios con sus renglones por material (`price_lists` + `price_list_items`).
class PriceListAggregate {
  final PriceList list;
  final Map<String, int> pricesPerKgCents;
  final String? clonedFromFolio;

  const PriceListAggregate({
    required this.list,
    required this.pricesPerKgCents,
    this.clonedFromFolio,
  });
}

/// Repositorio de listas de precios con garantía transaccional de única lista predeterminada.
class PriceListsRepository {
  final AppDatabase db;

  PriceListsRepository(this.db);

  Future<List<PriceListAggregate>> getPriceLists() async {
    final lists = await (db.select(db.priceLists)
          ..orderBy([(t) => OrderingTerm.asc(t.folio)]))
        .get();
    final items = await db.select(db.priceListItems).get();

    final folioById = {for (final l in lists) l.id: l.folio};
    return lists.map((list) {
      final listItems = items.where((i) => i.priceListId == list.id);
      return PriceListAggregate(
        list: list,
        clonedFromFolio:
            list.clonedFromId != null ? folioById[list.clonedFromId!] : null,
        pricesPerKgCents: {
          for (final item in listItems) item.materialId: item.pricePerKgCents,
        },
      );
    }).toList();
  }

  Future<int> getActivePriceListsCount() async {
    final active = await (db.select(db.priceLists)
          ..where((t) => t.isActive.equals(true)))
        .get();
    return active.length;
  }

  Future<void> savePriceList({
    required String id,
    required String folio,
    required String name,
    String? description,
    String? clonedFromId,
    required bool isDefault,
    required bool isActive,
    required Map<String, int> pricesPerKgCents,
  }) async {
    await db.transaction(() async {
      final nowIso = DateTime.now().toIso8601String();
      if (isDefault) {
        await db.update(db.priceLists).write(
              const PriceListsCompanion(isDefault: Value(false)),
            );
      }

      var listId = UuidGenerator.isValid(id) ? id : UuidGenerator.v4();
      var existing =
          await (db.select(db.priceLists)..where((t) => t.id.equals(listId)))
              .getSingleOrNull();
      if (existing == null) {
        existing = await (db.select(db.priceLists)
              ..where((t) => t.folio.equals(folio)))
            .getSingleOrNull();
        if (existing != null) {
          listId = existing.id;
        }
      }
      if (existing == null) {
        await db.into(db.priceLists).insert(
              PriceListsCompanion.insert(
                id: listId,
                folio: folio,
                name: name,
                description: Value(description),
                clonedFromId: Value(clonedFromId),
                isDefault: Value(isDefault),
                isActive: Value(isActive),
                createdAt: nowIso,
                updatedAt: nowIso,
              ),
            );
      } else {
        await (db.update(db.priceLists)..where((t) => t.id.equals(listId)))
            .write(
          PriceListsCompanion(
            name: Value(name),
            description: Value(description),
            isDefault: Value(isDefault),
            isActive: Value(isActive),
            updatedAt: Value(nowIso),
          ),
        );
      }

      await (db.delete(db.priceListItems)
            ..where((t) => t.priceListId.equals(listId)))
          .go();

      for (final entry in pricesPerKgCents.entries) {
        await db.into(db.priceListItems).insert(
              PriceListItemsCompanion.insert(
                id: UuidGenerator.v4(),
                priceListId: listId,
                materialId: entry.key,
                pricePerKgCents: entry.value,
                createdAt: nowIso,
                updatedAt: nowIso,
              ),
            );
      }
    });
  }

  Future<void> setDefaultPriceList(String id) async {
    await db.transaction(() async {
      final nowIso = DateTime.now().toIso8601String();
      await db.update(db.priceLists).write(
            const PriceListsCompanion(isDefault: Value(false)),
          );
      await (db.update(db.priceLists)..where((t) => t.id.equals(id))).write(
        PriceListsCompanion(
          isDefault: const Value(true),
          isActive: const Value(true),
          updatedAt: Value(nowIso),
        ),
      );
    });
  }

  Future<void> setPriceListActive(String id, bool isActive) async {
    await (db.update(db.priceLists)..where((t) => t.id.equals(id))).write(
      PriceListsCompanion(
        isActive: Value(isActive),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }
}

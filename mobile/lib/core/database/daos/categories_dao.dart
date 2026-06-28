import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/categories_table.dart';

part 'categories_dao.g.dart';

@DriftAccessor(tables: [CategoriesTable])
class CategoriesDao extends DatabaseAccessor<AppDatabase> with _$CategoriesDaoMixin {
  CategoriesDao(AppDatabase db) : super(db);

  Future<List<CategoriesTableData>> getAllCategories() => select(categoriesTable).get();

  Stream<List<CategoriesTableData>> watchCategories() => select(categoriesTable).watch();

  Future<CategoriesTableData?> getCategoryById(String id) =>
      (select(categoriesTable)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertCategory(CategoriesTableCompanion category) =>
      into(categoriesTable).insert(category);

  Future<bool> updateCategory(CategoriesTableCompanion category) =>
      update(categoriesTable).replace(category);

  Future<int> deleteCategory(String id) =>
      (delete(categoriesTable)..where((t) => t.id.equals(id))).go();

  Future<void> upsertCategories(List<CategoriesTableData> categories) async {
    await batch((batch) {
      batch.insertAll(
        categoriesTable,
        categories,
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  Future<List<CategoriesTableData>> getPendingCategories() =>
      (select(categoriesTable)..where((t) => t.syncStatus.equals('pending'))).get();

  Future<void> clearCache() => delete(categoriesTable).go();
}

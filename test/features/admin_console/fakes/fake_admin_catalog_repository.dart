import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/admin_console/domain/catalog_table_spec.dart';
import 'package:kingdom_platform/features/admin_console/domain/repositories/admin_catalog_repository.dart';

/// A plain, name+sortOrder-only spec — the simplest shape (mirrors
/// `dream_tags`/`event_categories`).
const CatalogTableSpec testPlainSpec = CatalogTableSpec(
  tableKey: 'test-plain',
  table: 'test_plain_table',
  singularLabel: 'Item',
  pluralLabel: 'Items',
  titleColumn: 'name',
  fields: [
    CatalogFieldSpec(column: 'name', label: 'Name', type: CatalogFieldType.text),
    CatalogFieldSpec(column: 'sort_order', label: 'Sort Order', type: CatalogFieldType.sortOrder),
  ],
);

/// A spec exercising every field type, including a foreign key —
/// mirrors `bible_study_lessons`.
const CatalogTableSpec testFullSpec = CatalogTableSpec(
  tableKey: 'test-full',
  table: 'test_full_table',
  singularLabel: 'Lesson',
  pluralLabel: 'Lessons',
  titleColumn: 'title',
  fields: [
    CatalogFieldSpec(
      column: 'course_id',
      label: 'Course',
      type: CatalogFieldType.foreignKey,
      referencedSpec: testPlainSpec,
      foreignKeyLabelColumn: 'name',
    ),
    CatalogFieldSpec(column: 'title', label: 'Title', type: CatalogFieldType.text),
    CatalogFieldSpec(column: 'notes', label: 'Notes (optional)', type: CatalogFieldType.optionalText),
    CatalogFieldSpec(column: 'body', label: 'Body', type: CatalogFieldType.longText),
    CatalogFieldSpec(column: 'is_active', label: 'Active', type: CatalogFieldType.boolean),
    CatalogFieldSpec(column: 'sort_order', label: 'Sort Order', type: CatalogFieldType.sortOrder),
  ],
);

final Map<String, dynamic> testPlainRow = {
  'id': 'p1',
  'name': 'Foundations',
  'sort_order': 0,
};

final Map<String, dynamic> testFullRow = {
  'id': 'f1',
  'course_id': 'p1',
  'title': 'Who Is God?',
  'notes': null,
  'body': 'God is the eternal Creator.',
  'is_active': true,
  'sort_order': 0,
};

/// Hand-written test double — same pattern as
/// `FakeBibleStudyRepository`.
class FakeAdminCatalogRepository implements AdminCatalogRepository {
  FakeAdminCatalogRepository({this.failureToReturn});

  Failure? failureToReturn;
  Map<String, List<Map<String, dynamic>>> rowsByTable = {
    testPlainSpec.table: [testPlainRow],
    testFullSpec.table: [testFullRow],
  };
  ({String table, String? id, Map<String, dynamic> data})? lastSaveArgs;
  ({String table, String id})? lastDeleteArgs;

  @override
  Future<Result<List<Map<String, dynamic>>>> getRows({
    required String table,
    required String orderColumn,
  }) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(rowsByTable[table] ?? []);
  }

  @override
  Future<Result<void>> createRow({
    required String table,
    required Map<String, dynamic> data,
  }) async {
    lastSaveArgs = (table: table, id: null, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> updateRow({
    required String table,
    required String id,
    required Map<String, dynamic> data,
  }) async {
    lastSaveArgs = (table: table, id: id, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteRow({
    required String table,
    required String id,
  }) async {
    lastDeleteArgs = (table: table, id: id);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }
}

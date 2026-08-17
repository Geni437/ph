/// How one field of a catalog row should be edited. Deliberately small —
/// every admin-managed catalog table built across Phases 1–12 needs only
/// these five shapes, confirmed by a live schema check across all eight
/// tables this covers (see `adminCatalogTables` below).
enum CatalogFieldType {
  /// A required single-line string (e.g. `name`/`title`).
  text,

  /// An optional single-line string (e.g. `description`).
  optionalText,

  /// A required multi-line string (e.g. a lesson's `body`).
  longText,

  /// A boolean toggle (e.g. `is_active`).
  boolean,

  /// An integer, edited as a plain number field (e.g. `sort_order`).
  sortOrder,

  /// A required foreign key, edited as a dropdown populated from
  /// another catalog table's own rows via the same generic fetch.
  foreignKey,
}

/// One editable field on a catalog row.
class CatalogFieldSpec {
  const CatalogFieldSpec({
    required this.column,
    required this.label,
    required this.type,
    this.referencedSpec,
    this.foreignKeyLabelColumn,
  }) : assert(
         type != CatalogFieldType.foreignKey ||
             (referencedSpec != null && foreignKeyLabelColumn != null),
         'foreignKey fields must specify referencedSpec and foreignKeyLabelColumn',
       );

  /// The database column this field reads/writes.
  final String column;

  /// The form label shown to the admin.
  final String label;

  final CatalogFieldType type;

  /// For [CatalogFieldType.foreignKey] only: the referenced table's own
  /// spec, referenced directly rather than looked up by name at runtime
  /// — a compile-time reference between two `const` specs, which also
  /// makes the foreign-key field trivially testable with a fixture spec
  /// that isn't in the production `adminCatalogTables` registry at all.
  final CatalogTableSpec? referencedSpec;

  /// For [CatalogFieldType.foreignKey] only: which column of the
  /// referenced table's rows to display as each dropdown option's label.
  final String? foreignKeyLabelColumn;
}

/// Everything the generic `AdminCatalogListScreen`/`AdminCatalogFormScreen`
/// pair needs to manage one table — one config drives both screens for
/// every table in [adminCatalogTables], rather than eight bespoke ones.
class CatalogTableSpec {
  const CatalogTableSpec({
    required this.tableKey,
    required this.table,
    required this.singularLabel,
    required this.pluralLabel,
    required this.fields,
    required this.titleColumn,
    this.orderColumn = 'sort_order',
  });

  /// URL-safe identifier used in admin routes (`/catalog/:tableKey`) —
  /// usually the same as [table], kept distinct in case a future table
  /// ever needs a route-safe alias.
  final String tableKey;

  /// The actual database table name.
  final String table;

  final String singularLabel;
  final String pluralLabel;
  final List<CatalogFieldSpec> fields;

  /// Which column to show as each row's headline in the list screen.
  final String titleColumn;

  final String orderColumn;
}

const CatalogTableSpec sermonCategoriesSpec = CatalogTableSpec(
  tableKey: 'sermon-categories',
  table: 'categories',
  singularLabel: 'Sermon Category',
  pluralLabel: 'Sermon Categories',
  titleColumn: 'name',
  fields: [
    CatalogFieldSpec(column: 'name', label: 'Name', type: CatalogFieldType.text),
    CatalogFieldSpec(column: 'sort_order', label: 'Sort Order', type: CatalogFieldType.sortOrder),
  ],
);

const CatalogTableSpec eventCategoriesSpec = CatalogTableSpec(
  tableKey: 'event-categories',
  table: 'event_categories',
  singularLabel: 'Event Category',
  pluralLabel: 'Event Categories',
  titleColumn: 'name',
  fields: [
    CatalogFieldSpec(column: 'name', label: 'Name', type: CatalogFieldType.text),
    CatalogFieldSpec(column: 'sort_order', label: 'Sort Order', type: CatalogFieldType.sortOrder),
  ],
);

const CatalogTableSpec ministryCategoriesSpec = CatalogTableSpec(
  tableKey: 'ministry-categories',
  table: 'ministry_categories',
  singularLabel: 'Ministry Category',
  pluralLabel: 'Ministry Categories',
  titleColumn: 'name',
  fields: [
    CatalogFieldSpec(column: 'name', label: 'Name', type: CatalogFieldType.text),
    CatalogFieldSpec(column: 'sort_order', label: 'Sort Order', type: CatalogFieldType.sortOrder),
  ],
);

const CatalogTableSpec dreamTagsSpec = CatalogTableSpec(
  tableKey: 'dream-tags',
  table: 'dream_tags',
  singularLabel: 'Dream Tag',
  pluralLabel: 'Dream Tags',
  titleColumn: 'name',
  fields: [
    CatalogFieldSpec(column: 'name', label: 'Name', type: CatalogFieldType.text),
    CatalogFieldSpec(column: 'sort_order', label: 'Sort Order', type: CatalogFieldType.sortOrder),
  ],
);

const CatalogTableSpec growthHabitsSpec = CatalogTableSpec(
  tableKey: 'growth-habits',
  table: 'growth_habits',
  singularLabel: 'Growth Habit',
  pluralLabel: 'Growth Habits',
  titleColumn: 'name',
  fields: [
    CatalogFieldSpec(column: 'name', label: 'Name', type: CatalogFieldType.text),
    CatalogFieldSpec(column: 'description', label: 'Description (optional)', type: CatalogFieldType.optionalText),
    CatalogFieldSpec(column: 'sort_order', label: 'Sort Order', type: CatalogFieldType.sortOrder),
  ],
);

/// Pure lookup/taxonomy tables only — every table with its own dedicated
/// content-authoring screen (Bible Study courses/lessons, Funds & the
/// Giving screen's Funds tab) has been removed from this list as that
/// screen was built, since leaving it here too would just be a
/// confusing second, worse entry point to the same data. What remains
/// here are short admin-managed lists that don't warrant bespoke
/// screens of their own.
const List<CatalogTableSpec> adminCatalogTables = [
  sermonCategoriesSpec,
  eventCategoriesSpec,
  ministryCategoriesSpec,
  dreamTagsSpec,
  growthHabitsSpec,
];

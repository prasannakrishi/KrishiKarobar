import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class Accounts extends Table {
  TextColumn get id =>
      text().named('id').clientDefault(() => const Uuid().v4())();
  TextColumn get mobileNumber => text().named('mobile_number').unique()();
  TextColumn get accountName => text().named('account_name')();
  TextColumn get accountType => text()
      .named('account_type')
      .check(
        CustomExpression("account_type IN ('individual', 'organization')"),
      )();
  TextColumn get address => text().named('address')();
  TextColumn get pinHash => text().named('pin_hash')();
  TextColumn get pinSalt => text().named('pin_salt')();
  DateTimeColumn get createdAt =>
      dateTime().named('created_at').withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().named('updated_at').withDefault(currentDateAndTime)();
  BoolColumn get isDefaultOrganization =>
      boolean().named('is_default_organization').withDefault(Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class AppMeta extends Table {
  TextColumn get metaKey => text().named('meta_key')();
  TextColumn get metaValue => text().named('meta_value')();

  @override
  Set<Column> get primaryKey => {metaKey};
}

class Workspaces extends Table {
  TextColumn get id =>
      text().named('id').clientDefault(() => const Uuid().v4())();
  TextColumn get name => text().named('name')();
  TextColumn get localOwnerId => text()
      .named('local_owner_id')
      .references(Accounts, #id, onDelete: KeyAction.restrict)();
  IntColumn get activityCategories => integer().named('activity_categories')();
  RealColumn get area => real().named('area').nullable()();
  TextColumn get areaUnit => text().named('area_unit').nullable()();
  DateTimeColumn get startDate => dateTime().named('start_date').nullable()();
  TextColumn get notes => text().named('notes').nullable()();
  DateTimeColumn get createdAt =>
      dateTime().named('created_at').withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().named('updated_at').withDefault(currentDateAndTime)();
  IntColumn get version =>
      integer().named('version').withDefault(Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

class Farms extends Table {
  TextColumn get id =>
      text().named('id').clientDefault(() => const Uuid().v4())();
  TextColumn get workspaceId => text()
      .named('workspace_id')
      .references(Workspaces, #id, onDelete: KeyAction.restrict)();
  TextColumn get name => text().named('name')();
  TextColumn get location => text().named('location')();
  TextColumn get description => text().named('description').nullable()();
  DateTimeColumn get createdAt =>
      dateTime().named('created_at').withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().named('updated_at').withDefault(currentDateAndTime)();
  IntColumn get version =>
      integer().named('version').withDefault(Constant(1))();
  DateTimeColumn get deletedAt => dateTime().named('deleted_at').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Lands extends Table {
  TextColumn get id =>
      text().named('id').clientDefault(() => const Uuid().v4())();
  TextColumn get workspaceId => text()
      .named('workspace_id')
      .references(Workspaces, #id, onDelete: KeyAction.restrict)();
  TextColumn get farmId => text()
      .named('farm_id')
      .references(Farms, #id, onDelete: KeyAction.restrict)
      .nullable()();
  TextColumn get name => text().named('name')();
  RealColumn get areaSquareMeters => real().named('area_square_meters')();
  TextColumn get notes => text().named('notes').nullable()();
  DateTimeColumn get createdAt =>
      dateTime().named('created_at').withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().named('updated_at').withDefault(currentDateAndTime)();
  IntColumn get version =>
      integer().named('version').withDefault(Constant(1))();
  DateTimeColumn get deletedAt => dateTime().named('deleted_at').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Plots extends Table {
  TextColumn get id =>
      text().named('id').clientDefault(() => const Uuid().v4())();
  TextColumn get workspaceId => text()
      .named('workspace_id')
      .references(Workspaces, #id, onDelete: KeyAction.restrict)();
  TextColumn get landId => text()
      .named('land_id')
      .references(Lands, #id, onDelete: KeyAction.restrict)
      .nullable()();
  TextColumn get name => text().named('name')();
  RealColumn get areaSquareMeters => real().named('area_square_meters')();
  TextColumn get notes => text().named('notes').nullable()();
  DateTimeColumn get createdAt =>
      dateTime().named('created_at').withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().named('updated_at').withDefault(currentDateAndTime)();
  IntColumn get version =>
      integer().named('version').withDefault(Constant(1))();
  DateTimeColumn get deletedAt => dateTime().named('deleted_at').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

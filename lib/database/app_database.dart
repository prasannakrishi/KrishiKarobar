import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Accounts, AppMeta, Workspaces, Farms, Lands, Plots])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _createSitesTable();
      await _createCropMasterTables();
      await _seedBaseCrops();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from == 1 && to >= 2) await _migrateV1toV2(m);
      if (from < 3 && to >= 3) await _createSitesTable();
      if (from < 4 && to >= 4) {
        await customStatement('ALTER TABLE sites ADD COLUMN farm_number TEXT');
      }
      if (from < 5 && to >= 5) {
        await _createCropMasterTables();
        await _seedBaseCrops();
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await _createCropMasterTables();
      await _seedBaseCrops();
    },
  );

  Future<void> _createSitesTable() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS sites (
        id TEXT NOT NULL PRIMARY KEY,
        workspace_id TEXT NOT NULL REFERENCES workspaces(id) ON DELETE RESTRICT,
        site_code TEXT NOT NULL,
        name TEXT NOT NULL,
        farm_number TEXT,
        farm_types TEXT NOT NULL,
        area REAL NOT NULL CHECK (area > 0),
        area_unit TEXT NOT NULL,
        ownership TEXT NOT NULL CHECK (ownership IN ('Owned', 'Leased', 'Shared')),
        status TEXT NOT NULL DEFAULT 'Active' CHECK (status IN ('Active', 'Inactive', 'Archived')),
        address TEXT,
        latitude REAL,
        longitude REAL,
        notes TEXT,
        cover_photo_path TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER,
        sync_status TEXT NOT NULL DEFAULT 'Pending' CHECK (sync_status IN ('Pending', 'Synced', 'Syncing', 'Conflict')),
        version INTEGER NOT NULL DEFAULT 1,
        UNIQUE(workspace_id, site_code)
      )
    ''');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_sites_workspace_created ON sites(workspace_id, created_at DESC)');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_sites_workspace_name ON sites(workspace_id, name)');
  }

  Future<void> _createCropMasterTables() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS crop_categories (
        id TEXT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL COLLATE NOCASE UNIQUE,
        description TEXT,
        is_system_seed INTEGER NOT NULL DEFAULT 0,
        is_archived INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
    await customStatement('''
      CREATE TABLE IF NOT EXISTS crops (
        id TEXT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL COLLATE NOCASE UNIQUE,
        category_id TEXT NOT NULL REFERENCES crop_categories(id) ON DELETE RESTRICT,
        description TEXT,
        icon_emoji TEXT NOT NULL DEFAULT '🌱',
        image_path TEXT,
        is_system_seed INTEGER NOT NULL DEFAULT 0,
        is_archived INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_crops_category_active ON crops(category_id, is_archived, name)');
  }

  Future<void> _seedBaseCrops() async {
    final seeded = await customSelect(
      'SELECT meta_value FROM app_meta WHERE meta_key = ?',
      variables: [Variable.withString('crop_master_seed_v1')],
    ).getSingleOrNull();
    if (seeded != null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    const categories = <(String, String)>[
      ('cereals', 'Cereals'),
      ('vegetables', 'Vegetables'),
      ('fruits', 'Fruits'),
      ('pulses', 'Pulses'),
      ('oilseeds', 'Oilseeds'),
      ('cash_crops', 'Cash Crops'),
      ('spices', 'Spices'),
      ('flowers', 'Flowers'),
    ];
    for (final category in categories) {
      await customStatement(
        'INSERT OR IGNORE INTO crop_categories (id, name, description, is_system_seed, created_at, updated_at) VALUES (?, ?, ?, 1, ?, ?)',
        [category.$1, category.$2, null, now, now],
      );
    }

    const crops = <(String, String, String, String)>[
      ('Rice (धान)', 'cereals', 'A major staple grain cultivated across Nepal.', '🌾'),
      ('Wheat (गहुँ)', 'cereals', 'A winter cereal grain crop.', '🌾'),
      ('Maize (मकै)', 'cereals', 'A widely grown cereal and feed crop.', '🌽'),
      ('Finger Millet (कोदो)', 'cereals', 'A nutritious millet grown in hill regions.', '🌾'),
      ('Barley (जौ)', 'cereals', 'A cool-season cereal grain.', '🌾'),
      ('Buckwheat (फापर)', 'cereals', 'A short-duration pseudo-cereal crop.', '🌿'),
      ('Foxtail Millet (कागुनो)', 'cereals', 'A traditional small millet crop.', '🌾'),
      ('Tomato (गोलभेँडा)', 'vegetables', 'A popular fruit vegetable crop.', '🍅'),
      ('Potato (आलु)', 'vegetables', 'A major root and tuber crop.', '🥔'),
      ('Cauliflower (काउली)', 'vegetables', 'A cool-season flowering vegetable.', '🥦'),
      ('Cabbage (बन्दा)', 'vegetables', 'A leafy vegetable grown in many seasons.', '🥬'),
      ('Onion (प्याज)', 'vegetables', 'A bulb vegetable and kitchen staple.', '🧅'),
      ('Chilli (खुर्सानी)', 'vegetables', 'A pungent fruit vegetable used as a spice.', '🌶️'),
      ('Brinjal (भण्टा)', 'vegetables', 'A warm-season fruit vegetable.', '🍆'),
      ('Cucumber (काँक्रो)', 'vegetables', 'A refreshing cucurbit vegetable.', '🥒'),
      ('Pumpkin (फर्सी)', 'vegetables', 'A winter squash and cucurbit crop.', '🎃'),
      ('Bitter Gourd (करेला)', 'vegetables', 'A climbing cucurbit vegetable.', '🥒'),
      ('Okra (भिण्डी)', 'vegetables', 'A warm-season pod vegetable.', '🌱'),
      ('Radish (मूला)', 'vegetables', 'A fast-growing root vegetable.', '🥕'),
      ('Carrot (गाजर)', 'vegetables', 'An orange edible root vegetable.', '🥕'),
      ('Spinach (पालुङ्गो)', 'vegetables', 'A nutritious leafy vegetable.', '🥬'),
      ('Bottle Gourd (लौका)', 'vegetables', 'A climbing cucurbit vegetable.', '🥒'),
      ('Mango (आँप)', 'fruits', 'A tropical fruit tree crop.', '🥭'),
      ('Banana (केरा)', 'fruits', 'A tropical fruit crop grown year-round.', '🍌'),
      ('Papaya (मेवा)', 'fruits', 'A fast-growing tropical fruit crop.', '🍈'),
      ('Litchi (लिची)', 'fruits', 'A subtropical fruit tree crop.', '🍒'),
      ('Orange (सुन्तला)', 'fruits', 'A citrus fruit tree crop.', '🍊'),
      ('Lemon (कागती)', 'fruits', 'A citrus fruit used for juice and seasoning.', '🍋'),
      ('Guava (अम्बा)', 'fruits', 'A tropical fruit tree crop.', '🍐'),
      ('Apple (स्याउ)', 'fruits', 'A temperate fruit tree crop.', '🍎'),
      ('Dragon Fruit (ड्रागन फ्रुट)', 'fruits', 'A climbing cactus fruit crop.', '🐉'),
      ('Avocado (एभोकाडो)', 'fruits', 'A subtropical high-value fruit crop.', '🥑'),
      ('Jackfruit (कटहर)', 'fruits', 'A large tropical tree fruit.', '🍈'),
      ('Pomegranate (अनार)', 'fruits', 'A fruit tree crop with edible arils.', '🍎'),
      ('Lentil (मुसुरो)', 'pulses', 'A major winter pulse crop.', '🫘'),
      ('Chickpea (चना)', 'pulses', 'A cool-season pulse and protein crop.', '🫘'),
      ('Pea (केराउ)', 'pulses', 'A cool-season vegetable and pulse crop.', '🫛'),
      ('Soybean (भटमास)', 'pulses', 'An oilseed and protein-rich legume.', '🫘'),
      ('Black Gram (मास)', 'pulses', 'A warm-season pulse crop.', '🫘'),
      ('Mustard (तोरी)', 'oilseeds', 'An important winter oilseed crop.', '🌼'),
      ('Groundnut (बदाम)', 'oilseeds', 'A legume grown for edible oil and nuts.', '🥜'),
      ('Sesame (तिल)', 'oilseeds', 'A warm-season oilseed crop.', '🌱'),
      ('Sugarcane (उखु)', 'cash_crops', 'A tall perennial crop grown for sugar.', '🎋'),
      ('Jute (पटुवा)', 'cash_crops', 'A bast fibre crop.', '🌿'),
      ('Tea (चिया)', 'cash_crops', 'A perennial plantation crop harvested for leaves.', '🍃'),
      ('Ginger (अदुवा)', 'spices', 'A rhizome spice and cash crop.', '🫚'),
      ('Turmeric (बेसार)', 'spices', 'A rhizome crop used as a spice.', '🟠'),
      ('Garlic (लसुन)', 'spices', 'A bulb crop used as a seasoning.', '🧄'),
      ('Marigold ( सयपत्री)', 'flowers', 'A popular ornamental and commercial flower.', '🌼'),
      ('Rose (गुलाब)', 'flowers', 'An ornamental and cut-flower crop.', '🌹'),
      ('Chrysanthemum (गोदावरी)', 'flowers', 'An ornamental flowering crop.', '🌸'),
    ];
    for (final crop in crops) {
      await customStatement(
        'INSERT OR IGNORE INTO crops (id, name, category_id, description, icon_emoji, is_system_seed, created_at, updated_at) VALUES (?, ?, ?, ?, ?, 1, ?, ?)',
        ['base_${crop.$2}_${crops.indexOf(crop) + 1}', crop.$1, crop.$2, crop.$3, crop.$4, now, now],
      );
    }
    await customStatement(
      'INSERT OR REPLACE INTO app_meta (meta_key, meta_value) VALUES (?, ?)',
      ['crop_master_seed_v1', 'completed'],
    );
  }
}

Future<void> _migrateV1toV2(Migrator m) async {
  final database = m.database as AppDatabase;
  final accountsTable = database.accounts;
  await m.addColumn(accountsTable, accountsTable.accountType);
  await m.addColumn(accountsTable, accountsTable.isDefaultOrganization);
  await m.database.customStatement("UPDATE accounts SET account_type = 'individual' WHERE account_type IS NULL");
  await m.database.customStatement('UPDATE accounts SET is_default_organization = 0 WHERE is_default_organization IS NULL');
  await m.database.customStatement('CREATE UNIQUE INDEX IF NOT EXISTS idx_accounts_mobile_number_unique ON accounts(mobile_number)');
  await m.database.customStatement('CREATE UNIQUE INDEX IF NOT EXISTS idx_accounts_is_default_org_unique ON accounts(id) WHERE is_default_organization = 1');
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final env = const String.fromEnvironment('KRISHIKAROBAR_ENV', defaultValue: 'dev');
    final dbName = 'krishikarobar_$env';
    return driftDatabase(
      name: dbName,
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  });
}

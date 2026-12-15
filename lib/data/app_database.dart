import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common/sqflite.dart';

import 'platform_database_factory.dart';

/// Opens (and creates) the SQLite database used by the app.
///
/// The singleton [instance] is used by the app, while tests can create their
/// own instance with a [pathOverride] (for example `inMemoryDatabasePath`).
class AppDatabase {
  AppDatabase({this.pathOverride});

  static final AppDatabase instance = AppDatabase();

  static const String _fileName = 'product_ledger.db';
  static const int _schemaVersion = 1;

  /// When set, this path is used instead of the platform database folder.
  final String? pathOverride;

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) return existing;
    final opened = await _open();
    _database = opened;
    return opened;
  }

  Future<Database> _open() async {
    _configureFactory();
    final path = await _resolvePath();
    return openDatabase(
      path,
      version: _schemaVersion,
      onCreate: _createSchema,
    );
  }

  Future<String> _resolvePath() async {
    if (pathOverride != null) return pathOverride!;

    // On the web the factory stores each database in IndexedDB under the
    // given name, so no directory is needed.
    if (kIsWeb) return _fileName;

    final isDesktop =
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS;

    if (isDesktop) {
      final directory = await getApplicationSupportDirectory();
      await directory.create(recursive: true);
      return p.join(directory.path, _fileName);
    }

    return p.join(await getDatabasesPath(), _fileName);
  }

  void _configureFactory() {
    // Returns null on Android/iOS/macOS where the sqflite plugin has already
    // registered its factory.
    final factory = platformDatabaseFactory();
    if (factory != null) {
      databaseFactory = factory;
    }
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        company TEXT NOT NULL,
        buy_price REAL NOT NULL DEFAULT 0,
        sell_price REAL NOT NULL DEFAULT 0,
        quantity INTEGER NOT NULL DEFAULT 1,
        sold_quantity INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_products_name ON products(name COLLATE NOCASE)',
    );
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    await db?.close();
  }
}

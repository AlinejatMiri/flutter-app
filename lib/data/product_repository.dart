import 'package:sqflite/sqflite.dart';

import '../models/ledger_totals.dart';
import '../models/product.dart';
import 'app_database.dart';

/// Reads and writes products, and calculates the dashboard totals.
class ProductRepository {
  ProductRepository({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<Database> get _db => _database.database;

  Future<List<Product>> fetchAll() async {
    final db = await _db;
    final rows = await db.query('products', orderBy: 'created_at DESC, id DESC');
    return rows.map(Product.fromMap).toList();
  }

  Future<Product?> fetchById(int id) async {
    final db = await _db;
    final rows = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Product.fromMap(rows.first);
  }

  Future<int> insert(Product product) async {
    final db = await _db;
    final now = DateTime.now().toIso8601String();
    return db.insert('products', {
      ...product.toMap(),
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<void> update(Product product) async {
    final id = product.id;
    if (id == null) {
      throw ArgumentError('Cannot update a product without an id.');
    }
    final db = await _db;
    await db.update(
      'products',
      {
        ...product.toMap(),
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> delete(int id) async {
    final db = await _db;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<LedgerTotals> fetchTotals() async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT
        COALESCE(SUM(buy_price * quantity), 0) AS total_bought,
        COALESCE(SUM(sell_price * sold_quantity), 0) AS total_sold,
        COALESCE(SUM((sell_price - buy_price) * sold_quantity), 0) AS total_profit,
        COALESCE(SUM(quantity), 0) AS total_units,
        COALESCE(SUM(sold_quantity), 0) AS total_sold_units,
        COALESCE(SUM(quantity - sold_quantity), 0) AS total_remaining_units,
        COALESCE(SUM(buy_price * (quantity - sold_quantity)), 0) AS total_stock_value
      FROM products
    ''');

    if (rows.isEmpty) return LedgerTotals.empty;

    final row = rows.first;
    return LedgerTotals(
      totalBought: _asDouble(row['total_bought']),
      totalSold: _asDouble(row['total_sold']),
      totalProfit: _asDouble(row['total_profit']),
      totalUnits: _asInt(row['total_units']),
      totalSoldUnits: _asInt(row['total_sold_units']),
      totalRemainingUnits: _asInt(row['total_remaining_units']),
      totalStockValue: _asDouble(row['total_stock_value']),
    );
  }

  static double _asDouble(Object? value) =>
      value is num ? value.toDouble() : 0;

  static int _asInt(Object? value) => value is num ? value.toInt() : 0;
}

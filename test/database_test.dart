import 'package:flutter_test/flutter_test.dart';
import 'package:pro1/data/app_database.dart';
import 'package:pro1/data/product_repository.dart';
import 'package:pro1/models/product.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late AppDatabase database;
  late ProductRepository repository;

  setUp(() {
    database = AppDatabase(pathOverride: inMemoryDatabasePath);
    repository = ProductRepository(database: database);
  });

  tearDown(() async {
    await database.close();
  });

  test('stores products and calculates the ledger totals', () async {
    await repository.insert(
      const Product(
        name: 'Mouse',
        company: 'Logitech',
        buyPrice: 10,
        sellPrice: 25,
        quantity: 10,
        soldQuantity: 4,
      ),
    );
    await repository.insert(
      const Product(
        name: 'Keyboard',
        company: 'Logitech',
        buyPrice: 20,
        sellPrice: 35,
        quantity: 5,
        soldQuantity: 5,
      ),
    );

    final products = await repository.fetchAll();
    expect(products, hasLength(2));
    expect(products.map((p) => p.name), containsAll(['Mouse', 'Keyboard']));

    final totals = await repository.fetchTotals();
    // Bought: 10 * 10 + 20 * 5 = 200
    expect(totals.totalBought, 200);
    // Sold: 25 * 4 + 35 * 5 = 275
    expect(totals.totalSold, 275);
    // Profit: (25 - 10) * 4 + (35 - 20) * 5 = 135
    expect(totals.totalProfit, 135);
    expect(totals.totalUnits, 15);
    expect(totals.totalSoldUnits, 9);
    expect(totals.totalRemainingUnits, 6);
    // Stock value: 10 * 6 + 20 * 0 = 60
    expect(totals.totalStockValue, 60);
  });

  test('updates a product and deletes it', () async {
    final id = await repository.insert(
      const Product(
        name: 'Cable',
        company: 'Generic',
        buyPrice: 2,
        sellPrice: 5,
        quantity: 8,
      ),
    );

    final inserted = await repository.fetchById(id);
    expect(inserted, isNotNull);
    expect(inserted!.soldQuantity, 0);

    await repository.update(inserted.copyWith(soldQuantity: 3));

    final updated = await repository.fetchById(id);
    expect(updated!.soldQuantity, 3);
    expect(updated.remaining, 5);

    await repository.delete(id);
    expect(await repository.fetchById(id), isNull);

    final totals = await repository.fetchTotals();
    expect(totals.totalBought, 0);
    expect(totals.totalSold, 0);
  });

  test('totals are zero when the table is empty', () async {
    final totals = await repository.fetchTotals();

    expect(totals.totalBought, 0);
    expect(totals.totalSold, 0);
    expect(totals.totalProfit, 0);
    expect(totals.totalRemainingUnits, 0);
  });
}

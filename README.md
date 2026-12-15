# Product Ledger

A Flutter app for keeping a simple product ledger. Record each product's name,
company, buy price, sell price and stock, then let the app calculate the money
bought, sold, still in stock, and the profit made.

## Features

- Add, edit and delete products (name, company, buy price, sell price,
  quantity bought and quantity sold).
- Dashboard totals:
  - **Total bought** – cost of every unit purchased
  - **Total sold** – revenue from every unit sold
  - **Profit** – revenue minus the cost of the sold units
  - **Stock value** – cost of the units still in stock
- Record a sale from a product's menu, with stock validation.
- Search by product or company and filter by **All / In stock / Sold out**.
- Live summary while adding or editing a product.
- Data is stored locally in a SQLite database, so it survives app restarts.
- Light and dark themes.

## How the totals are calculated

| Number       | Formula                                        |
| ------------ | ---------------------------------------------- |
| Total bought | `SUM(buy_price × quantity)`                    |
| Total sold   | `SUM(sell_price × sold_quantity)`              |
| Profit       | `SUM((sell_price − buy_price) × sold_quantity)`|
| Stock value  | `SUM(buy_price × (quantity − sold_quantity))`  |

## Project structure

```
lib/
├── main.dart                     App entry point and theme
├── data/
│   ├── app_database.dart         Opens/creates the SQLite database
│   ├── product_repository.dart   CRUD + totals queries
│   └── platform_database_factory*.dart  Platform-specific SQLite setup
├── models/
│   ├── product.dart              Product model and per-product totals
│   └── ledger_totals.dart        Dashboard totals model
├── screens/
│   ├── home_screen.dart          Dashboard, search, list, sale dialog
│   └── product_form_screen.dart  Add/edit form with validation
├── utils/formatters.dart         Currency, number and unit formatting
└── widgets/
    ├── product_card.dart         List row for one product
    └── summary_card.dart         Dashboard tile
```

## Database

- Android/iOS/macOS: SQLite through the `sqflite` plugin.
- Windows/Linux: SQLite through `sqflite_common_ffi`.
  The file lives in the application support directory as
  `product_ledger.db`.
- Web: SQLite compiled to WebAssembly (`sqflite_common_ffi_web`), stored in
  the browser's IndexedDB. The required `web/sqlite3.wasm` and
  `web/sqflite_sw.js` files are included. If the `sqlite3` package is
  upgraded, regenerate them with:

  ```sh
  dart run sqflite_common_ffi_web:setup
  ```

The `products` table is created on first run:

```sql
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
);
```

## Run it

```sh
flutter pub get
flutter run
```

To run on a specific platform:

```sh
flutter run -d chrome     # web
flutter run -d windows    # Windows (requires the Visual Studio toolchain)
flutter run -d android    # Android device or emulator
```

The currency symbol is defined once in `lib/utils/formatters.dart` and can be
changed there.

## Tests

```sh
flutter test
```

The tests cover the product math, an in-memory SQLite round trip (insert,
update, delete and the aggregate totals query), and the summary card widget.

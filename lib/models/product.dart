/// A single product in the ledger.
///
/// [quantity] is how many units were bought and [soldQuantity] is how many of
/// those units have already been sold. Prices are stored per unit.
class Product {
  const Product({
    this.id,
    required this.name,
    required this.company,
    required this.buyPrice,
    required this.sellPrice,
    this.quantity = 1,
    this.soldQuantity = 0,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String name;
  final String company;
  final double buyPrice;
  final double sellPrice;
  final int quantity;
  final int soldQuantity;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Total amount paid for every unit that was bought.
  double get buyTotal => buyPrice * quantity;

  /// Total amount earned from the units that were sold.
  double get soldTotal => sellPrice * soldQuantity;

  /// Profit (or loss) made from the units that were sold.
  double get profit => (sellPrice - buyPrice) * soldQuantity;

  /// Units still in stock.
  int get remaining => quantity - soldQuantity;

  bool get isSoldOut => remaining <= 0;

  Product copyWith({
    int? id,
    String? name,
    String? company,
    double? buyPrice,
    double? sellPrice,
    int? quantity,
    int? soldQuantity,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      company: company ?? this.company,
      buyPrice: buyPrice ?? this.buyPrice,
      sellPrice: sellPrice ?? this.sellPrice,
      quantity: quantity ?? this.quantity,
      soldQuantity: soldQuantity ?? this.soldQuantity,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory Product.fromMap(Map<String, Object?> map) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      company: map['company'] as String? ?? '',
      buyPrice: (map['buy_price'] as num?)?.toDouble() ?? 0,
      sellPrice: (map['sell_price'] as num?)?.toDouble() ?? 0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      soldQuantity: (map['sold_quantity'] as num?)?.toInt() ?? 0,
      createdAt: _parseDate(map['created_at']),
      updatedAt: _parseDate(map['updated_at']),
    );
  }

  /// Columns written to the database. The id is intentionally left out so the
  /// same map can be used for inserts and updates.
  Map<String, Object?> toMap() {
    return {
      'name': name.trim(),
      'company': company.trim(),
      'buy_price': buyPrice,
      'sell_price': sellPrice,
      'quantity': quantity,
      'sold_quantity': soldQuantity,
    };
  }

  static DateTime? _parseDate(Object? value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}

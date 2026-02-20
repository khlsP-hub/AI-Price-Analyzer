class PriceModel {
  final int? id;
  final double price;
  final DateTime date;

  PriceModel({
    this.id,
    required this.price,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'price': price,
      'date': date.toIso8601String(),
    };
  }

  factory PriceModel.fromMap(Map<String, dynamic> map) {
    return PriceModel(
      id: map['id'],
      price: map['price'],
      date: DateTime.parse(map['date']),
    );
  }
}

class Product {
  final String? id; 
  final String productName;
  final int productCode;
  final String img;
  final int qty;
  final num unitPrice;
  final num totalPrice;

  Product({
    this.id,
    required this.productName,
    required this.productCode,
    required this.img,
    required this.qty,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    num _num(dynamic v) =>
        v is num ? v : num.tryParse(v?.toString() ?? '') ?? 0;
    int _int(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    return Product(
      id: (json['_id'] ?? json['id'])?.toString(),
      productName: json['ProductName']?.toString() ?? '',
      productCode: _int(json['ProductCode']),
      img: json['Img']?.toString() ?? '',
      qty: _int(json['Qty']),
      unitPrice: _num(json['UnitPrice']),
      totalPrice: _num(json['TotalPrice']),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'ProductName': productName,
      'ProductCode': productCode,
      'Img': img,
      'Qty': qty,
      'UnitPrice': unitPrice,
      'TotalPrice': totalPrice,
    };
  }

  Product copyWith({
    String? id,
    String? productName,
    int? productCode,
    String? img,
    int? qty,
    num? unitPrice,
    num? totalPrice,
  }) {
    return Product(
      id: id ?? this.id,
      productName: productName ?? this.productName,
      productCode: productCode ?? this.productCode,
      img: img ?? this.img,
      qty: qty ?? this.qty,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
    );
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() {
    return message;
  }
}
class ApiService {
  final String baseUrl =
      'https://crud-api-ostad-live.onrender.com/api/v1';
  Future<List<Product>> getAll() async {
    final response = await http.get(
      Uri.parse('$baseUrl/ReadProduct'),
    );

    if (response.statusCode != 200) {
      throw ApiException(
        'Failed to load products',
      );
    }

    final data = jsonDecode(response.body);

    if (data['status'] != 'success') {
      throw ApiException(
        'Failed to load products',
      );
    }

    final List products = data['data'];

    return products
        .map(
          (product) => Product.fromJson(product),
        )
        .toList();
  }
  Future<void> create(Product product) async {
    final response = await http.post(
      Uri.parse('$baseUrl/CreateProduct'),

      headers: {
        'Content-Type': 'application/json',
      },

      body: jsonEncode({
        'ProductName': product.productName,
        'ProductCode': product.productCode,
        'Img': product.img,
        'Qty': product.qty,
        'UnitPrice': product.unitPrice,
        'TotalPrice': product.totalPrice,
      }),
    );

    final data = jsonDecode(response.body);

    if (data['status'] != 'success') {
      throw ApiException(
        'Failed to create product',
      );
    }
  }
  Future<void> update(Product product) async {
    if (product.id == null) {
      throw ApiException(
        'Product ID is missing',
      );
    }

    final response = await http.post(
      Uri.parse(
        '$baseUrl/UpdateProduct/${product.id}',
      ),

      headers: {
        'Content-Type': 'application/json',
      },

      body: jsonEncode({
        'ProductName': product.productName,
        'ProductCode': product.productCode,
        'Img': product.img,
        'Qty': product.qty,
        'UnitPrice': product.unitPrice,
        'TotalPrice': product.totalPrice,
      }),
    );

    final data = jsonDecode(response.body);

    if (data['status'] != 'success') {
      throw ApiException(
        'Failed to update product',
      );
    }
  }
  Future<void> delete(String id) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/DeleteProduct/$id',
      ),
    );

    final data = jsonDecode(response.body);

    if (data['status'] != 'success') {
      throw ApiException(
        'Failed to delete product',
      );
    }
  }
}
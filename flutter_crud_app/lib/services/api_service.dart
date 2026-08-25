import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  static const String baseUrl = 'https://crud-api-ostad-live.onrender.com/api/v1';
  static const Duration timeout = Duration(seconds: 20); 
  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Map<String, String> get _headers => {
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      };

  List<dynamic> _extractList(dynamic decoded) {
    if (decoded is List) return decoded;
    if (decoded is Map) {
      for (final key in ['data', 'Data', 'products', 'Products', 'result', 'results']) {
        if (decoded[key] is List) return decoded[key];
      }
    }
    throw ApiException('Unexpected response format from server.');
  }

  Map<String, dynamic> _extractObject(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      for (final key in ['data', 'Data', 'product', 'Product', 'result']) {
        if (decoded[key] is Map<String, dynamic>) return decoded[key];
      }
     
      return decoded;
    }
    throw ApiException('Unexpected response format from server.');
  }

  Future<List<Product>> getAll() async {
    try {
      final response =
          await http.get(_uri('/ReadProduct'), headers: _headers).timeout(timeout);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final list = _extractList(decoded);
        return list.map((e) => Product.fromJson(e)).toList();
      }
      throw ApiException(
        'Failed to load products (status ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    } on TimeoutException {
      throw ApiException('Request timed out. The server may be waking up — please try again.');
    } on http.ClientException {
      throw ApiException('Network error. Please try again.');
    } on FormatException {
      throw ApiException('Received an invalid response from the server.');
    }
  }

  Future<Product> getById(String id) async {
    try {
      final response = await http
          .get(_uri('/ReadProductById/$id'), headers: _headers)
          .timeout(timeout);

      if (response.statusCode == 200) {
        return Product.fromJson(_extractObject(jsonDecode(response.body)));
      }
      throw ApiException(
        'Failed to load product (status ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    } on TimeoutException {
      throw ApiException('Request timed out. Please try again.');
    } on http.ClientException {
      throw ApiException('Network error. Please try again.');
    }
  }
  Future<Product> create(Product product) async {
    try {
      final response = await http
          .post(_uri('/CreateProduct'),
              headers: _headers, body: jsonEncode(product.toJson()))
          .timeout(timeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);
    
        try {
          return Product.fromJson(_extractObject(decoded));
        } catch (_) {
          return product;
        }
      }
      throw ApiException(
        'Failed to create product (status ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    } on TimeoutException {
      throw ApiException('Request timed out. The server may be waking up — please try again.');
    } on http.ClientException {
      throw ApiException('Network error. Please try again.');
    }
  }
  Future<Product> update(Product product) async {
    if (product.id == null) {
      throw ApiException('Cannot update a product without an id.');
    }
    try {
      final response = await http
          .post(_uri('/UpdateProduct/${product.id}'),
              headers: _headers, body: jsonEncode(product.toJson()))
          .timeout(timeout);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        try {
          return Product.fromJson(_extractObject(decoded));
        } catch (_) {
          return product;
        }
      }
      throw ApiException(
        'Failed to update product (status ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    } on TimeoutException {
      throw ApiException('Request timed out. Please try again.');
    } on http.ClientException {
      throw ApiException('Network error. Please try again.');
    }
  }

  Future<void> delete(String id) async {
    try {
      final response =
          await http.get(_uri('/DeleteProduct/$id'), headers: _headers).timeout(timeout);

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ApiException(
          'Failed to delete product (status ${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }
    } on TimeoutException {
      throw ApiException('Request timed out. Please try again.');
    } on http.ClientException {
      throw ApiException('Network error. Please try again.');
    }
  }
}

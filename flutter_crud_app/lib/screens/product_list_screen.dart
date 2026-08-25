import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import '../widgets/product_card.dart';
import 'product_form_screen.dart';

enum _LoadState { loading, loaded, error }
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});
  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}
class _ProductListScreenState extends State<ProductListScreen> {
  final ApiService _api = ApiService();
  List<Product> _products = [];
  _LoadState _state = _LoadState.loading;
  String _errorMessage = '';
  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }
  Future<void> _fetchProducts() async {
    setState(() {
      _state = _LoadState.loading;
    });
    try {
      final products = await _api.getAll();
      setState(() {
        _products = products;
        _state = _LoadState.loaded;
      });

    } on ApiException catch (e) {
      setState(() {
        _errorMessage = e.message;
        _state = _LoadState.error;
      });
    } catch (e) {
      setState(() {
        _errorMessage =
            'Something went wrong. Please try again.';
        _state = _LoadState.error;
      });
    }
  }
  Future<void> _goToForm({Product? product}) async {

    final didChange = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(
          existingProduct: product,
        ),
      ),
    );
    if (didChange == true) {

      _showSnack(
        product == null
            ? 'Product created'
            : 'Product updated',
      );
      _fetchProducts();
    }
  }
  Future<void> _confirmDelete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text(
          'This will permanently delete "${product.productName}".',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop(false);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop(true);
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.redAccent,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || product.id == null) {
      return;
    }
    final removedIndex = _products.indexWhere((p) => p.id == product.id);
    final removedProduct = _products[removedIndex];
    setState(() {_products.removeAt(removedIndex);
    });
    try {
      await _api.delete(product.id!);
      _showSnack('Product deleted');
    } on ApiException catch (e) {
      setState(() {
        _products.insert(
          removedIndex,
          removedProduct,
        );
      });
      _showSnack(
        e.message,
        isError: true,
      );
    } catch (e) {

      setState(() {
        _products.insert(
          removedIndex,
          removedProduct,
        );
      });
      _showSnack(
        'Failed to delete product',
        isError: true,
      );
    }
  }
  void _showSnack(
    String message, {
    bool isError = false,
  }) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? Colors.redAccent : null,

        behavior:
            SnackBarBehavior.floating,
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),

            tooltip: 'Refresh',

            onPressed:
                _state == _LoadState.loading
                    ? null
                    : _fetchProducts,
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton:FloatingActionButton.extended(
        onPressed: () => _goToForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),
    );
  }
  Widget _buildBody() {
    switch (_state) {
      case _LoadState.loading:

        return const Center(
          child: CircularProgressIndicator(),
        );
      case _LoadState.error:
        return Center(
          child: Padding(
            padding:
                const EdgeInsets.all(24),
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              children: [
                const Icon(   Icons.wifi_off_rounded,  size: 48,
                  color: Colors.grey,
                ),

                const SizedBox(height: 12),

                Text(
                  _errorMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 16),

                ElevatedButton.icon(

                  onPressed: _fetchProducts,

                  icon: const Icon(
                    Icons.refresh,
                  ),

                  label: const Text(
                    'Try Again',
                  ),
                ),
              ],
            ),
          ),
        );
      case _LoadState.loaded:
        if (_products.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              children: [
                const Icon(
                  Icons.inventory_2_outlined,
                  size: 48,
                  color: Colors.grey,
                ),
                const SizedBox(height: 12),
                const Text(
                  'No products yet',
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _goToForm(),
                  icon: const Icon(
                    Icons.add,
                  ),
                  label: const Text(
                    'Add the first one',
                  ),
                ),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: _fetchProducts,
          child: ListView.builder(
            padding:
                const EdgeInsets.only(
              top: 8,
              bottom: 88,
            ),
            itemCount: _products.length,
            itemBuilder:
                (context, index) {
              final product =
                  _products[index];
              return ProductCard(
                product: product,
                onEdit: () =>
                    _goToForm(
                  product: product,
                ),
                onDelete: () =>
                    _confirmDelete(
                  product,
                ),
              );
            },
          ),
        );
    }
  }
}
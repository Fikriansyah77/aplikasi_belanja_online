import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/database_service.dart';

class ProductProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();

  List<Product> _products = [];
  bool _isLoading = false;
  String _errorMessage = '';
  String _searchQuery = '';
  String _selectedCategory = 'Semua';

  // Getters
  List<Product> get products => _filteredProducts;
  List<Product> get allProducts => _products;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  // Get filtered products
  List<Product> get _filteredProducts {
    List<Product> filtered = _products;

    // Filter by category
    if (_selectedCategory != 'Semua') {
      filtered =
          filtered.where((p) => p.category == _selectedCategory).toList();
    }

    // Filter by search
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((p) {
        return p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            p.category.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    return filtered;
  }

  // Get categories
  List<String> get categories {
    Set<String> cats = {'Semua'};
    for (var product in _products) {
      cats.add(product.category);
    }
    return cats.toList();
  }

  // Load products (real-time dari Firebase)
  void loadProducts() {
    _databaseService.getProducts().listen((products) {
      _products = products;
      notifyListeners();
    });
  }

  // Search
  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Filter by category
  void filterByCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // Clear filters
  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = 'Semua';
    notifyListeners();
  }

  // Add product (admin only)
  Future<bool> addProduct(Product product) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      await _databaseService.addProduct(product);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal menambah produk: $e';
      notifyListeners();
      return false;
    }
  }

  // Update product (admin only)
  Future<bool> updateProduct(Product product) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      await _databaseService.updateProduct(product);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal mengupdate produk: $e';
      notifyListeners();
      return false;
    }
  }

  // Delete product (admin only)
  Future<bool> deleteProduct(String productId) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      await _databaseService.deleteProduct(productId);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal menghapus produk: $e';
      notifyListeners();
      return false;
    }
  }

  // Update stock
  Future<void> updateStock(String productId, int newStock) async {
    await _databaseService.updateStock(productId, newStock);
  }

  // Get product by id
  Product? getProductById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }
}

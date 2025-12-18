import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../models/transaction.dart' as trans;
import '../services/calculation_service.dart';
import '../services/database_service.dart';

class CartProvider extends ChangeNotifier {
  final CalculationService _calculationService = CalculationService();
  final DatabaseService _databaseService = DatabaseService();

  List<CartItem> _items = [];
  double _discountPercent = 0;
  double _taxPercent = 11; // PPN 11%
  bool _isLoading = false;

  // Getters
  List<CartItem> get items => _items;
  int get itemCount => _items.length;
  int get totalItemsQuantity =>
      _items.fold(0, (sum, item) => sum + item.quantity);
  bool get isLoading => _isLoading;
  double get discountPercent => _discountPercent;
  double get taxPercent => _taxPercent;

  // Calculations
  double get subtotal => _calculationService.calculateSubtotal(_items);
  double get discount =>
      _calculationService.calculateDiscount(subtotal, _discountPercent);
  double get tax => _calculationService.calculateTax(subtotal, _taxPercent);
  double get total =>
      _calculationService.calculateTotal(subtotal, discount, tax);

  // Format currency
  String formatCurrency(double amount) {
    return _calculationService.formatCurrency(amount);
  }

  // Add to cart
  void addToCart(Product product) {
    // Cek apakah produk sudah ada di cart
    int existingIndex =
        _items.indexWhere((item) => item.product.id == product.id);

    if (existingIndex != -1) {
      // Jika sudah ada, tambah quantity
      if (_items[existingIndex].quantity < product.stock) {
        _items[existingIndex].increment();
      }
    } else {
      // Jika belum ada, tambah item baru
      if (product.stock > 0) {
        _items.add(CartItem(product: product, quantity: 1));
      }
    }
    notifyListeners();
  }

  // Remove from cart
  void removeFromCart(String productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  // Update quantity
  void updateQuantity(String productId, int quantity) {
    int index = _items.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      if (quantity > 0 && quantity <= _items[index].product.stock) {
        _items[index].quantity = quantity;
      } else if (quantity <= 0) {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  // Increment quantity
  void incrementQuantity(String productId) {
    int index = _items.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      if (_items[index].quantity < _items[index].product.stock) {
        _items[index].increment();
        notifyListeners();
      }
    }
  }

  // Decrement quantity
  void decrementQuantity(String productId) {
    int index = _items.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      _items[index].decrement();
      notifyListeners();
    }
  }

  // Set discount
  void setDiscount(double percent) {
    _discountPercent = percent;
    notifyListeners();
  }

  // Calculate change
  double calculateChange(double paid) {
    return _calculationService.calculateChange(paid, total);
  }

  // Checkout
  Future<bool> checkout({
    required String userId,
    required String userName,
    required double paid,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Validasi pembayaran
      if (!_calculationService.isPaymentValid(paid, total)) {
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Buat transaction items
      List<trans.TransactionItem> transItems = _items.map((item) {
        return trans.TransactionItem(
          productId: item.product.id,
          productName: item.product.name,
          price: item.product.price,
          quantity: item.quantity,
          total: item.totalPrice,
        );
      }).toList();

      // Buat transaction
      trans.Transaction transaction = trans.Transaction(
        id: '',
        userId: userId,
        userName: userName,
        items: transItems,
        subtotal: subtotal,
        discount: discount,
        tax: tax,
        total: total,
        paid: paid,
        change: calculateChange(paid),
        createdAt: DateTime.now(),
      );

      // Simpan ke database
      await _databaseService.addTransaction(transaction);

      // Update stock produk
      for (var item in _items) {
        int newStock = item.product.stock - item.quantity;
        await _databaseService.updateStock(item.product.id, newStock);
      }

      // Clear cart
      clearCart();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      print('Error checkout: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Clear cart
  void clearCart() {
    _items.clear();
    _discountPercent = 0;
    notifyListeners();
  }

  // Check if product in cart
  bool isInCart(String productId) {
    return _items.any((item) => item.product.id == productId);
  }

  // Get quantity of product in cart
  int getProductQuantity(String productId) {
    try {
      return _items.firstWhere((item) => item.product.id == productId).quantity;
    } catch (e) {
      return 0;
    }
  }
}

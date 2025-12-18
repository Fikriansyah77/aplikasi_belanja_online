import 'product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  // Hitung total harga per item
  double get totalPrice => product.price * quantity;

  // Increment quantity
  void increment() {
    quantity++;
  }

  // Decrement quantity
  void decrement() {
    if (quantity > 1) {
      quantity--;
    }
  }
}

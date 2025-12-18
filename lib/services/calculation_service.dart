import 'package:intl/intl.dart';
import '../models/cart_item.dart';

class CalculationService {
  double calculateSubtotal(List<CartItem> items) {
    return items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  double calculateDiscount(double subtotal, double percent) {
    return subtotal * (percent / 100);
  }

  double calculateTax(double subtotal, double percent) {
    return subtotal * (percent / 100);
  }

  double calculateTotal(double subtotal, double discount, double tax) {
    return subtotal - discount + tax;
  }

  String formatCurrency(double amount) {
    final NumberFormat f = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp');
    return f.format(amount);
  }

  String formatDate(DateTime date) {
    final DateFormat df = DateFormat('dd MMM yyyy, HH:mm');
    return df.format(date);
  }

  double calculateChange(double paid, double total) {
    return paid - total;
  }

  bool isPaymentValid(double paid, double total) {
    return paid >= total;
  }
}

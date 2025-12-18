import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../models/transaction.dart' as trans;

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Product>> getProducts() {
    return _db.collection('products').snapshots().map((snap) {
      return snap.docs.map((d) => Product.fromMap(d.data(), d.id)).toList();
    });
  }

  Future<void> addProduct(Product product) async {
    await _db.collection('products').add(product.toMap());
  }

  Future<void> updateProduct(Product product) async {
    await _db.collection('products').doc(product.id).set(product.toMap());
  }

  Future<void> deleteProduct(String productId) async {
    await _db.collection('products').doc(productId).delete();
  }

  Future<void> updateStock(String productId, int newStock) async {
    await _db.collection('products').doc(productId).update({'stock': newStock});
  }

  Future<void> addTransaction(trans.Transaction transaction) async {
    await _db.collection('transactions').add(transaction.toMap());
  }

  Stream<List<trans.Transaction>> getAllTransactions() {
    return _db
        .collection('transactions')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
      return snap.docs.map((d) {
        final data = Map<String, dynamic>.from(d.data());
        return trans.Transaction.fromMap(data, d.id);
      }).toList();
    });
  }

  Stream<List<trans.Transaction>> getUserTransactions(String userId) {
    return _db
        .collection('transactions')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
      return snap.docs.map((d) {
        final data = Map<String, dynamic>.from(d.data());
        return trans.Transaction.fromMap(data, d.id);
      }).toList();
    });
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserModel?> getUserData(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    final data = Map<String, dynamic>.from(doc.data()!);
    data['id'] = doc.id;
    return UserModel.fromMap(data);
  }

  Future<UserModel?> register({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = cred.user?.uid ?? '';
    final user = UserModel(
      id: uid,
      name: name,
      email: email,
      role: role,
      isApproved: false,
    );

    await _db.collection('users').doc(uid).set(user.toMap());
    return user;
  }

  Future<UserModel?> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = cred.user?.uid;
    if (uid == null) return null;

    final user = await getUserData(uid);
    if (user == null) return null;

    if (!user.isApproved) {
      await _auth.signOut();
      throw Exception('belum disetujui');
    }

    return user;
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Stream<List<UserModel>> getPendingUsers() {
    return _db
        .collection('users')
        .where('isApproved', isEqualTo: false)
        .snapshots()
        .map((snap) {
      return snap.docs.map((d) {
        final data = Map<String, dynamic>.from(d.data());
        data['id'] = d.id;
        return UserModel.fromMap(data);
      }).toList();
    });
  }

  Future<void> approveUser(String userId) async {
    await _db.collection('users').doc(userId).update({'isApproved': true});
  }
}

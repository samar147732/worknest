import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/admin_user_model.dart';

class AdminUsersController {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  Stream<List<AdminUserModel>> getUsers() {
    return _firestore.collection('users').snapshots().map(
      (snapshot) {
        return snapshot.docs
            .map((doc) => AdminUserModel.fromFirestore(
                doc.id, doc.data()))
            .toList();
      },
    );
  }

  Future<void> createUser(AdminUserModel user) async {
    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(user.toMap());
  }

  Future<void> updateUser(AdminUserModel user) async {
    await _firestore
        .collection('users')
        .doc(user.uid)
        .update(user.toMap());
  }

  Future<void> deleteUser(String uid) async {
    await _firestore.collection('users').doc(uid).delete();
  }

  Stream<int> countUsers() {
    return _firestore.collection('users').snapshots()
        .map((snap) => snap.docs.length);
  }

  Stream<int> countByRole(String role) {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: role)
        .snapshots()
        .map((snap) => snap.docs.length);
  }
}
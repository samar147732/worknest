import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/admin_department_model.dart';

class AdminDepartmentsController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 🔹 GET DEPARTMENTS (REALTIME)
  Stream<List<AdminDepartmentModel>> getDepartments() {
    return _firestore
        .collection('departments')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AdminDepartmentModel.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  // 🔹 GET ALL USERS (REALTIME) – pour le comptage optimisé
  Stream<List<Map<String, dynamic>>> getAllUsers() {
    return _firestore
        .collection('users')
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) =>
            snapshot.docs.map((doc) => doc.data()).toList());
  }

  // 🔹 CREATE
  Future<void> createDepartment(String name) async {
    if (name.trim().isEmpty) return;

    await _firestore.collection('departments').add({
      'name': name.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // 🔹 UPDATE
  Future<void> updateDepartment(String id, String name) async {
    if (name.trim().isEmpty) return;

    await _firestore.collection('departments').doc(id).update({
      'name': name.trim(),
    });
  }

  // 🔹 DELETE (SAFE)
  Future<void> deleteDepartment(String id) async {
    final employees = await _firestore
        .collection('users')
        .where('departmentId', isEqualTo: id)
        .get();

    if (employees.docs.isNotEmpty) {
      throw Exception("Impossible de supprimer : des employés sont liés.");
    }

    await _firestore.collection('departments').doc(id).delete();
  }
}
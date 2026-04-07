import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDepartmentModel {
  final String id;
  final String name;
  final DateTime? createdAt;

  AdminDepartmentModel({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  // 🔹 Création à partir d'un document Firestore
  factory AdminDepartmentModel.fromFirestore(String id, Map<String, dynamic> data) {
    return AdminDepartmentModel(
      id: id,
      name: data['name'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  // 🔹 Convertir en Map pour l'écriture Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'createdAt': createdAt,
    };
  }
}
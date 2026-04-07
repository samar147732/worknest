import 'package:cloud_firestore/cloud_firestore.dart';

class AdminUserModel {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String departmentId;
  final String departmentName;
  final int points;
  final int leaveBalance;
  final List<String> skills;

  AdminUserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.departmentId,
    required this.departmentName,
    required this.points,
    required this.leaveBalance,
    required this.skills,
  });

  /// 🔹 FROM FIRESTORE (OBLIGATOIRE)
  factory AdminUserModel.fromFirestore(
      String id,
      Map<String, dynamic> data) {
    return AdminUserModel(
      uid: id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'employee',
      departmentId: data['departmentId'] ?? '',
      departmentName: data['departmentName'] ?? '',
      points: data['points'] ?? 0,
      leaveBalance: data['leaveBalance'] ?? 20,
      skills: List<String>.from(data['skills'] ?? []),
    );
  }

  /// 🔹 COPY WITH
  AdminUserModel copyWith({
    String? name,
    String? email,
    String? role,
    String? departmentId,
    String? departmentName,
    int? points,
    int? leaveBalance,
    List<String>? skills,
  }) {
    return AdminUserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      departmentId: departmentId ?? this.departmentId,
      departmentName: departmentName ?? this.departmentName,
      points: points ?? this.points,
      leaveBalance: leaveBalance ?? this.leaveBalance,
      skills: skills ?? this.skills,
    );
  }

  /// 🔹 TO FIRESTORE
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'departmentId': departmentId,
      'departmentName': departmentName,
      'points': points,
      'leaveBalance': leaveBalance,
      'skills': skills,
    };
  }
}
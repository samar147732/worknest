import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileModel {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String departmentName;
  final int points;
  final int leaveBalance;
  final List<String> skills;

  ProfileModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.departmentName,
    required this.points,
    required this.leaveBalance,
    required this.skills,
  });

  factory ProfileModel.fromFirestore(
      String uid, Map<String, dynamic> data) {
    return ProfileModel(
      uid: uid,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? '',
      departmentName: data['departmentName'] ?? '',
      points: (data['points'] ?? 0) as int,
      leaveBalance: (data['leaveBalance'] ?? 0) as int,
      skills: List<String>.from(data['skills'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'departmentName': departmentName,
      'points': points,
      'leaveBalance': leaveBalance,
      'skills': skills,
    };
  }
}
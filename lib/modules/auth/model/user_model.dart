class UserModel {
  final String uid;
  final String email;
  final String role;
  final String name;
  final int leaveBalance;
  final String departmentId; // ✅ AJOUT

  UserModel({
    required this.uid,
    required this.email,
    required this.role,
    required this.name,
    required this.leaveBalance,
    required this.departmentId, // ✅ AJOUT
  });

  factory UserModel.fromMap(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,
      email: data['email'] ?? '',
      role: data['role'] ?? '',
      name: data['name'] ?? '',
      leaveBalance: (data['leaveBalance'] ?? 0) as int,
      departmentId: data['departmentId'] ?? '', // ✅ AJOUT
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'role': role,
      'name': name,
      'leaveBalance': leaveBalance,
      'departmentId': departmentId, // ✅ AJOUT
    };
  }

  /// 🔥 Optionnel mais recommandé : méthode copyWith (très utile en MVC)
  UserModel copyWith({
    String? email,
    String? role,
    String? name,
    int? leaveBalance,
    String? departmentId,
  }) {
    return UserModel(
      uid: uid,
      email: email ?? this.email,
      role: role ?? this.role,
      name: name ?? this.name,
      leaveBalance: leaveBalance ?? this.leaveBalance,
      departmentId: departmentId ?? this.departmentId,
    );
  }
}
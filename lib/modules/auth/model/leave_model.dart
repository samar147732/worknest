import 'package:cloud_firestore/cloud_firestore.dart';

class LeaveModel {
  final String id;
  final String uid;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final String status;
  final String? managerComment;

  LeaveModel({
    required this.id,
    required this.uid,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    this.managerComment,
  });

  // 🔹 Convert Firestore → Model
  factory LeaveModel.fromMap(String id, Map<String, dynamic> data) {
    return LeaveModel(
      id: id,
      uid: data['uid'],
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      reason: data['reason'],
      status: data['status'],
      managerComment: data['comment'],
    );
  }

  // 🔹 Convert Model → Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'reason': reason,
      'status': status,
      'comment': managerComment,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  // 🔹 Calcul nombre de jours
  int get totalDays {
    return endDate.difference(startDate).inDays + 1;
  }

  // =====================================================
  // ✅ GET LEAVES POUR UN EMPLOYÉ
  // =====================================================

  static Stream<List<LeaveModel>> getLeaves(String uid) {
    return FirebaseFirestore.instance
        .collection('leaves')
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => LeaveModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  // =====================================================
  // ✅ GET LEAVE BALANCE
  // =====================================================

  static Stream<int> getLeaveBalance(String uid) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) {
      return doc.data()?['leaveBalance'] ?? 20;
    });
  }

  // =====================================================
  // ✅ CREATE LEAVE
  // =====================================================

  static Future<void> createLeave({
    required String uid,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    await FirebaseFirestore.instance.collection('leaves').add({
      'uid': uid,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'reason': reason,
      'status': 'pending',
      'comment': null,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
  static Future<void> deleteLeave(String leaveId) async {
  await FirebaseFirestore.instance
      .collection('leaves')
      .doc(leaveId)
      .delete();
}

  // =====================================================
  // ✅ UPDATE STATUS + GESTION SOLDE
  // =====================================================

  static Future<void> updateLeaveStatus({
    required String leaveId,
    required String newStatus,
    String? managerComment,
  }) async {
    final db = FirebaseFirestore.instance;
    final leaveRef = db.collection('leaves').doc(leaveId);

    await db.runTransaction((transaction) async {
      final leaveSnapshot = await transaction.get(leaveRef);
      if (!leaveSnapshot.exists) return;

      final data = leaveSnapshot.data()!;
      final oldStatus = data['status'];
      final uid = data['uid'];

      final startDate = (data['startDate'] as Timestamp).toDate();
      final endDate = (data['endDate'] as Timestamp).toDate();
      final days = endDate.difference(startDate).inDays + 1;

      final userRef = db.collection('users').doc(uid);

      // pending → approved
      if (oldStatus == "pending" && newStatus == "approved") {
        transaction.update(userRef, {
          'leaveBalance': FieldValue.increment(-days),
        });
      }

      // approved → rejected
      if (oldStatus == "approved" && newStatus == "rejected") {
        transaction.update(userRef, {
          'leaveBalance': FieldValue.increment(days),
        });
      }

      transaction.update(leaveRef, {
        'status': newStatus,
        'comment': managerComment,
      });
    });
  }
}

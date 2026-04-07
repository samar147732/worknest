import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/leave_model.dart';

class LeaveController {


  Future<void> submitLeave({
    required String uid,
    required String reason,
    required DateTime startDate,
    required DateTime endDate,
  }) async {

    final totalDays =
        endDate.difference(startDate).inDays + 1;

    await FirebaseFirestore.instance
        .collection('leaves')
        .add({
      'uid': uid,
      'reason': reason,
      'startDate': startDate,
      'endDate': endDate,
      'status': 'pending',
      'totalDays': totalDays,
      'date': Timestamp.now(),
    });

    /// 🔥 Déduire les jours du solde
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .update({
      'leaveBalance': FieldValue.increment(-totalDays),
    });
  }

  /// 🔵 Voir mes congés
  Stream<List<LeaveModel>> getMyLeaves(String uid) {
    return FirebaseFirestore.instance
        .collection('leaves')
        .where('uid', isEqualTo: uid)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                LeaveModel.fromMap(doc.id, doc.data()))
            .toList());
  }

  /// 🔵 Solde utilisateur
  Stream<int> getBalance(String uid) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) =>
            doc.data()?['leaveBalance'] ?? 0);
  }

  /// 🔥 ADMIN : Ajouter 2 jours à tous les employés + managers
  Future<void> addMonthlyLeaveToAll() async {

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .where('role',
            whereIn: ['employee', 'manager'])
        .get();

    for (var doc in snapshot.docs) {
      await doc.reference.update({
        'leaveBalance': FieldValue.increment(2),
      });
    }
  }
}
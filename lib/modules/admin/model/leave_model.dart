import 'package:cloud_firestore/cloud_firestore.dart';

class LeaveModel {
  final String id;
  final String uid;
  final String reason;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final int totalDays;

  LeaveModel({
    required this.id,
    required this.uid,
    required this.reason,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.totalDays,
  });

  factory LeaveModel.fromMap(
      String id,
      Map<String, dynamic> data) {
    return LeaveModel(
      id: id,
      uid: data['uid'],
      reason: data['reason'],
      startDate:
          (data['startDate'] as Timestamp).toDate(),
      endDate:
          (data['endDate'] as Timestamp).toDate(),
      status: data['status'],
      totalDays: data['totalDays'],
    );
  }

  static Future<void> deleteLeave(String id) async {
    await FirebaseFirestore.instance
        .collection('leaves')
        .doc(id)
        .delete();
  }
}
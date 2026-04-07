import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {

  final String id;
  final String title;
  final String description;
  final String assignedTo;
  final String managerUid;
  final String priority;
  final String status;
  final DateTime? dueDate;

  // ✅ AJOUT
  final String? revisionReason;
  final DateTime? reopenedAt;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.assignedTo,
    required this.managerUid,
    required this.priority,
    required this.status,
    required this.dueDate,

    // ✅ AJOUT
    this.revisionReason,
    this.reopenedAt,
  });

  factory TaskModel.fromFirestore(DocumentSnapshot doc) {

    final data = doc.data() as Map<String, dynamic>;

    return TaskModel(

      id: doc.id,

      title: data['title'] ?? '',

      description: data['description'] ?? '',

      assignedTo: data['assignedTo'] ?? '',

      managerUid: data['managerUid'] ?? '',

      priority: data['priority'] ?? 'Basse',

      status: data['status'] ?? 'En attente',

      dueDate: data['dueDate'] != null
          ? (data['dueDate'] as Timestamp).toDate()
          : null,

      // ✅ AJOUT lecture Firestore
      revisionReason: data['revisionReason'],

      reopenedAt: data['reopenedAt'] != null
          ? (data['reopenedAt'] as Timestamp).toDate()
          : null,
    );
  }

  // ✅ OPTIONNEL (propre pour updates)
  Map<String, dynamic> toMap(){

    return {

      'title': title,

      'description': description,

      'assignedTo': assignedTo,

      'managerUid': managerUid,

      'priority': priority,

      'status': status,

      'dueDate': dueDate,

      'revisionReason': revisionReason,

      'reopenedAt': reopenedAt,

    };

  }

}
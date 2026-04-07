import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/task_model.dart';

class EmployeeTaskController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<TaskModel>> getMyTasks(String uid) {
    return _firestore
        .collection('tasks')
        .where('assignedTo', isEqualTo: uid)
        .orderBy('dueDate')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList());
  }

  Future<void> updateTaskStatus(String taskId, String newStatus) async {
    await _firestore.collection('tasks').doc(taskId).update({
      'status': newStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<String> getManagerName(String managerUid) async {
    final doc =
        await _firestore.collection('users').doc(managerUid).get();

    if (doc.exists) {
      return doc['name'] ?? "Inconnu";
    }
    return "Inconnu";
  }
}

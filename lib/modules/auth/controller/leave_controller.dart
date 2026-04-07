import '../model/leave_model.dart';

class LeaveController {
  Stream<List<LeaveModel>> getMyLeaves(String uid) {
    return LeaveModel.getLeaves(uid);
  }

  Stream<int> getBalance(String uid) {
    return LeaveModel.getLeaveBalance(uid);
  }

  Future<void> submitLeave({
    required String uid,
    required String reason,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    await LeaveModel.createLeave(
      uid: uid,
      reason: reason,
      startDate: startDate,
      endDate: endDate,
    );
  }

  Future<void> updateStatus({
    required String leaveId,
    required String newStatus,
  }) async {
    await LeaveModel.updateLeaveStatus(
      leaveId: leaveId,
      newStatus: newStatus,
    );
  }
}

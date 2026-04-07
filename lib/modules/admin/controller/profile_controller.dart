import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/profile_model.dart';

class ProfileController {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  Stream<ProfileModel> getUserProfile(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) {
      if (!doc.exists) {
        return ProfileModel(
          uid: uid,
          name: '',
          email: '',
          role: '',
          departmentName: '',
          points: 0,
          leaveBalance: 0,
          skills: [],
        );
      }

      return ProfileModel.fromFirestore(
          doc.id, doc.data()!);
    });
  }

  Future<void> updateProfile(
      String uid, Map<String, dynamic> data) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .update(data);
  }
}
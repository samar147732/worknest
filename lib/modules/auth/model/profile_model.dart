import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileModel {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<void> ensureUserExists() async {
    if (currentUser == null) return;

    final doc = _db.collection('users').doc(currentUser!.uid);
    final snapshot = await doc.get();

    if (!snapshot.exists) {
      await doc.set({
        "name": currentUser!.displayName ?? "Utilisateur",
        "email": currentUser!.email ?? "",
        "role": "employe",
        "department": "Non défini",
        "createdAt": FieldValue.serverTimestamp(),
      });
    }
  }

  Stream<DocumentSnapshot> userStream() {
    return _db.collection('users').doc(currentUser!.uid).snapshots();
  }

  /// ✅ STATS EN TEMPS RÉEL (tâches + idées combinées)
  Stream<Map<String, dynamic>> fullStats() {
    if (currentUser == null) {
      throw Exception("Utilisateur non connecté");
    }

    final tasksStream = _db
        .collection('tasks')
        .where('assignedTo', isEqualTo: currentUser!.uid)
        .snapshots();

    final ideasStream = _db
        .collection('ideas')
        .where('author', isEqualTo: currentUser!.uid)
        .snapshots();

    return tasksStream.asyncExpand((taskSnapshot) {
      return ideasStream.map((ideasSnapshot) {

        int completedTasks = taskSnapshot.docs
            .where((doc) => doc['status'] == "Terminée")
            .length;

        int ideasCount = ideasSnapshot.docs.length;

        int likes = ideasSnapshot.docs.fold(
          0,
          (sum, doc) => sum + ((doc['likes'] ?? 0) as num).toInt(),
        );

        int points =
            (completedTasks * 10) +
            (ideasCount * 5) +
            (likes * 2);

        return {
          "tasks": completedTasks,
          "ideas": ideasCount,
          "likes": likes,
          "points": points,
        };
      });
    });
  }

  /// 🎖 Badge automatique
  String getBadge(int points) {
    if (points >= 1000) return "🏆 Légende";
    if (points >= 500) return "⭐ Performeur";
    if (points >= 200) return "💡 Innovateur";
    return "🚀 Débutant";
  }

  int pointsToNextBadge(int points) {
    if (points < 200) return 200 - points;
    if (points < 500) return 500 - points;
    if (points < 1000) return 1000 - points;
    return 0;
  }

  /// 🔎 Recherche utilisateurs par nom (temps réel)
  Stream<QuerySnapshot> searchUsers(String text) {
    return _db
        .collection('users')
        .orderBy('name')
        .startAt([text])
        .endAt([text + '\uf8ff'])
        .snapshots();
  }

  /// 🔎 Recherche par email
  Stream<QuerySnapshot> searchUsersByEmail(String text) {
    return _db
        .collection('users')
        .orderBy('email')
        .startAt([text])
        .endAt([text + '\uf8ff'])
        .snapshots();
  }
}
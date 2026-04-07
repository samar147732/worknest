import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ManagerProfileView extends StatefulWidget {
  const ManagerProfileView({super.key});

  @override
  State<ManagerProfileView> createState() => _ManagerProfileViewState();
}

class _ManagerProfileViewState extends State<ManagerProfileView> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  @override
  void initState() {
    super.initState();
    _ensureUserExists();
  }

  Future<void> _ensureUserExists() async {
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

  Stream<DocumentSnapshot> _userStream() {
    if (currentUser == null) throw Exception("Utilisateur non connecté");
    return _db.collection('users').doc(currentUser!.uid).snapshots();
  }

  /// Stats corrigées avec protection sur le champ "likes"
  Future<Map<String, dynamic>> _fetchStats() async {
    if (currentUser == null) return {"tasks": 0, "ideas": 0, "likes": 0, "points": 0};

    final tasksSnapshot = await _db
        .collection('tasks')
        .where('assignedTo', isEqualTo: currentUser!.uid)
        .get();

    final ideasSnapshot = await _db
        .collection('ideas')
        .where('author', isEqualTo: currentUser!.uid)
        .get();

    int completedTasks =
        tasksSnapshot.docs.where((doc) => doc['status'] == "Terminée").length;

    int ideasCount = ideasSnapshot.docs.length;

    // ✅ Protection contre l'absence du champ 'likes'
    int likes = ideasSnapshot.docs.fold(0, (sum, doc) {
      final data = doc.data() as Map<String, dynamic>;
      return sum + (data.containsKey('likes') ? (data['likes'] as int) : 0);
    });

    int points = (completedTasks * 10) + (ideasCount * 5) + (likes * 2);

    return {
      "tasks": completedTasks,
      "ideas": ideasCount,
      "likes": likes,
      "points": points,
    };
  }

  String _getBadge(int points) {
    if (points >= 1000) return "🏆 Légende";
    if (points >= 500) return "⭐ Performeur";
    if (points >= 200) return "💡 Innovateur";
    return "🚀 Débutant";
  }

  int _pointsToNextBadge(int points) {
    if (points < 200) return 200 - points;
    if (points < 500) return 500 - points;
    if (points < 1000) return 1000 - points;
    return 0;
  }

  Future<void> _logout() async {
    await _auth.signOut();
    if (mounted) Navigator.pushReplacementNamed(context, "/login");
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text("Utilisateur non connecté")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mon Profil"),
        centerTitle: true,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _fetchStats(),
        builder: (context, statsSnapshot) {
          if (statsSnapshot.hasError) {
            return Center(child: Text("Erreur : ${statsSnapshot.error}"));
          }
          if (!statsSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final stats = statsSnapshot.data!;
          final points = stats['points'] as int;
          final tasks = stats['tasks'] as int;
          final ideas = stats['ideas'] as int;
          final likes = stats['likes'] as int;
          final progress = (points % 500) / 500;

          return StreamBuilder<DocumentSnapshot>(
            stream: _userStream(),
            builder: (context, userSnapshot) {
              if (userSnapshot.hasError) {
                return Center(child: Text("Erreur : ${userSnapshot.error}"));
              }
              if (!userSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final data = userSnapshot.data!.data() as Map<String, dynamic>;
              final name = data['name'] ?? "";
              final email = data['email'] ?? "";
              final role = data['role'] ?? "";
              final department = data['department'] ?? "";

              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Avatar
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: currentUser!.photoURL != null
                          ? NetworkImage(currentUser!.photoURL!)
                          : null,
                      backgroundColor: Colors.blue,
                      child: currentUser!.photoURL == null
                          ? const Icon(Icons.person, size: 50, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Text(name,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                    Text(role),
                    Text(department),
                    Text(email),
                    const SizedBox(height: 30),

                    // Points & Badge
                    const Text("Points et progression",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    Text("$points",
                        style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue)),
                    const Text("Points totaux"),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(value: progress),
                    const SizedBox(height: 8),
                    Text("${_pointsToNextBadge(points)} points jusqu'au prochain badge"),
                    const SizedBox(height: 20),
                    Text("Badge actuel : ${_getBadge(points)}",
                        style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 30),

                    // Statistiques
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _statCard("Tâches", tasks),
                        _statCard("Idées", ideas),
                        _statCard("Likes", likes),
                      ],
                    ),
                    const SizedBox(height: 40),

                    ElevatedButton(
                      onPressed: _logout,
                      child: const Text("Déconnexion"),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _statCard(String title, int value) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text("$value",
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
            Text(title),
          ],
        ),
      ),
    );
  }
}

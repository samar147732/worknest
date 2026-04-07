import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:worknest/modules/admin/controller/leave_controller.dart'; // Assure-toi que ce chemin est correct

class AdminDashboardView extends StatefulWidget {
  const AdminDashboardView({super.key});

  @override
  State<AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends State<AdminDashboardView> {
  final LeaveController _leaveController = LeaveController();
  bool _processingLeave = false;

  @override
  void initState() {
    super.initState();

    // Appelle la notification après le premier rendu
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkMonthlyLeaveReminder();
    });
  }

  void _checkMonthlyLeaveReminder() {
    final now = DateTime.now();
    if (now.day == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.notifications_active, color: Colors.white),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  "N'oubliez pas d'ajouter les 2 jours de congé pour tous les employés ce mois !",
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 8),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  String todayDate() {
    final now = DateTime.now();
    return DateFormat('EEEE dd MMMM yyyy', 'fr_FR').format(now);
  }

  Future<void> _addMonthlyLeaves() async {
    setState(() => _processingLeave = true);
    await _leaveController.addMonthlyLeaveToAll();
    setState(() => _processingLeave = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("2 jours ajoutés à tous les employés et managers"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ---------------- HEADER ----------------
          const Text("Tableau de bord Admin 👑",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(todayDate(), style: const TextStyle(color: Colors.grey)),

          const SizedBox(height: 16),

          // ---------------- BOUTON AJOUT +2 JOURS ----------------
          ElevatedButton.icon(
            onPressed: _processingLeave ? null : _addMonthlyLeaves,
            icon: const Icon(Icons.add),
            label: _processingLeave
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text("Ajouter +2 jours de congé"),
            style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
          ),

          const SizedBox(height: 30),

          // ---------------- KPI GLOBAL ----------------
          FutureBuilder(
            future: Future.wait([
              FirebaseFirestore.instance.collection('users').get(),
              FirebaseFirestore.instance.collection('ideas').get(),
              FirebaseFirestore.instance.collection('departments').get(),
              FirebaseFirestore.instance.collection('tasks').get(),
            ]),
            builder: (context, AsyncSnapshot<List<dynamic>> snap) {
              if (!snap.hasData) return const CircularProgressIndicator();

              final users = snap.data![0] as QuerySnapshot;
              final ideas = snap.data![1] as QuerySnapshot;
              final departments = snap.data![2] as QuerySnapshot;
              final tasks = snap.data![3] as QuerySnapshot;

              final managers =
                  users.docs.where((d) => d['role'] == "manager").length;
              final employees =
                  users.docs.where((d) => d['role'] == "employee").length;

              return Wrap(
                spacing: 20,
                runSpacing: 20,
                children: [
                  _kpiCard("Utilisateurs", users.docs.length.toString(),
                      Icons.group, Colors.blue),
                  _kpiCard("Managers", managers.toString(),
                      Icons.admin_panel_settings, Colors.indigo),
                  _kpiCard("Employés", employees.toString(),
                      Icons.person, Colors.green),
                  _kpiCard("Idées", ideas.docs.length.toString(),
                      Icons.lightbulb, Colors.orange),
                  _kpiCard("Départements", departments.docs.length.toString(),
                      Icons.apartment, Colors.purple),
                  _kpiCard("Tâches", tasks.docs.length.toString(),
                      Icons.check_circle, Colors.teal),
                ],
              );
            },
          ),

          const SizedBox(height: 40),

          // ---------------- IDEES EN ATTENTE ----------------
          _sectionTitle("Idées en attente de validation"),
          const SizedBox(height: 10),

          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('ideas')
                .where('status', isEqualTo: 'pending')
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const CircularProgressIndicator();
              }

              if (snapshot.data!.docs.isEmpty) {
                return _infoCard("Aucune idée en attente 🎉");
              }

              return Column(
                children: snapshot.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: ListTile(
                      leading: const Icon(Icons.lightbulb, color: Colors.orange),
                      title: Text(data['title'] ?? 'Sans titre'),
                      subtitle: Text("Auteur: ${data['authorName'] ?? ''}"),
                    ),
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 40),

          // ---------------- DERNIERS UTILISATEURS ----------------
          _sectionTitle("Nouveaux utilisateurs"),
          const SizedBox(height: 10),

          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .orderBy('createdAt', descending: true)
                .limit(5)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const CircularProgressIndicator();
              }

              return Column(
                children: snapshot.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(data['name'] ?? ''),
                      subtitle: Text(data['role'] ?? ''),
                    ),
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // ---------------- WIDGETS DESIGN IDENTIQUE ----------------

  Widget _kpiCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white,
        boxShadow: [
          BoxShadow(blurRadius: 12, color: Colors.black.withOpacity(0.05))
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.15),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              Text(title, style: const TextStyle(color: Colors.grey)),
            ],
          )
        ],
      ),
    );
  }

  static Widget _sectionTitle(String text) {
    return Text(text,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold));
  }

  Widget _infoCard(String text) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(text, style: const TextStyle(fontSize: 15)),
      ),
    );
  }
}
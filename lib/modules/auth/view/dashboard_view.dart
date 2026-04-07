import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:intl/intl.dart';

class DashboardView extends StatelessWidget {
  final String uid;
  const DashboardView({super.key, required this.uid});

  String todayDate() {
    final now = DateTime.now();
    return DateFormat('EEEE dd MMMM yyyy', 'fr_FR').format(now);
  }

  String todayString() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .snapshots(),
      builder: (context, userSnapshot) {

        if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        final userData =
            userSnapshot.data!.data() as Map<String, dynamic>;

        final name = userData['name'] ?? "Utilisateur";
        final points = userData['points'] ?? 0;
        final leaveBalance = userData['leaveBalance'] ?? 15;

        return Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                /// ================= HEADER =================
                Text("Bonjour, $name 👋",
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(todayDate(),
                    style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 30),

                /// ================= KPI =================
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('tasks')
                      .where('assignedTo', isEqualTo: uid)
                      .snapshots(),
                  builder: (context, taskSnapshot) {

                    if (!taskSnapshot.hasData) {
                      return const CircularProgressIndicator();
                    }

                    final tasks = taskSnapshot.data!.docs;

                    final terminees = tasks
                        .where((t) => t['status'] == "Terminée")
                        .length;

                    final enAttente = tasks
                        .where((t) => t['status'] == "En attente")
                        .length;

                    return StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('ideas')
                          .where('authorName', isEqualTo: uid) // ✅ corrigé
                          .snapshots(),
                      builder: (context, ideaSnapshot) {

                        final ideasCount = ideaSnapshot.hasData
                            ? ideaSnapshot.data!.docs.length
                            : 0;

                        return Wrap(
                          spacing: 20,
                          runSpacing: 20,
                          children: [
                            _kpiCard("Terminées",
                                "$terminees", Icons.check_circle, Colors.green),
                            _kpiCard("En cours",
                                "$enAttente", Icons.timelapse, Colors.orange),
                            _kpiCard("Idées partagées",
                                "$ideasCount", Icons.lightbulb, Colors.purple),
                            _kpiCard("Points",
                                "$points", Icons.star, Colors.blue),
                          ],
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 40),

                /// ================= PROGRESSION =================
                const Text("Progression des tâches",
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),

                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('tasks')
                      .where('assignedTo', isEqualTo: uid)
                      .snapshots(),
                  builder: (context, snapshot) {

                    if (!snapshot.hasData) {
                      return const CircularProgressIndicator();
                    }

                    final tasks = snapshot.data!.docs;

                    final terminees = tasks
                        .where((t) => t['status'] == "Terminée")
                        .length;

                    final total = tasks.length;

                    final percent =
                        total == 0 ? 0.0 : terminees / total;

                    return Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            CircularPercentIndicator(
                              radius: 80,
                              lineWidth: 10,
                              percent: percent,
                              animation: true,
                              center: Text(
                                "${(percent * 100).toInt()}%",
                                style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 40),

                /// ================= MODE AUJOURD'HUI =================
                const Text("Mode de travail aujourd'hui",
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),

                StreamBuilder<DocumentSnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('work_modes')
                      .doc("$uid-${todayString()}") // ✅ corrigé
                      .snapshots(),
                  builder: (context, snapshot) {

                    if (!snapshot.hasData) {
                      return const CircularProgressIndicator();
                    }

                    if (!snapshot.data!.exists) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text(
                            "Vous n'avez pas encore indiqué votre mode aujourd'hui.",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      );
                    }

                    final data =
                        snapshot.data!.data() as Map<String, dynamic>;

                    final mode = data['mode'];

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          "Mode aujourd'hui : $mode",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 40),

                /// ================= STATISTIQUES DU MOIS =================
                const Text("Statistiques du mois",
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),

                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('work_modes')
                      .where('uid', isEqualTo: uid)
                      .snapshots(),
                  builder: (context, snapshot) {

                    if (!snapshot.hasData) {
                      return const CircularProgressIndicator();
                    }

                    final now = DateTime.now();
                    final monthPrefix =
                        "${now.year}-${now.month.toString().padLeft(2, '0')}";

                    final docs = snapshot.data!.docs.where((doc) {
                      final day = doc['day']; // ✅ string
                      return day.startsWith(monthPrefix);
                    }).toList();

                    final wfh =
                        docs.where((d) => d['mode'] == "WFH").length;

                    final WFO =
                        docs.where((d) => d['mode'] == "WFO").length;

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          "Ce mois-ci\nWFH: $wfh jours    WFO: $WFO jours",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 40),

                /// ================= CONGÉS =================
                const Text("Solde de congés",
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),

                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('leaves')
                      .where('uid', isEqualTo: uid)
                      .where('status', isEqualTo: 'pending')
                      .snapshots(),
                  builder: (context, snapshot) {

                    if (!snapshot.hasData) {
                      return const CircularProgressIndicator();
                    }

                    final pending =
                        snapshot.data!.docs.length;

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          "$leaveBalance jours disponibles\n$pending demande(s) en attente",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _kpiCard(
      String title, String value, IconData icon, Color color) {

    return Container(
      width: 220,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              blurRadius: 12,
              color: Colors.black.withOpacity(0.05))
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
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              Text(title,
                  style: const TextStyle(color: Colors.grey)),
            ],
          )
        ],
      ),
    );
  }
}
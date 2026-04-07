import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManagerAnalyticsView extends StatelessWidget {
  const ManagerAnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Analytiques")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, userSnapshot) {
          if (!userSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = userSnapshot.data!.docs;
          int totalEmployees = users.length;

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('tasks').snapshots(),
            builder: (context, taskSnapshot) {
              if (!taskSnapshot.hasData) {
                return const CircularProgressIndicator();
              }

              final tasks = taskSnapshot.data!.docs;
              int completedTasks = tasks.where((t) => t['status'] == "completed").length;

              return StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('ideas').snapshots(),
                builder: (context, ideaSnapshot) {
                  if (!ideaSnapshot.hasData) {
                    return const CircularProgressIndicator();
                  }

                  final ideas = ideaSnapshot.data!.docs;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [

                        /// GLOBAL STATS
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            _statCard("Employés", totalEmployees),
                            _statCard("Tâches terminées", completedTasks),
                            _statCard("Idées partagées", ideas.length),
                          ],
                        ),

                        const SizedBox(height: 30),

                        /// TOP PERFORMERS
                        _topPerformers(users),

                        const SizedBox(height: 30),

                        /// IDEAS BY CATEGORY
                        _ideasByCategory(ideas),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _topPerformers(List<QueryDocumentSnapshot> users) {
    users.sort((a, b) =>
        (b['points'] ?? 0).compareTo(a['points'] ?? 0));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Meilleurs performeurs",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        ...users.take(5).toList().asMap().entries.map((entry) {
          int index = entry.key + 1;
          var user = entry.value;

          return ListTile(
            leading: Text("#$index"),
            title: Text(user['name'] ?? ""),
            subtitle: Text(user['department'] ?? ""),
            trailing: Text("${user['points'] ?? 0} pts"),
          );
        })
      ],
    );
  }

  Widget _ideasByCategory(List<QueryDocumentSnapshot> ideas) {
    Map<String, int> categoryCount = {};

    for (var idea in ideas) {
      String category = idea['category'] ?? "Autre";
      categoryCount[category] =
          (categoryCount[category] ?? 0) + 1;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Idées par catégorie",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        ...categoryCount.entries.map((entry) {
          return ListTile(
            title: Text(entry.key),
            trailing: Text(entry.value.toString()),
          );
        })
      ],
    );
  }

  Widget _statCard(String title, int value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text("$value",
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(title)
          ],
        ),
      ),
    );
  }
}

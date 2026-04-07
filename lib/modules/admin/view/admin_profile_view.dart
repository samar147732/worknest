import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final TextEditingController searchController = TextEditingController();
  String searchText = "";

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text("Utilisateur non connecté")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mon Profil"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      body: Column(
        children: [
          /// 🔎 BARRE DE RECHERCHE
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Rechercher utilisateur...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value.toLowerCase().trim();
                });
              },
            ),
          ),

          /// 🔥 RECHERCHE UTILISATEURS
          if (searchText.isNotEmpty)
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream:
                    FirebaseFirestore.instance.collection("users").snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  final users = snapshot.data!.docs.where((user) {
                    final data = user.data() as Map<String, dynamic>;
                    final name = (data['name'] ?? "").toString().toLowerCase();
                    final email = (data['email'] ?? "").toString().toLowerCase();
                    final role = (data['role'] ?? "").toString().toLowerCase();
                    final department =
                        (data['departmentName'] ?? "").toString().toLowerCase();
                    return name.contains(searchText) ||
                        email.contains(searchText) ||
                        role.contains(searchText) ||
                        department.contains(searchText);
                  }).toList();

                  if (users.isEmpty) {
                    return const Center(child: Text("Aucun utilisateur trouvé"));
                  }

                  return ListView.builder(
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      final data = users[index].data() as Map<String, dynamic>;
                      final userId = users[index].id;
                      String avatarLetter = "?";
                      if ((data['name'] ?? "").toString().isNotEmpty) {
                        avatarLetter = data['name'][0].toUpperCase();
                      }

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text(avatarLetter),
                          ),
                          title: Text(data['name'] ?? ""),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(data['email'] ?? ""),
                              Wrap(
                                spacing: 8,
                                children: [
                                  if ((data['role'] ?? "").isNotEmpty)
                                    Chip(
                                      label: Text(data['role']),
                                      backgroundColor: Colors.blue.shade100,
                                    ),
                                  if ((data['departmentName'] ?? "").isNotEmpty)
                                    Chip(
                                      label: Text(data['departmentName']),
                                      backgroundColor: Colors.green.shade100,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              StreamBuilder<QuerySnapshot>(
                                stream: FirebaseFirestore.instance
                                    .collection("tasks")
                                    .where('assignedTo', isEqualTo: userId)
                                    .snapshots(),
                                builder: (context, taskSnap) {
                                  int totalTasks = 0;
                                  if (taskSnap.hasData) {
                                    totalTasks = taskSnap.data!.docs.length;
                                  }
                                  return Text("Tâches : $totalTasks");
                                },
                              ),
                              StreamBuilder<QuerySnapshot>(
                                stream: FirebaseFirestore.instance
                                    .collection("ideas")
                                    .where('author', isEqualTo: userId)
                                    .snapshots(),
                                builder: (context, ideaSnap) {
                                  int totalIdeas = 0;
                                  if (ideaSnap.hasData) {
                                    totalIdeas = ideaSnap.data!.docs.length;
                                  }
                                  return Text("Idées : $totalIdeas");
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            )

          /// 🔥 SINON AFFICHAGE DU PROFIL ACTUEL
          else
            Expanded(
              child: StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("users")
                    .doc(currentUser.uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  final data = snapshot.data!.data() as Map<String, dynamic>;
                  String avatarLetter = "?";
                  if ((data['name'] ?? "").toString().isNotEmpty) {
                    avatarLetter = data['name'][0].toUpperCase();
                  }

                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: ListView(
                      children: [
                        /// AVATAR
                        Center(
                          child: CircleAvatar(
                            radius: 45,
                            child: Text(
                              avatarLetter,
                              style: const TextStyle(fontSize: 28),
                            ),
                          ),
                        ),
                        const SizedBox(height: 25),

                        /// INFOS
                        _infoCard("Nom", data['name'] ?? ""),
                        _infoCard("Email", data['email'] ?? ""),
                        _infoCard("Rôle", data['role'] ?? ""),
                        _infoCard("Département", data['departmentName'] ?? ""),
                        const SizedBox(height: 20),

                        /// STATISTIQUES
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection("tasks")
                              .where('assignedTo', isEqualTo: currentUser.uid)
                              .snapshots(),
                          builder: (context, taskSnap) {
                            int totalTasks = 0;
                            if (taskSnap.hasData) {
                              totalTasks = taskSnap.data!.docs.length;
                            }
                            return Text("Mes tâches : $totalTasks");
                          },
                        ),
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection("ideas")
                              .where('author', isEqualTo: currentUser.uid)
                              .snapshots(),
                          builder: (context, ideaSnap) {
                            int totalIdeas = 0;
                            if (ideaSnap.hasData) {
                              totalIdeas = ideaSnap.data!.docs.length;
                            }
                            return Text("Mes idées : $totalIdeas");
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _infoCard(String title, String value) {
    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: Text(value.isEmpty ? "Non renseigné" : value),
      ),
    );
  }

  /// 🔐 LOGOUT
  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Déconnexion"),
        content:
            const Text("Voulez-vous vraiment vous déconnecter ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/login',
                (route) => false,
              );
            },
            child: const Text("Déconnexion"),
          ),
        ],
      ),
    );
  }
}
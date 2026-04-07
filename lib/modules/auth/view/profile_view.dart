import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:worknest/modules/auth/controller/chat_controller.dart';
import 'package:worknest/modules/auth/model/chat_model.dart';
import 'package:worknest/modules/auth/view/conversation_list_view.dart';
import '../model/profile_model.dart';
import '../controller/profile_controller.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final ProfileModel model = ProfileModel();
  late ProfileController controller;

  final TextEditingController searchController = TextEditingController();
  String searchText = "";

  @override
  void initState() {
    super.initState();
    controller = ProfileController(model);
    model.ensureUserExists();
  }

  @override
  Widget build(BuildContext context) {
    final user = model.currentUser;

    if (user == null) {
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

icon: Icon(Icons.message),

onPressed:(){

Navigator.push(

context,

MaterialPageRoute(

builder:(_)=>
ConversationListView()

)

);

}

)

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

          /// 🔥 SI RECHERCHE → LISTE FILTRÉE LOCALEMENT (style admin)
          if (searchText.isNotEmpty)
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("users")
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final users = snapshot.data!.docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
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

    crossAxisAlignment:
        CrossAxisAlignment.start,

    children: [

      Text(data['email'] ?? ""),

      Wrap(

        spacing: 8,

        children: [

          if ((data['role'] ?? "").isNotEmpty)

            Chip(

              label: Text(data['role']),

              backgroundColor:
                  Colors.blue.shade100,

            ),

          if ((data['departmentName'] ?? "")
              .isNotEmpty)

            Chip(

              label:
                  Text(data['departmentName']),

              backgroundColor:
                  Colors.green.shade100,

            ),

        ],

      ),

      const SizedBox(height: 4),

      StreamBuilder<QuerySnapshot>(

        stream: FirebaseFirestore.instance

            .collection("tasks")

            .where(
                'assignedTo',
                isEqualTo: userId)

            .snapshots(),

        builder: (context, taskSnap) {

          int totalTasks = 0;

          if (taskSnap.hasData) {

            totalTasks =
                taskSnap.data!.docs.length;

          }

          return Text(
              "Tâches : $totalTasks");

        },

      ),

      StreamBuilder<QuerySnapshot>(

        stream: FirebaseFirestore.instance

            .collection("ideas")

            .where(
                'author',
                isEqualTo: userId)

            .snapshots(),

        builder: (context, ideaSnap) {

          int totalIdeas = 0;

          if (ideaSnap.hasData) {

            totalIdeas =
                ideaSnap.data!.docs.length;

          }

          return Text(
              "Idées : $totalIdeas");

        },

      ),

    ],

  ),

/// ⭐ BOUTON CHAT ICI

  trailing: IconButton(

    icon: Icon(Icons.chat),

    onPressed: () {

      ChatController(
        ChatModel(),
      ).openChat(

        context,
        userId,

      );

    },

  ),

)
                      );
                    },
                  );
                },
              ),
            )

          /// 🔥 SINON → AFFICHER TON PROFIL (inchangé)
          else
            Expanded(
              child: StreamBuilder(
                stream: model.fullStats(),
                builder: (context, statsSnapshot) {
                  if (!statsSnapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final stats = statsSnapshot.data!;
                  final points = stats['points'];
                  final tasks = stats['tasks'];
                  final ideas = stats['ideas'];
                  final likes = stats['likes'];

                  return StreamBuilder(
                    stream: model.userStream(),
                    builder: (context, userSnapshot) {
                      if (!userSnapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final data =
                          userSnapshot.data!.data() as Map<String, dynamic>;

                      final name = data['name'] ?? "";
                      final email = data['email'] ?? "";
                      final role = data['role'] ?? "";
                      final department = data['department'] ?? "";
                      final progress = (points % 500) / 500;

                      return SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            const CircleAvatar(
                              radius: 50,
                              backgroundColor: Colors.blue,
                              child: Icon(Icons.person,
                                  size: 50, color: Colors.white),
                            ),
                            const SizedBox(height: 16),
                            Text(name,
                                style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold)),
                            Text(role),
                            Text(department),
                            Text(email),
                            const SizedBox(height: 30),
                            Text("$points",
                                style: const TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue)),
                            LinearProgressIndicator(value: progress),
                            const SizedBox(height: 10),
                            Text(
                                "${model.pointsToNextBadge(points)} points jusqu'au prochain badge"),
                            const SizedBox(height: 10),
                            Text(
                              "Badge actuel : ${model.getBadge(points)}",
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 30),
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
                              onPressed: () => controller.logout(context),
                              child: const Text("Déconnexion"),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
        ],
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
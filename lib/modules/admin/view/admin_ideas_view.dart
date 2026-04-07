import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class AdminIdeasView extends StatefulWidget {
  const AdminIdeasView({super.key});

  @override
  State<AdminIdeasView> createState() => _AdminIdeasViewState();
}

class _AdminIdeasViewState extends State<AdminIdeasView> {
  final _titleController = TextEditingController();
  final _textController = TextEditingController();

  String _category = "Innovation technique";

  // 🎨 Couleurs professionnelles
  final Color primaryColor = const Color(0xFF1E3A8A);
  final Color secondaryColor = const Color(0xFF3B82F6);
  final Color backgroundColor = const Color(0xFFF1F5F9);
  final Color cardColor = Colors.white;

  @override
  void dispose() {
    _titleController.dispose();
    _textController.dispose();
    super.dispose();
  }

  // ✅ Publier idée avec vrai nom depuis Firestore
  Future<void> _publishIdea() async {
    if (_titleController.text.isEmpty || _textController.text.isEmpty) return;

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    // 🔹 Récupérer le nom depuis users
    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUser.uid)
        .get();

    final userName = userDoc.data()?['name'] ?? 'Administrateur';

    await FirebaseFirestore.instance.collection('ideas').add({
      'author': currentUser.uid,
      'authorName': userName, // ✅ vrai nom
      'title': _titleController.text,
      'text': _textController.text,
      'category': _category,
      'likes': 0,
      'comments': [],
      'date': FieldValue.serverTimestamp(),
    });

    _titleController.clear();
    _textController.clear();

    setState(() {
      _category = "Innovation technique";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Plateforme d'idées",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('ideas')
            .orderBy('date', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final ideas = snapshot.data!.docs;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  "Partagez et gérez toutes les idées de l'équipe",
                  style: TextStyle(fontSize: 16),
                ),

                const SizedBox(height: 20),

                // 🔵 Nouvelle idée
                Card(
                  color: cardColor,
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Text(
                          "Nouvelle idée",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: primaryColor,
                          ),
                        ),

                        const SizedBox(height: 12),

                        TextField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            labelText: "Titre",
                            border: OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(height: 12),

                        TextField(
                          controller: _textController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: "Description",
                            border: OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(height: 12),

                        DropdownButtonFormField<String>(
                          value: _category,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),
                          items: [
                            "Innovation technique",
                            "Marketing",
                            "Culture d'entreprise",
                            "Développement"
                          ]
                              .map((c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(c),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _category = val);
                            }
                          },
                        ),

                        const SizedBox(height: 16),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [

                            TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.grey[700],
                              ),
                              onPressed: () {
                                _titleController.clear();
                                _textController.clear();
                                setState(() {
                                  _category = "Innovation technique";
                                });
                              },
                              child: const Text("Annuler"),
                            ),

                            const SizedBox(width: 12),

                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: secondaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 12),
                              ),
                              onPressed: _publishIdea,
                              child: const Text("Publier"),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // 🔵 Liste des idées
                ...ideas.map((idea) {
                  final data = idea.data() as Map<String, dynamic>;

                  final createdAt = data['date'] != null
                      ? (data['date'] as Timestamp).toDate()
                      : DateTime.now();

                  return Card(
                    color: cardColor,
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text(
                            "${data['authorName'] ?? ''} - ${data['category'] ?? ''}",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),

                          Text(
                            DateFormat('d MMM yyyy').format(createdAt),
                            style: const TextStyle(color: Colors.grey),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            data['title'] ?? '',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),

                          const SizedBox(height: 6),

                          Text(data['text'] ?? ''),

                          const SizedBox(height: 12),

                          Row(
                            children: [

                              IconButton(
                                icon: Icon(Icons.thumb_up,
                                    color: secondaryColor),
                                onPressed: () async {
                                  await idea.reference.update({
                                    'likes': FieldValue.increment(1)
                                  });
                                },
                              ),

                              Text('${data['likes'] ?? 0} likes'),

                              const SizedBox(width: 16),

                              Text(
                                  '${(data['comments'] as List<dynamic>?)?.length ?? 0} commentaires'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          );
        },
      ),
    );
  }
}
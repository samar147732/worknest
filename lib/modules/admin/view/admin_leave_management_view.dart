import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:worknest/modules/admin/controller/leave_controller.dart';



class AdminLeaveManagementView extends StatefulWidget {
  const AdminLeaveManagementView({super.key});

  @override
  State<AdminLeaveManagementView> createState() =>
      _AdminLeaveManagementViewState();
}

class _AdminLeaveManagementViewState
    extends State<AdminLeaveManagementView> {

  final LeaveController _controller =
      LeaveController();

  bool _processing = false;

  Future<void> _addMonthlyLeaves() async {

    setState(() => _processing = true);

    await _controller.addMonthlyLeaveToAll();

    setState(() => _processing = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
            "2 jours ajoutés aux employés et managers"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text("Gestion des congés - Admin"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            /// 🔵 Carte info
            Card(
              color: Colors.blue.shade50,
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  "Cliquez pour ajouter 2 jours "
                  "de congé à tous les employés "
                  "et managers.",
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                          FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// 🔥 Bouton ajout
            ElevatedButton(
              onPressed:
                  _processing ? null : _addMonthlyLeaves,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15),
              ),
              child: _processing
                  ? const CircularProgressIndicator(
                      color: Colors.white)
                  : const Text(
                      "Ajouter +2 jours à tous",
                      style:
                          TextStyle(fontSize: 16),
                    ),
            ),

            const SizedBox(height: 30),

            const Align(
              alignment:
                  Alignment.centerLeft,
              child: Text(
                "Soldes actuels :",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold),
              ),
            ),

            const SizedBox(height: 10),

            /// 📋 Liste des utilisateurs
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore
                    .instance
                    .collection('users')
                    .where('role',
                        whereIn: [
                      'employee',
                      'manager'
                    ])
                    .snapshots(),
                builder: (context, snapshot) {

                  if (!snapshot.hasData) {
                    return const Center(
                        child:
                            CircularProgressIndicator());
                  }

                  final users =
                      snapshot.data!.docs;

                  if (users.isEmpty) {
                    return const Center(
                        child: Text(
                            "Aucun utilisateur"));
                  }

                  return ListView.builder(
                    itemCount: users.length,
                    itemBuilder:
                        (context, index) {

                      final user =
                          users[index];

                      final name =
                          user['name'];
                      final balance =
                          user['leaveBalance'] ??
                              0;

                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text(
                              name[0]
                                  .toUpperCase(),
                            ),
                          ),
                          title: Text(name),
                          subtitle: Text(
                              "Solde : $balance jours"),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
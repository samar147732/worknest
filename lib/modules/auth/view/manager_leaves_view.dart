import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../model/leave_model.dart';

class ManagerLeavesView extends StatelessWidget {
  final String uid;

  const ManagerLeavesView({super.key, required this.uid});

  /// ✅ Approuver
  Future<void> approveLeave(
      BuildContext context, String leaveId) async {
    try {
      await LeaveModel.updateLeaveStatus(
        leaveId: leaveId,
        newStatus: "approved",
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Congé approuvé ! Solde mis à jour.")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e")),
      );
    }
  }

  /// ❌ Rejeter
  Future<void> rejectLeave(
      BuildContext context, String leaveId) async {
    final TextEditingController controller =
        TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Raison du refus"),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
                hintText: "Entrez la raison"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Annuler"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red),
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection('leaves')
                    .doc(leaveId)
                    .update({
                  'status': 'rejected',
                  'managerComment': controller.text,
                });

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text("Congé rejeté")),
                );
              },
              child: const Text("Confirmer"),
            ),
          ],
        );
      },
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Demandes de congés"),
        backgroundColor: Colors.indigo,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('leaves')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
                child: CircularProgressIndicator());
          }

          final leaves = snapshot.data!.docs;

          if (leaves.isEmpty) {
            return const Center(
                child: Text("Aucune demande"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: leaves.length,
            itemBuilder: (context, index) {
              final doc = leaves[index];
              final data =
                  doc.data() as Map<String, dynamic>;

              final startDate =
                  (data['startDate'] as Timestamp).toDate();
              final endDate =
                  (data['endDate'] as Timestamp).toDate();
              final status =
                  data['status'] ?? 'pending';
              final employeeId = data['uid'];

              /// 🔵 Récupération du solde en temps réel
              return StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(employeeId)
                    .snapshots(),
                builder: (context, userSnapshot) {
                  int balance = 0;

                  if (userSnapshot.hasData &&
                      userSnapshot.data!.exists) {
                    final userData =
                        userSnapshot.data!.data()
                            as Map<String, dynamic>;
                    balance =
                        userData['leaveBalance'] ?? 0;
                  }

                  return Card(
                    margin:
                        const EdgeInsets.only(bottom: 15),
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [

                          Text(
                            data['employeeName'] ??
                                "Employé",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          /// ✅ SOLDE AFFICHÉ
                          Text(
                            "Solde disponible : $balance jours",
                            style: const TextStyle(
                              fontWeight:
                                  FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            "${DateFormat('dd MMM yyyy').format(startDate)}"
                            " - "
                            "${DateFormat('dd MMM yyyy').format(endDate)}",
                          ),

                          const SizedBox(height: 8),

                          Text(
                              "Raison : ${data['reason']}"),

                          const SizedBox(height: 8),

                          Text(
                            "Statut : $status",
                            style: TextStyle(
                              color:
                                  _statusColor(status),
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          if (data['managerComment'] !=
                                  null &&
                              data['managerComment'] != '')
                            Padding(
                              padding:
                                  const EdgeInsets.only(
                                      top: 6),
                              child: Text(
                                "Commentaire : ${data['managerComment']}",
                                style: const TextStyle(
                                    color: Colors.red),
                              ),
                            ),

                          const SizedBox(height: 12),

                          if (status == 'pending')
                            Row(
                              children: [
                                ElevatedButton(
                                  onPressed: () =>
                                      approveLeave(
                                          context,
                                          doc.id),
                                  style: ElevatedButton
                                      .styleFrom(
                                    backgroundColor:
                                        Colors.green,
                                  ),
                                  child: const Text(
                                      "Approuver"),
                                ),
                                const SizedBox(width: 10),
                                ElevatedButton(
                                  onPressed: () =>
                                      rejectLeave(
                                          context,
                                          doc.id),
                                  style: ElevatedButton
                                      .styleFrom(
                                    backgroundColor:
                                        Colors.red,
                                  ),
                                  child: const Text(
                                      "Rejeter"),
                                ),
                              ],
                            ),
                        ],
                      ),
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
}
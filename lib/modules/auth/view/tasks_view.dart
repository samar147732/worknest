import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../controller/employee_task_controller.dart';
import '../model/task_model.dart';

class EmployeeTasksView extends StatelessWidget {
  final String uid;

  EmployeeTasksView({super.key, required this.uid});

  final EmployeeTaskController _controller =
      EmployeeTaskController();

  Color priorityColor(String priority) {
    switch (priority) {
      case "Haute":
        return Colors.red;
      case "Moyenne":
        return Colors.orange;
      case "Basse":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Color statusColor(String status) {
    switch (status) {
      case "En cours":
        return Colors.orange;
      case "Terminée":
        return Colors.green;
      case "En attente":
        return Colors.blueAccent;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Mes Tâches"),
        backgroundColor: Colors.blueAccent,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: StreamBuilder<List<TaskModel>>(

          stream: _controller.getMyTasks(uid),

          builder: (context, snapshot) {

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  "Erreur : ${snapshot.error}",
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }

            if (!snapshot.hasData) {
              return const Center(
                  child: CircularProgressIndicator());
            }

            final tasks = snapshot.data!;

            if (tasks.isEmpty) {
              return const Center(
                child: Text("Aucune tâche pour le moment"),
              );
            }

            return ListView.builder(

              itemCount: tasks.length,

              itemBuilder: (context, index) {

                final task = tasks[index];

                final dueFormatted = task.dueDate != null
                    ? DateFormat('dd MMM yyyy', 'fr_FR')
                        .format(task.dueDate!)
                    : 'Pas de date';

                final isLate =
                    task.dueDate != null &&
                    task.dueDate!.isBefore(DateTime.now()) &&
                    task.status != "Terminée";

                return FutureBuilder<String>(

                  future: _controller
                      .getManagerName(task.managerUid),

                  builder: (context, snapMgr) {

                    final managerName =
                        snapMgr.data ?? "Chargement...";

                    return Card(

                      margin:
                          const EdgeInsets.only(bottom: 14),

                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(14),
                      ),

                      elevation: 3,

                      child: Padding(

                        padding:
                            const EdgeInsets.all(14),

                        child: Column(

                          crossAxisAlignment:
                              CrossAxisAlignment.start,

                          children: [

                            Row(

                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,

                              children: [

                                Expanded(
                                  child: Text(
                                    task.title,

                                    style:
                                        const TextStyle(
                                      fontSize: 16,
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ),

                                Container(

                                  padding:
                                      const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),

                                  decoration:
                                      BoxDecoration(

                                    color: priorityColor(
                                        task.priority),

                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),

                                  child: Text(

                                    task.priority,

                                    style:
                                        const TextStyle(

                                      color: Colors.white,

                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 6),

                            Text(task.description),

                            const SizedBox(height: 8),

                            Text("Manager: $managerName"),

                            Text("Échéance: $dueFormatted"),

                            // ✅ AJOUT ICI (sans modifier le reste)
                            if (task.revisionReason != null &&
                                task.revisionReason!.isNotEmpty)

                              Padding(

                                padding:
                                    const EdgeInsets.only(top: 6),

                                child: Container(

                                  padding:
                                      const EdgeInsets.all(8),

                                  decoration:
                                      BoxDecoration(

                                    color:
                                        Colors.red.shade50,

                                    borderRadius:
                                        BorderRadius.circular(8),

                                    border:
                                        Border.all(
                                            color: Colors.red),
                                  ),

                                  child: Column(

                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [

                                      const Text(

                                        "Correction demandée par le manager :",

                                        style: TextStyle(

                                          fontWeight:
                                              FontWeight.bold,

                                          color: Colors.red,
                                        ),
                                      ),

                                      const SizedBox(height: 4),

                                      Text(

                                        task.revisionReason!,

                                        style: const TextStyle(
                                            color: Colors.red),
                                      ),

                                    ],
                                  ),
                                ),
                              ),

                            if (isLate)

                              const Padding(

                                padding:
                                    EdgeInsets.only(top: 4),

                                child: Text(

                                  "⚠ En retard",

                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight:
                                          FontWeight.bold),
                                ),
                              ),

                            const SizedBox(height: 10),

                            DropdownButtonFormField<String>(

                              value: task.status == "En attente"
                                  ? "En cours"
                                  : task.status,

                              items: [
                                "En cours",
                                "Terminée"
                              ]

                                  .map(

                                    (s) =>
                                        DropdownMenuItem<String>(

                                      value: s,

                                      child: Text(s),
                                    ),
                                  )

                                  .toList(),

                              onChanged:
                                  (newStatus) async {

                                if (newStatus != null &&
                                    newStatus != task.status) {

                                  await _controller
                                      .updateTaskStatus(
                                          task.id,
                                          newStatus);

                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(

                                    const SnackBar(

                                      content: Text(
                                          "Statut mis à jour"),
                                    ),
                                  );
                                }
                              },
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
      ),
    );
  }
}
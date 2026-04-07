import 'package:flutter/material.dart';
import '../controller/admin_departments_controller.dart';
import '../model/admin_department_model.dart';

class AdminDepartmentsView extends StatefulWidget {
  const AdminDepartmentsView({super.key});

  @override
  State<AdminDepartmentsView> createState() => _AdminDepartmentsViewState();
}

class _AdminDepartmentsViewState extends State<AdminDepartmentsView> {
  final controller = AdminDepartmentsController();
  final TextEditingController nameController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestion des départements"),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateDialog,
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: StreamBuilder<List<AdminDepartmentModel>>(
          stream: controller.getDepartments(),
          builder: (context, deptSnapshot) {
            if (!deptSnapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final departments = deptSnapshot.data!;
            if (departments.isEmpty) {
              return const Center(child: Text("Aucun département"));
            }

            // 🔹 Stream unique pour tous les utilisateurs
            return StreamBuilder<List<Map<String, dynamic>>>(
              stream: controller.getAllUsers(),
              builder: (context, userSnapshot) {
                final users = userSnapshot.data ?? [];

                // 🔹 Calculer le nombre d'employés par département
                Map<String, int> employeeCount = {};
                for (var dept in departments) {
                  employeeCount[dept.id] =
                      users.where((u) => u['departmentId'] == dept.id).length;
                }

                return ListView.builder(
                  itemCount: departments.length,
                  itemBuilder: (context, index) {
                    final dept = departments[index];
                    final count = employeeCount[dept.id] ?? 0;

                    return Card(
                      child: ListTile(
                        title: Text(dept.name),
                        subtitle: Text("$count employé(s)"),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == "edit") {
                              _showEditDialog(dept);
                            } else if (value == "delete") {
                              _confirmDelete(dept.id);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: "edit",
                              child: Text("Modifier"),
                            ),
                            PopupMenuItem(
                              value: "delete",
                              child: Text(
                                "Supprimer",
                                style: TextStyle(color: Colors.red),
                              ),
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

  // ================= CREATE =================
  void _showCreateDialog() {
    nameController.clear();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Créer département"),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: "Nom du département",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () async {
              await controller.createDepartment(nameController.text);
              Navigator.pop(context);
            },
            child: const Text("Créer"),
          ),
        ],
      ),
    );
  }

  // ================= EDIT =================
  void _showEditDialog(AdminDepartmentModel dept) {
    nameController.text = dept.name;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Modifier département"),
        content: TextField(
          controller: nameController,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () async {
              await controller.updateDepartment(dept.id, nameController.text);
              Navigator.pop(context);
            },
            child: const Text("Enregistrer"),
          ),
        ],
      ),
    );
  }

  // ================= DELETE =================
  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Confirmation"),
        content: const Text("Supprimer ce département ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await controller.deleteDepartment(id);
              Navigator.pop(context);
            },
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );
  }
}
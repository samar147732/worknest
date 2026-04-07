import 'package:flutter/material.dart';
import '../controller/admin_users_controller.dart';
import '../controller/admin_departments_controller.dart';
import '../model/admin_user_model.dart';
import '../model/admin_department_model.dart';

class AdminUsersView extends StatefulWidget {
  const AdminUsersView({super.key});

  @override
  State<AdminUsersView> createState() =>
      _AdminUsersViewState();
}

class _AdminUsersViewState
    extends State<AdminUsersView> {

  final AdminUsersController controller =
      AdminUsersController();

  final AdminDepartmentsController
      departmentsController =
          AdminDepartmentsController();

  final TextEditingController nameController =
      TextEditingController();
  final TextEditingController emailController =
      TextEditingController();

  String selectedRole = "employee";
  AdminDepartmentModel? selectedDepartment;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestion des utilisateurs"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            /// HEADER
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Utilisateurs",
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),
                ElevatedButton(
                  onPressed: _showCreateDialog,
                  child:
                      const Text("Nouvel utilisateur"),
                )
              ],
            ),

            const SizedBox(height: 20),

            /// LISTE USERS
            Expanded(
              child: StreamBuilder<
                  List<AdminUserModel>>(
                stream: controller.getUsers(),
                builder: (context, snapshot) {

                  if (!snapshot.hasData) {
                    return const Center(
                        child:
                            CircularProgressIndicator());
                  }

                  final users = snapshot.data!;

                  if (users.isEmpty) {
                    return const Center(
                        child:
                            Text("Aucun utilisateur"));
                  }

                  return ListView.builder(
                    itemCount: users.length,
                    itemBuilder: (context, index) {

                      final user = users[index];

                      return Card(
                        child: ListTile(
                          title: Text(user.name),
                          subtitle: Text(
                              "Département: ${user.departmentName}"),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () =>
                                _showEditDialog(user),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  // ================= CREATE =================

  void _showCreateDialog() {

    nameController.clear();
    emailController.clear();
    selectedRole = "employee";
    selectedDepartment = null;

    showDialog(
      context: context,
      builder: (_) {

        return StreamBuilder<
            List<AdminDepartmentModel>>(
          stream:
              departmentsController.getDepartments(),
          builder: (context, snapshot) {

            if (!snapshot.hasData) {
              return const AlertDialog(
                content:
                    CircularProgressIndicator(),
              );
            }

            final departments =
                snapshot.data!;

            return AlertDialog(
              title: const Text(
                  "Créer utilisateur"),
              content:
                  SingleChildScrollView(
                child: Column(
                  children: [

                    TextField(
                      controller:
                          nameController,
                      decoration:
                          const InputDecoration(
                              labelText:
                                  "Nom"),
                    ),

                    TextField(
                      controller:
                          emailController,
                      decoration:
                          const InputDecoration(
                              labelText:
                                  "Email"),
                    ),

                    const SizedBox(height: 15),

                    DropdownButtonFormField<
                        AdminDepartmentModel>(
                      value: selectedDepartment,
                      hint: const Text(
                          "Sélectionner département"),
                      items:
                          departments.map((dept) {
                        return DropdownMenuItem(
                          value: dept,
                          child: Text(dept.name),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          selectedDepartment =
                              val;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [

                TextButton(
                    onPressed: () =>
                        Navigator.pop(context),
                    child:
                        const Text("Annuler")),

                ElevatedButton(
                  onPressed: () async {

                    if (selectedDepartment ==
                        null) return;

                    final newUser =
                        AdminUserModel(
                      uid: "",
                      name:
                          nameController.text
                              .trim(),
                      email:
                          emailController.text
                              .trim(),
                      role: selectedRole,
                      departmentId:
                          selectedDepartment!
                              .id,
                      departmentName:
                          selectedDepartment!
                              .name,
                      points: 0,
                      leaveBalance: 20,
                      skills: [],
                    );

                    await controller
                        .createUser(
                            newUser);

                    Navigator.pop(context);
                  },
                  child:
                      const Text("Créer"),
                )
              ],
            );
          },
        );
      },
    );
  }

  // ================= EDIT =================

  void _showEditDialog(
      AdminUserModel user) {

    nameController.text = user.name;
    emailController.text = user.email;

    showDialog(
      context: context,
      builder: (_) {

        return StreamBuilder<
            List<AdminDepartmentModel>>(
          stream:
              departmentsController.getDepartments(),
          builder: (context, snapshot) {

            if (!snapshot.hasData) {
              return const AlertDialog(
                content:
                    CircularProgressIndicator(),
              );
            }

            final departments =
                snapshot.data!;

            selectedDepartment =
                departments.firstWhere(
              (d) =>
                  d.id ==
                  user.departmentId,
              orElse: () =>
                  departments.first,
            );

            return AlertDialog(
              title: const Text(
                  "Modifier utilisateur"),
              content:
                  SingleChildScrollView(
                child: Column(
                  children: [

                    TextField(
                      controller:
                          nameController,
                    ),

                    TextField(
                      controller:
                          emailController,
                    ),

                    const SizedBox(height: 15),

                    DropdownButtonFormField<
                        AdminDepartmentModel>(
                      value:
                          selectedDepartment,
                      items:
                          departments.map((dept) {
                        return DropdownMenuItem(
                          value: dept,
                          child: Text(dept.name),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          selectedDepartment =
                              val;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [

                TextButton(
                    onPressed: () =>
                        Navigator.pop(context),
                    child:
                        const Text("Annuler")),

                ElevatedButton(
                  onPressed: () async {

                    final updatedUser =
                        user.copyWith(
                      name:
                          nameController.text
                              .trim(),
                      email:
                          emailController.text
                              .trim(),
                      departmentId:
                          selectedDepartment!
                              .id,
                      departmentName:
                          selectedDepartment!
                              .name,
                    );

                    await controller
                        .updateUser(
                            updatedUser);

                    Navigator.pop(context);
                  },
                  child:
                      const Text("Enregistrer"),
                )
              ],
            );
          },
        );
      },
    );
  }
}
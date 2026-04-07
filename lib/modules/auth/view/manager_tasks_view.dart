import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ManagerTasksView extends StatefulWidget {
  final String uid; // UID du manager
  const ManagerTasksView({super.key, required this.uid});

  @override
  State<ManagerTasksView> createState() => _ManagerTasksViewState();
}

class _ManagerTasksViewState extends State<ManagerTasksView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String? selectedEmployee;
  String selectedPriority = "Moyenne";
  DateTime? selectedDate;

  Future<void> addTask() async {
    if (!_formKey.currentState!.validate() ||
        selectedEmployee == null ||
        selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs")),
      );
      return;
    }

    await FirebaseFirestore.instance.collection('tasks').add({
      'title': _titleController.text,
      'description': _descController.text,
      'assignedTo': selectedEmployee,
      'priority': selectedPriority,
      'managerUid': widget.uid,
      'status': 'En attente',
      'dueDate': Timestamp.fromDate(selectedDate!),
      'createdAt': Timestamp.now(),
    });

    _titleController.clear();
    _descController.clear();

    setState(() {
      selectedEmployee = null;
      selectedDate = null;
      selectedPriority = "Moyenne";
    });
  }

  // ✅ AJOUT SEULEMENT CETTE FONCTION
  Future<void> reopenTask(String taskId) async {

    TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {

        return AlertDialog(
          title: const Text("Remettre la tâche en cours"),

          content: TextField(
            controller: reasonController,
            decoration: const InputDecoration(
              labelText: "Raison",
              hintText: "Pourquoi la tâche n'est pas correcte ?",
            ),
            maxLines: 3,
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Annuler"),
            ),

            ElevatedButton(
              onPressed: () async {

                if(reasonController.text.isEmpty){
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Veuillez saisir une raison"),
                    ),
                  );
                  return;
                }

                await FirebaseFirestore.instance
                    .collection('tasks')
                    .doc(taskId)
                    .update({

                  'status': 'En cours',
                  'revisionReason': reasonController.text,
                  'reopenedAt': Timestamp.now(),

                });

                Navigator.pop(context);
              },

              child: const Text("Confirmer"),
            ),

          ],
        );
      },
    );
  }

  Future<void> pickDate() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365)),
    );

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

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

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Tâches"),
        backgroundColor: Colors.blueAccent,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            ExpansionTile(
              title: const Text(
                "Nouvelle tâche",
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),

              children: [

                Card(
                  elevation: 3,

                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),

                  child: Padding(
                    padding: const EdgeInsets.all(16),

                    child: Form(
                      key: _formKey,

                      child: Column(
                        children: [

                          TextFormField(
                            controller: _titleController,

                            decoration: const InputDecoration(
                                labelText: 'Titre de la tâche'),

                            validator: (val) =>
                            val == null || val.isEmpty
                                ? 'Obligatoire'
                                : null,
                          ),

                          const SizedBox(height: 12),

                          TextFormField(
                            controller: _descController,

                            decoration: const InputDecoration(
                                labelText: 'Description'),

                            validator: (val) =>
                            val == null || val.isEmpty
                                ? 'Obligatoire'
                                : null,

                            maxLines: 3,
                          ),

                          const SizedBox(height: 12),

                          StreamBuilder<QuerySnapshot>(

                            stream: FirebaseFirestore.instance
                                .collection('users')
                                .where('role', isEqualTo: 'employee')
                                .snapshots(),

                            builder: (context, snapshot) {

                              if (!snapshot.hasData) {
                                return const CircularProgressIndicator();
                              }

                              final employees =
                                  snapshot.data!.docs;

                              return DropdownButtonFormField<String>(

                                value: selectedEmployee,

                                items: employees.map((doc) {

                                  final data =
                                  doc.data()
                                  as Map<String, dynamic>;

                                  return DropdownMenuItem<String>(
                                    value: doc.id,

                                    child: Text(
                                        data['name'] ?? 'Employé'),
                                  );

                                }).toList(),

                                onChanged: (val) =>
                                    setState(() =>
                                    selectedEmployee = val),

                                decoration: const InputDecoration(
                                    labelText: 'Assigner à'),
                              );
                            },
                          ),

                          const SizedBox(height: 12),

                          DropdownButtonFormField<String>(

                            value: selectedPriority,

                            items: ["Basse", "Moyenne", "Haute"]
                                .map((p) =>
                                DropdownMenuItem(
                                    value: p,
                                    child: Text(p)))
                                .toList(),

                            onChanged: (val) =>
                                setState(() =>
                                selectedPriority = val!),

                            decoration: const InputDecoration(
                                labelText: 'Priorité'),
                          ),

                          const SizedBox(height: 12),

                          Row(
                            children: [

                              Expanded(
                                child: Text(
                                    selectedDate == null
                                        ? 'Date d’échéance'
                                        : 'Échéance: ${DateFormat('dd/MM/yyyy').format(selectedDate!)}'
                                ),
                              ),

                              ElevatedButton(
                                  onPressed: pickDate,
                                  child: const Text("Choisir date")),
                            ],
                          ),

                          const SizedBox(height: 12),

                          ElevatedButton(

                            onPressed: addTask,

                            style: ElevatedButton.styleFrom(
                                backgroundColor:
                                Colors.blueAccent),

                            child: const Text("Créer"),
                          ),

                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Mes tâches",
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(

              child: StreamBuilder<QuerySnapshot>(

                stream: FirebaseFirestore.instance
                    .collection('tasks')
                    .where('managerUid',
                    isEqualTo: widget.uid)
                    .orderBy('createdAt',
                    descending: true)
                    .snapshots(),

                builder: (context, snapshot) {

                  if (!snapshot.hasData) {
                    return const Center(
                        child:
                        CircularProgressIndicator());
                  }

                  final tasks = snapshot.data!.docs;

                  if (tasks.isEmpty) {
                    return const Center(
                        child: Text(
                            "Aucune tâche pour le moment"));
                  }

                  return ListView.builder(

                    itemCount: tasks.length,

                    itemBuilder: (context, index) {

                      final data =
                      tasks[index].data()
                      as Map<String, dynamic>;

                      final due = data['dueDate'] != null
                          ? DateFormat('dd/MM/yyyy')
                          .format(
                          (data['dueDate']
                          as Timestamp)
                              .toDate())
                          : 'Pas de date';

                      return Card(

                        margin:
                        const EdgeInsets.only(bottom: 12),

                        shape:
                        RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(12)),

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
                                MainAxisAlignment
                                    .spaceBetween,

                                children: [

                                  Expanded(
                                    child: Text(

                                      data['title'] ?? '',

                                      style:
                                      const TextStyle(
                                          fontSize: 17,
                                          fontWeight:
                                          FontWeight.bold),
                                    ),
                                  ),

                                  Container(

                                    padding:
                                    const EdgeInsets
                                        .symmetric(
                                        horizontal: 8,
                                        vertical: 4),

                                    decoration:
                                    BoxDecoration(

                                      color: priorityColor(
                                          data['priority'] ??
                                              ''),

                                      borderRadius:
                                      BorderRadius
                                          .circular(12),
                                    ),

                                    child: Text(

                                      data['priority'] ?? '',

                                      style:
                                      const TextStyle(
                                          color: Colors.white,
                                          fontWeight:
                                          FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              Text(data['description'] ?? ''),

                              const SizedBox(height: 6),

                              Text('Échéance: $due'),

                              const SizedBox(height: 4),

                              Text(
                                  'Statut: ${data['status'] ?? ''}'),

                              // ✅ AJOUT BOUTON SI TERMINÉE
                              if(data['status']=="Terminée")

                                Column(

                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,

                                  children: [

                                    const SizedBox(height:8),

                                    ElevatedButton(

                                      onPressed: (){
                                        reopenTask(
                                            tasks[index].id);
                                      },

                                      style:
                                      ElevatedButton.styleFrom(
                                          backgroundColor:
                                          Colors.red),

                                      child: const Text(
                                          "Remettre en cours"),
                                    ),

                                    if(data['revisionReason']!=null)

                                      Text(
                                        "Raison: ${data['revisionReason']}",

                                        style:
                                        const TextStyle(
                                            color: Colors.red),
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
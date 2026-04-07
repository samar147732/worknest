import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ManagerEmployeesView extends StatefulWidget {
  final String uid;

  const ManagerEmployeesView({super.key, required this.uid});

  @override
  State<ManagerEmployeesView> createState() =>
      _ManagerEmployeesViewState();
}

class _ManagerEmployeesViewState
    extends State<ManagerEmployeesView> {

  // ✅ AJOUT recherche
  TextEditingController searchController =
      TextEditingController();

  String searchText = "";

  @override
  Widget build(BuildContext context) {

    final today =
        DateTime.now().toIso8601String().split('T').first;

    final now = DateTime.now();

    final firstDay =
        DateFormat('yyyy-MM-01').format(now);

    final lastDay = DateFormat('yyyy-MM-dd')
        .format(DateTime(now.year, now.month + 1, 0));

    return Scaffold(

      appBar: AppBar(
        title: const Text("Employés"),
      ),

      body: StreamBuilder<QuerySnapshot>(

        stream: FirebaseFirestore.instance
            .collection('users')
            .snapshots(),

        builder: (context, userSnapshot) {

          if (!userSnapshot.hasData) {
            return const Center(
                child: CircularProgressIndicator());
          }

          // ✅ FILTRAGE
          final users = userSnapshot.data!.docs
              .where((user) {

            final data =
                user.data() as Map<String, dynamic>;

            final name =
                (data['name'] ?? "")
                    .toString()
                    .toLowerCase();

            return name.contains(
                searchText.toLowerCase());

          }).toList();

          return StreamBuilder<QuerySnapshot>(

            stream: FirebaseFirestore.instance
                .collection('work_modes')
                .where('day',
                    isGreaterThanOrEqualTo:
                        firstDay)
                .where('day',
                    isLessThanOrEqualTo:
                        lastDay)
                .snapshots(),

            builder: (context, modeSnapshot) {

              Map<String, String> todayModes = {};

              Map<String, List<String>>
                  monthlyModes = {};

              if (modeSnapshot.hasData) {

                for (var doc
                    in modeSnapshot.data!.docs) {

                  final data = doc.data()
                      as Map<String, dynamic>;

                  final userId = data['uid'];

                  final mode = data['mode'];

                  final day = data['day'];

                  if (day == today) {
                    todayModes[userId] = mode;
                  }

                  monthlyModes
                      .putIfAbsent(
                          userId, () => [])
                      .add(mode);
                }
              }

              int totalWFH = 0;
              int totalWFO = 0;

              todayModes.forEach((_, mode) {

                if (mode == "WFH") totalWFH++;

                if (mode == "WFO") totalWFO++;
              });

              int totalEmployees =
                  users.length;

              int notDefined =
                  totalEmployees -
                      todayModes.length;

              return SingleChildScrollView(

                padding:
                    const EdgeInsets.all(16),

                child: Column(

                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    // ✅ BARRE RECHERCHE
                    TextField(

                      controller:
                          searchController,

                      decoration:
                          InputDecoration(

                        hintText:
                            "Rechercher employé",

                        prefixIcon:
                            const Icon(
                                Icons.search),

                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius
                                  .circular(10),
                        ),
                      ),

                      onChanged: (value) {

                        setState(() {

                          searchText = value;

                        });
                      },
                    ),

                    const SizedBox(height:20),

                    const Text(
                      "Statut aujourd'hui",
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight:
                              FontWeight.bold),
                    ),

                    const SizedBox(height: 12),

                    Row(

                      children: [

                        _globalCard(
                            "WFH",
                            totalWFH,
                            Colors.green),

                        const SizedBox(width: 12),

                        _globalCard(
                            "WFO",
                            totalWFO,
                            Colors.blue),

                        const SizedBox(width: 12),

                        _globalCard(
                            "Non défini",
                            notDefined,
                            Colors.grey),
                      ],
                    ),

                    const SizedBox(height: 30),

                    const Text(
                      "Liste des employés",
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight:
                              FontWeight.bold),
                    ),

                    const SizedBox(height: 20),

                    ...users.map((user) {

                      final data =
                          user.data()
                          as Map<String, dynamic>;

                      final userId =
                          user.id;

                      final modeToday =
                          todayModes[userId];

                      final monthList =
                          monthlyModes[userId] ?? [];

                      int wfhMonth =
                          monthList
                              .where((m) =>
                                  m == "WFH")
                              .length;

                      int wfoMonth =
                          monthList
                              .where((m) =>
                                  m == "WFO")
                              .length;

                      return _employeeCard(

                        userId,
                        data,
                        modeToday,
                        wfhMonth,
                        wfoMonth,

                      );

                    }).toList(),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _employeeCard(
    String userId,
    Map<String, dynamic> data,
    String? modeToday,
    int wfhMonth,
    int wfoMonth,
  ) {

    Color bgColor =
        Colors.grey.shade200;

    IconData icon =
        Icons.help_outline;

    String label =
        "Non défini";

    if (modeToday == "WFH") {

      bgColor =
          Colors.green.shade100;

      icon = Icons.home;

      label = "WFH";

    } else if (modeToday == "WFO") {

      bgColor =
          Colors.blue.shade100;

      icon =
          Icons.apartment;

      label = "WFO";
    }

    return Card(

      margin:
          const EdgeInsets.only(bottom: 20),

      child: Padding(

        padding:
            const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            Text(
              data['name'] ?? "",

              style: const TextStyle(
                  fontSize: 18,
                  fontWeight:
                      FontWeight.bold),
            ),

            Text(data['email'] ?? ""),

            Text(data['department'] ?? ""),

            const SizedBox(height: 10),

            Container(

              padding:
                  const EdgeInsets.all(8),

              decoration:
                  BoxDecoration(

                color: bgColor,

                borderRadius:
                    BorderRadius.circular(8),
              ),

              child: Row(

                children: [

                  Icon(icon),

                  const SizedBox(width: 8),

                  Text(
                      "Aujourd'hui : $label"),
                ],
              ),
            ),

            const SizedBox(height: 10),

            Row(

              children: [

                Chip(
                  label:
                      Text("WFH mois: $wfhMonth"),
                  backgroundColor:
                      Colors.green.shade50,
                ),

                const SizedBox(width: 10),

                Chip(
                  label:
                      Text("WFO mois: $wfoMonth"),
                  backgroundColor:
                      Colors.blue.shade50,
                ),
              ],
            ),

            const SizedBox(height: 10),

            StreamBuilder<QuerySnapshot>(

              stream: FirebaseFirestore
                  .instance
                  .collection('tasks')
                  .where('assignedTo',
                      isEqualTo: userId)
                  .snapshots(),

              builder: (context, snapshot) {

                int totalTasks = 0;

                if (snapshot.hasData) {

                  totalTasks =
                      snapshot.data!.docs.length;
                }

                return Text(
                    "Tâches : $totalTasks");
              },
            ),

            const SizedBox(height: 6),

            StreamBuilder<QuerySnapshot>(

              stream: FirebaseFirestore
                  .instance
                  .collection('ideas')
                  .where('author',
                      isEqualTo: userId)
                  .snapshots(),

              builder: (context, snapshot) {

                int totalIdeas = 0;

                if (snapshot.hasData) {

                  totalIdeas =
                      snapshot.data!.docs.length;
                }

                return Text(
                    "Idées : $totalIdeas");
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _globalCard(
      String title,
      int value,
      Color color) {

    return Expanded(

      child: Card(

        color: color.withOpacity(0.1),

        child: Padding(

          padding:
              const EdgeInsets.all(16),

          child: Column(

            children: [

              Text(

                "$value",

                style: TextStyle(
                    fontSize: 22,
                    fontWeight:
                        FontWeight.bold,
                    color: color),
              ),

              Text(title),
            ],
          ),
        ),
      ),
    );
  }
}
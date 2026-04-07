import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class WorkModeView extends StatefulWidget {
  final String uid;
  const WorkModeView({super.key, required this.uid});

  @override
  State<WorkModeView> createState() => _WorkModeViewState();
}

class _WorkModeViewState extends State<WorkModeView> {
  DateTime now = DateTime.now();
  Set<DateTime> selectedDays = {};
  bool loading = false;

  bool isWeekend(DateTime date) {
    return date.weekday == DateTime.saturday ||
        date.weekday == DateTime.sunday;
  }

  String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  void toggleDay(DateTime date) {
    if (isWeekend(date)) return;

    setState(() {
      if (selectedDays.any((d) => isSameDay(d, date))) {
        selectedDays.removeWhere((d) => isSameDay(d, date));
      } else {
        selectedDays.add(date);
      }
    });
  }

  void selectFullWeek(DateTime reference) {
    final startOfWeek =
        reference.subtract(Duration(days: reference.weekday - 1));

    Set<DateTime> weekDays = {};

    for (int i = 0; i < 5; i++) {
      final day = startOfWeek.add(Duration(days: i));
      weekDays.add(DateTime(day.year, day.month, day.day));
    }

    setState(() {
      selectedDays = weekDays;
    });
  }

  void selectFullMonth() {
    final firstDay = DateTime(now.year, now.month, 1);
    final lastDay = DateTime(now.year, now.month + 1, 0);

    Set<DateTime> monthDays = {};

    for (int i = 0; i <= lastDay.difference(firstDay).inDays; i++) {
      final day = firstDay.add(Duration(days: i));
      if (!isWeekend(day)) {
        monthDays.add(DateTime(day.year, day.month, day.day));
      }
    }

    setState(() {
      selectedDays = monthDays;
    });
  }

  Future<void> setMode(String mode) async {
    if (selectedDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sélectionnez au moins une date")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      for (var date in selectedDays) {
        final dayKey = formatDate(date);

        await FirebaseFirestore.instance
            .collection('work_modes')
            .doc('${widget.uid}-$dayKey')
            .set({
          'uid': widget.uid,
          'mode': mode,
          'day': dayKey,
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text("Mode appliqué pour ${selectedDays.length} jour(s)"),
        ),
      );

      setState(() => selectedDays.clear());
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur lors de la mise à jour")),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  void prevMonth() {
    setState(() {
      now = DateTime(now.year, now.month - 1, 1);
      selectedDays.clear();
    });
  }

  void nextMonth() {
    setState(() {
      now = DateTime(now.year, now.month + 1, 1);
      selectedDays.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);

    final dayNames = ["Lun", "Mar", "Mer", "Jeu", "Ven", "Sam", "Dim"];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mode de Travail"),
        backgroundColor: Colors.blueAccent,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// Navigation Mois
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: prevMonth,
                ),
                Text(
                  DateFormat('MMMM yyyy', 'fr').format(now),
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: nextMonth,
                ),
              ],
            ),

            const SizedBox(height: 10),

            /// Nom des jours
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: dayNames
                  .map((name) => Expanded(
                        child: Center(
                          child: Text(
                            name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ))
                  .toList(),
            ),

            const SizedBox(height: 6),

            /// Calendrier avec Firestore
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('work_modes')
                    .where('uid', isEqualTo: widget.uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data?.docs ?? [];
                  final Map<String, String> modesByDay = {};

                  for (var d in docs) {
                    modesByDay[d['day']] = d['mode'];
                  }

                  return GridView.builder(
                    itemCount: daysInMonth + firstDayOfMonth.weekday - 1,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 6,
                    ),
                    itemBuilder: (context, index) {
                      if (index < firstDayOfMonth.weekday - 1) {
                        return const SizedBox(); // cases vides avant le 1er jour
                      }

                      final day = index - (firstDayOfMonth.weekday - 2);
                      final date = DateTime(now.year, now.month, day);
                      final dayKey = formatDate(date);

                      final isSelected = selectedDays
                          .any((d) => isSameDay(d, date));

                      final weekend = isWeekend(date);
                      final mode = modesByDay[dayKey];

                      Color bgColor = Colors.white;

                      if (weekend) {
                        bgColor = Colors.grey.shade300;
                      } else if (isSelected) {
                        bgColor = Colors.orangeAccent;
                      } else if (mode == "WFH") {
                        bgColor = Colors.green.shade100;
                      } else if (mode == "WFO") {
                        bgColor = Colors.blue.shade100;
                      }

                      return GestureDetector(
                        onTap: () => toggleDay(date),
                        child: Container(
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: Colors.grey.shade400),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                day.toString(),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: weekend
                                      ? Colors.grey
                                      : Colors.black,
                                ),
                              ),
                              const SizedBox(height: 4),
                              if (!isSelected && mode == "WFH")
                                const Icon(Icons.home,
                                    color: Colors.green, size: 16),
                              if (!isSelected && mode == "WFO")
                                const Icon(Icons.apartment,
                                    color: Colors.blue, size: 16),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            /// Boutons mode
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green),
                  onPressed:
                      loading ? null : () => setMode("WFH"),
                  icon: const Icon(Icons.home),
                  label: const Text("WFH"),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue),
                  onPressed:
                      loading ? null : () => setMode("WFO"),
                  icon: const Icon(Icons.apartment),
                  label: const Text("WFO"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

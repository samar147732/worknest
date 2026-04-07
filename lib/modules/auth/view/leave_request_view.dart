import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../controller/leave_controller.dart';
import '../model/leave_model.dart';

class LeaveRequestView extends StatefulWidget {
  final String uid;
  const LeaveRequestView({super.key, required this.uid});

  @override
  State<LeaveRequestView> createState() => _LeaveRequestViewState();
}

class _LeaveRequestViewState extends State<LeaveRequestView> {
  final LeaveController _controller = LeaveController();
  final TextEditingController _reasonController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  List<DateTime> _selectedDates = [];
  bool _submitting = false;

  Future<void> _deleteLeave(String leaveId) async {
    await LeaveModel.deleteLeave(leaveId);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Demande supprimée")),
    );
  }

  Future<void> _pickDates(BuildContext context) async {
    final result = await showDialog<List<DateTime>>(
      context: context,
      builder: (_) => const CalendarSelectionDialog(),
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        _selectedDates = result..sort();
        _startDate = _selectedDates.first;
        _endDate = _selectedDates.last;
      });
    }
  }

  Future<void> _submitLeave() async {
    if (_reasonController.text.isEmpty ||
        _startDate == null ||
        _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs")),
      );
      return;
    }

    setState(() => _submitting = true);

    try {
      await _controller.submitLeave(
        uid: widget.uid,
        reason: _reasonController.text,
        startDate: _startDate!,
        endDate: _endDate!,
      );

      _reasonController.clear();

      setState(() {
        _startDate = null;
        _endDate = null;
        _selectedDates.clear();
        _submitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Demande envoyée")),
      );
    } catch (e) {
      setState(() => _submitting = false);
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green.shade100;
      case 'rejected':
        return Colors.red.shade100;
      default:
        return Colors.orange.shade100;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Congés")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            /// 🔵 SOLDE
            StreamBuilder<int>(
              stream: _controller.getBalance(widget.uid),
              builder: (context, snapshot) {
                final balance = snapshot.data ?? 0;
                return Card(
                  color: Colors.blue.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      "$balance jours restants",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            /// 🟢 FORMULAIRE
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [

                    ElevatedButton(
                      onPressed: () => _pickDates(context),
                      child: Text(
                        _startDate == null
                            ? "Choisir dates"
                            : "${DateFormat('dd/MM/yyyy').format(_startDate!)}"
                              " - "
                              "${DateFormat('dd/MM/yyyy').format(_endDate!)}",
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: _reasonController,
                      decoration: const InputDecoration(
                        labelText: "Raison",
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 12),

                    ElevatedButton(
                      onPressed: _submitting ? null : _submitLeave,
                      child: _submitting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Soumettre"),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// 🟡 LISTE
            Expanded(
              child: StreamBuilder<List<LeaveModel>>(
                stream: _controller.getMyLeaves(widget.uid),
                builder: (context, snapshot) {
                  final leaves = snapshot.data ?? [];

                  if (leaves.isEmpty) {
                    return const Center(child: Text("Aucune demande"));
                  }

                  return ListView.builder(
                    itemCount: leaves.length,
                    itemBuilder: (context, index) {
                      final leave = leaves[index];

                      return Card(
                        color: _statusColor(leave.status),
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(
                            "${DateFormat('dd MMM yyyy').format(leave.startDate)}"
                            " - "
                            "${DateFormat('dd MMM yyyy').format(leave.endDate)}",
                          ),
                          subtitle: Text(
                            "Statut: ${leave.status} • ${leave.totalDays} jours",
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text("Confirmation"),
                                  content: const Text(
                                      "Voulez-vous supprimer cette demande ?"),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context),
                                      child: const Text("Annuler"),
                                    ),
                                    ElevatedButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        _deleteLeave(leave.id);
                                      },
                                      child: const Text("Supprimer"),
                                    ),
                                  ],
                                ),
                              );
                            },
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

/// =====================================================
/// 🔥 CALENDAR DIALOG (BIEN SÉPARÉ)
/// =====================================================

class CalendarSelectionDialog extends StatefulWidget {
  const CalendarSelectionDialog({super.key});

  @override
  State<CalendarSelectionDialog> createState() =>
      _CalendarSelectionDialogState();
}

class _CalendarSelectionDialogState
    extends State<CalendarSelectionDialog> {

  final Set<DateTime> _selectedDays = {};
  DateTime _focusedDay = DateTime.now();

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Sélectionner les jours"),
      content: SizedBox(
        width: double.maxFinite,
        height: 400,
        child: TableCalendar(
          firstDay: DateTime(2024),
          lastDay: DateTime(2100),
          focusedDay: _focusedDay,
          selectedDayPredicate: (day) =>
              _selectedDays.any((d) => _isSameDay(d, day)),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _focusedDay = focusedDay;
              if (_selectedDays
                  .any((d) => _isSameDay(d, selectedDay))) {
                _selectedDays.removeWhere(
                    (d) => _isSameDay(d, selectedDay));
              } else {
                _selectedDays.add(selectedDay);
              }
            });
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Annuler"),
        ),
        ElevatedButton(
          onPressed: () =>
              Navigator.pop(context, _selectedDays.toList()),
          child: const Text("Confirmer"),
        ),
      ],
    );
  }
}
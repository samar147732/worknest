import 'package:flutter/material.dart';
import 'package:worknest/modules/auth/view/manager_dashboard_view.dart';
import 'package:worknest/modules/auth/view/manager_employees_view.dart';
import 'package:worknest/modules/auth/view/manager_tasks_view.dart';
import 'package:worknest/modules/auth/view/manager_leaves_view.dart';
import 'package:worknest/modules/auth/view/manager_ideas_view.dart';
import 'package:worknest/modules/auth/view/manager_profile_view.dart'; // ✅ AJOUT

class ManagerShell extends StatefulWidget {
  final String uid;

  const ManagerShell({super.key, required this.uid});

  @override
  State<ManagerShell> createState() => _ManagerShellState();
}

class _ManagerShellState extends State<ManagerShell> {
  int selectedIndex = 0;
  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();

    pages = [
      ManagerDashboardView(uid: widget.uid),
      ManagerEmployeesView(uid: widget.uid),
      ManagerTasksView(uid: widget.uid),
      ManagerLeavesView(uid: widget.uid),
      ManagerIdeasView(uid: widget.uid),
      ManagerProfileView(), // ✅ AJOUT
    ];
  }

  void onItemTapped(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.indigo,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            label: "Employés",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.check_box_outlined),
            label: "Tâches",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            label: "Congés",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.lightbulb_outline),
            label: "Idées",
          ),
          BottomNavigationBarItem( // ✅ AJOUT
            icon: Icon(Icons.person_outline),
            label: "Profil",
          ),
        ],
      ),
    );
  }
}

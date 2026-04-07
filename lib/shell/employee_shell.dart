import 'package:flutter/material.dart';
import 'package:worknest/modules/auth/view/dashboard_view.dart';
import 'package:worknest/modules/auth/view/ideas_view.dart';
import 'package:worknest/modules/auth/view/leave_request_view.dart';
import 'package:worknest/modules/auth/view/profile_view.dart';
import 'package:worknest/modules/auth/view/tasks_view.dart';
import 'package:worknest/modules/auth/view/work_mode_view.dart';


class EmployeeShell extends StatefulWidget {
  final String uid;

  const EmployeeShell({super.key, required this.uid});

  @override
  State<EmployeeShell> createState() => _EmployeeShellState();
}

class _EmployeeShellState extends State<EmployeeShell> {
  int selectedIndex = 0;

  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();

    pages = [
      DashboardView(uid: widget.uid),
    EmployeeTasksView(uid: widget.uid),
      WorkModeView(uid: widget.uid),
      LeaveRequestView(uid: widget.uid),
      IdeasView(uid: widget.uid),
      const ProfileView(),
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
            label: "Tableau",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.check_box_outlined),
            label: "Tâches",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home_work_outlined),
            label: "Mode",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            label: "Congés",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.lightbulb_outline),
            label: "Idées",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: "Profil",
          ),
        ],
      ),
    );
  }
}

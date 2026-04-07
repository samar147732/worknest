import 'package:flutter/material.dart';
import 'package:worknest/modules/admin/view/admin_dashboard_view.dart';
import 'package:worknest/modules/admin/view/admin_users_view.dart';
import 'package:worknest/modules/admin/view/admin_departments_view.dart';
import 'package:worknest/modules/admin/view/admin_ideas_view.dart';
import 'package:worknest/modules/admin/view/admin_leave_management_view.dart';
import 'package:worknest/modules/admin/view/admin_profile_view.dart';

class AdminShell extends StatefulWidget {
  final String uid;

  const AdminShell({super.key, required this.uid});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int selectedIndex = 0;

  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();

    pages = [
      const AdminDashboardView(),              // 0
      AdminUsersView(),                        // 1
      AdminDepartmentsView(),                  // 2
      AdminIdeasView(),                        // 3
      AdminLeaveManagementView(),               // 4
      ProfileView(),       // 5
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
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),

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
            label: "Utilisateurs",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.apartment_outlined),
            label: "Départements",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.lightbulb_outline),
            label: "Idées",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: "Congés",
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



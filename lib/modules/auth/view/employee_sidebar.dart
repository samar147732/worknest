import 'package:flutter/material.dart';

class EmployeeSidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;
  const EmployeeSidebar({super.key, required this.selectedIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final items = [
      {'icon': Icons.dashboard, 'label': 'Tableau de bord'},
      {'icon': Icons.check_box, 'label': 'Tâches'},
      {'icon': Icons.home, 'label': 'Mode travail'},
      {'icon': Icons.calendar_today, 'label': 'Congés'},
      {'icon': Icons.lightbulb, 'label': 'Idées'},
      {'icon': Icons.person, 'label': 'Profil'},
    ];

    return Container(
      width: 220,
      color: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 40),
          const Text('WorkNest', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
          const SizedBox(height: 20),
          ...List.generate(items.length, (index) {
            final item = items[index];
            final selected = selectedIndex == index;
            return ListTile(
              leading: Icon(item['icon'] as IconData, color: selected ? Colors.blue : Colors.black54),
              title: Text(item['label'] as String,
                  style: TextStyle(color: selected ? Colors.blue : Colors.black54)),
              onTap: () => onTap(index),
            );
          }),
        ],
      ),
    );
  }
}

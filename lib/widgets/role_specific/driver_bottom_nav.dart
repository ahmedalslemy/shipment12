import 'package:flutter/material.dart';

class DriverBottomNav extends StatelessWidget {
  const DriverBottomNav({super.key, required this.currentIndex});

  final int currentIndex;

  static const List<String> _routes = [
    '/driver/dashboard',
    '/driver/current-assignment',
    '/driver/assignment-history',
  ];

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      onTap: (index) {
        if (index != currentIndex) {
          Navigator.pushReplacementNamed(context, _routes[index]);
        }
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.task_alt),
          label: 'Current Assignment',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.history),
          label: 'Assignment History',
        ),
      ],
    );
  }
}

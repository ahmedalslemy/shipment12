import 'package:flutter/material.dart';

class AdminDrawer extends StatelessWidget {
  const AdminDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          AppBar(
            title: const Text('Admin Dashboard'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/admin/dashboard');
            },
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('Manage Users'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/users');
            },
          ),
          ListTile(
            leading: const Icon(Icons.directions_car),
            title: const Text('Vehicles'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/vehicles');
            },
          ),
          ListTile(
            leading: const Icon(Icons.location_city),
            title: const Text('Warehouses'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/warehouses');
            },
          ),
          ListTile(
            leading: const Icon(Icons.card_giftcard),
            title: const Text('Shipments'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/shipments');
            },
          ),
          ListTile(
            leading: const Icon(Icons.task),
            title: const Text('Assignments'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/assignments');
            },
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'settings_model.dart';

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final auth = context.read<AuthModel>();
    final users = context.watch<UsersModel>();
    final cities = users.items.map((u) => u.address.city).toSet().toList()
      ..sort();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        top: 16,
        left: 16,
        right: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Settings',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: settings.setDark,
          ),
          DropdownButtonFormField<String>(
            initialValue: settings.city,
            decoration: const InputDecoration(
              labelText: 'City filter',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('All cities')),
              ...cities.map((c) => DropdownMenuItem(value: c, child: Text(c))),
            ],
            onChanged: settings.setCity,
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
            onPressed: () {
              Navigator.of(context).pop();
              auth.logout();
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

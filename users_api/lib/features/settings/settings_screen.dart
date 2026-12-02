import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'about_screen.dart';
import 'settings_model.dart';

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  Future<void> _pickDebugHost(
    BuildContext context,
    SettingsModel settings,
  ) async {
    final controller = TextEditingController(
      text: settings.debugHost ?? Env.host,
    );
    final result = await showDialog<String?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Developer: API host'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Host (empty to reset to Env.host)',
            hintText: 'jsonplaceholder.typicode.com',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(''),
            child: const Text('Reset'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) {
      await settings.setDebugHost(result);
    }
  }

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
          const SizedBox(height: 8),
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.developer_mode),
              title: const Text('Developer: API host'),
              subtitle: Text(settings.debugHost ?? '${Env.host} (default)'),
              onTap: () => unawaited(_pickDebugHost(context, settings)),
            ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () {
              Navigator.of(context).pop();
              unawaited(
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
            onPressed: () {
              Navigator.of(context).pop();
              unawaited(auth.logout());
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

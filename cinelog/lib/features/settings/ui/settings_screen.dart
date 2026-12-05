import 'dart:io';

import 'package:cinelog/core/routes.dart';
import 'package:cinelog/features/auth/state/auth_notifier.dart';
import 'package:cinelog/features/settings/state/settings_notifier.dart';
import 'package:cinelog/features/watchlist/models/watch_status.dart';
import 'package:cinelog/features/watchlist/state/watchlist_notifier.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

/// Settings screen styled for the dark streaming interface.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
              children: [
                _buildProfileCard(context, settings),
                const SizedBox(height: 16),
                _buildPreferencesCard(context, settings),
                const SizedBox(height: 16),
                _buildAccountCard(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, SettingsNotifier settings) {
    final photoPath = settings.profilePhotoPath;
    final hasFile =
        !kIsWeb && photoPath != null && File(photoPath).existsSync();
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 26,
          backgroundImage: hasFile ? FileImage(File(photoPath)) : null,
          child: hasFile ? null : const Icon(Icons.person_rounded, size: 28),
        ),
        title: const Text('CineLog Member'),
        subtitle: const Text('Tap to update your profile avatar'),
        trailing: const Icon(Icons.photo_camera_outlined),
        onTap: () => _pickAvatar(context),
      ),
    );
  }

  Widget _buildPreferencesCard(
    BuildContext context,
    SettingsNotifier settings,
  ) {
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            title: const Text('Dark Cinema Theme'),
            subtitle: const Text('Signature near-black streaming palette'),
            value: settings.isDarkMode,
            onChanged: (v) => context.read<SettingsNotifier>().setDarkMode(v),
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('Default Watchlist Filter'),
            subtitle: Text(_labelForFilter(settings.defaultFilter)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _pickDefaultFilter(context, settings.defaultFilter),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountCard(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: const Text('About CineLog'),
            subtitle: const Text('Version, build mode & open-source licences'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(context).pushNamed(Routes.about),
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(Icons.logout_rounded, color: errorColor),
            title: Text('Sign Out', style: TextStyle(color: errorColor)),
            onTap: () => context.read<AuthNotifier>().signOut(),
          ),
        ],
      ),
    );
  }

  String _labelForFilter(String wire) {
    if (wire == 'all') {
      return 'All titles';
    }
    return WatchStatus.fromWire(wire).label;
  }

  Future<void> _pickDefaultFilter(BuildContext context, String current) async {
    final options = <(String, String)>[
      ('all', 'All titles'),
      for (final s in WatchStatus.values) (s.wireValue, s.label),
    ];
    final selected = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Default Watchlist Filter'),
        children: [
          for (final (wire, label) in options)
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(wire),
              child: Row(
                children: [
                  Icon(
                    wire == current
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Text(label),
                ],
              ),
            ),
        ],
      ),
    );
    if (selected != null && context.mounted) {
      await context.read<SettingsNotifier>().setDefaultFilter(selected);
      if (context.mounted) {
        context.read<WatchlistNotifier>().setFilter(selected);
      }
    }
  }

  Future<void> _pickAvatar(BuildContext context) async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Local avatar storage is available on mobile devices.'),
        ),
      );
      return;
    }
    final status = await Permission.photos.request();
    if (status.isPermanentlyDenied) {
      if (context.mounted) {
        await _showPermissionDialog(context);
      }
      return;
    }
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
    );
    if (picked == null) {
      return;
    }
    final dir = await getApplicationDocumentsDirectory();
    final target = File('${dir.path}/cinelog_avatar.jpg');
    await File(picked.path).copy(target.path);
    if (context.mounted) {
      await context.read<SettingsNotifier>().setProfilePhotoPath(target.path);
    }
  }

  Future<void> _showPermissionDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Photo Permission Needed'),
        content: const Text(
          'Allow photo library access in system settings to choose an avatar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }
}

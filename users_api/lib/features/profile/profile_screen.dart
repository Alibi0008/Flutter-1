import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/auth_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _avatar;
  bool _loadingPhoto = false;

  @override
  void initState() {
    super.initState();
    _loadSavedAvatar();
  }

  Future<void> _loadSavedAvatar() async {
    final prefs = SharedPreferencesAsync();
    final path = await prefs.getString('avatarPath');
    if (path != null && File(path).existsSync()) {
      setState(() => _avatar = File(path));
    }
  }

  Future<void> _saveAvatar(File picked) async {
    final dir = await getApplicationDocumentsDirectory();
    final dest = File('${dir.path}/avatar.jpg');
    await picked.copy(dest.path);
    final prefs = SharedPreferencesAsync();
    await prefs.setString('avatarPath', dest.path);
    if (mounted) setState(() => _avatar = dest);
  }

  Future<void> _pickFromGallery() async {
    if (_loadingPhoto) return;
    setState(() => _loadingPhoto = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (picked == null) return; // user cancelled
      if (!mounted) return;
      await _saveAvatar(File(picked.path));
    } finally {
      if (mounted) setState(() => _loadingPhoto = false);
    }
  }

  Future<void> _takePhoto() async {
    if (_loadingPhoto) return;
    setState(() => _loadingPhoto = true);
    try {
      final status = await Permission.camera.request();
      switch (status) {
        case PermissionStatus.granted:
        case PermissionStatus.limited:
          final picked = await ImagePicker().pickImage(
            source: ImageSource.camera,
            maxWidth: 1024,
            imageQuality: 85,
          );
          if (picked == null) return; // user cancelled
          if (!mounted) return;
          await _saveAvatar(File(picked.path));

        case PermissionStatus.denied:
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Camera permission denied. '
                'Please allow it to take a photo.',
              ),
            ),
          );

        case PermissionStatus.permanentlyDenied:
          if (!mounted) return;
          await _showOpenSettingsDialog();

        case PermissionStatus.provisional:
        case PermissionStatus.restricted:
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Camera access is restricted.')),
          );
      }
    } finally {
      if (mounted) setState(() => _loadingPhoto = false);
    }
  }

  Future<void> _showOpenSettingsDialog() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Camera permission required'),
        content: const Text(
          'You have permanently denied camera access. '
          'Open app settings to enable it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open == true) await openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthModel>();
    final initials = auth.token != null ? 'U' : '?';

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 56,
                  backgroundImage: _avatar != null ? FileImage(_avatar!) : null,
                  child: _avatar == null
                      ? Text(initials, style: const TextStyle(fontSize: 40))
                      : null,
                ),
                if (_loadingPhoto)
                  const Positioned.fill(child: CircularProgressIndicator()),
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Choose from gallery'),
            onPressed: _loadingPhoto ? null : _pickFromGallery,
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Take photo'),
            onPressed: _loadingPhoto ? null : _takePhoto,
          ),
          const SizedBox(height: 32),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: auth.logout,
          ),
        ],
      ),
    );
  }
}

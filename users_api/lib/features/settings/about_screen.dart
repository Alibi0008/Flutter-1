import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import 'settings_model.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  String get _buildMode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    final debugHost = context.watch<SettingsModel>().debugHost;
    final activeHost = (kDebugMode && debugHost != null && debugHost.isNotEmpty)
        ? debugHost
        : Env.host;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final info = snapshot.data;
          final versionText = info == null
              ? 'Loading...'
              : '${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              ListTile(
                title: const Text('Version'),
                subtitle: Text(
                  '$versionText · $_buildMode · ${Env.name} · $activeHost',
                ),
              ),
              ListTile(
                title: const Text('Build mode'),
                subtitle: Text(_buildMode),
              ),
              const ListTile(
                title: Text('Environment'),
                subtitle: Text(Env.name),
              ),
              ListTile(
                title: const Text('API host'),
                subtitle: Text(activeHost),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Open-source licenses'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: info?.appName ?? 'Users',
                  applicationVersion: versionText,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

import 'package:cinelog/core/env.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// About screen reporting app version, build mode, env host, and licences (R39, F16).
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  String _version = '1.0.0+1';

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
  }

  Future<void> _loadPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) {
      return;
    }
    setState(() => _version = '${info.version}+${info.buildNumber}');
  }

  @override
  Widget build(BuildContext context) {
    final buildMode = kReleaseMode
        ? 'release'
        : (kProfileMode ? 'profile' : 'debug');
    return Scaffold(
      appBar: AppBar(title: const Text('About CineLog')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Column(
                  children: [
                    _row('Application', 'CineLog (kz.kbtu.cinelog)'),
                    const Divider(height: 1),
                    _row('Version', _version),
                    const Divider(height: 1),
                    _row('Build Mode', buildMode),
                    const Divider(height: 1),
                    _row('Environment', Env.name),
                    const Divider(height: 1),
                    _row('Catalogue Host', Env.catalogueHost),
                    const Divider(height: 1),
                    _row('Watchlist Host', Env.watchlistHost),
                    const Divider(height: 1),
                    _row(
                      'Data Mode',
                      Env.useFakes ? 'Offline Fakes' : 'Live HTTPS',
                    ),
                    const Divider(height: 1),
                    _row('kDebugMode', '$kDebugMode'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => showLicensePage(
                  context: context,
                  applicationName: 'CineLog',
                  applicationVersion: _version,
                ),
                icon: const Icon(Icons.description_outlined),
                label: const Text('Open-Source Licences'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return ListTile(
      title: Text(label),
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 200),
        child: Text(
          value,
          textAlign: TextAlign.end,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

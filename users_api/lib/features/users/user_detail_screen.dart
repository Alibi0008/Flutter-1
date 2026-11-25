import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../auth/auth_model.dart';
import 'user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  Future<void> _launch(BuildContext context, Uri uri) async {
    final ok = await launchUrl(uri);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No app can open this link')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = user.address;
    final token = context.watch<AuthModel>().token;

    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        children: [
          _row('Username', '@${user.username}'),
          _row(
            'Email',
            user.email,
            onTap: () =>
                _launch(context, Uri(scheme: 'mailto', path: user.email)),
          ),
          _row(
            'Phone',
            user.phone,
            onTap: () =>
                _launch(context, Uri(scheme: 'tel', path: user.phoneDigits)),
          ),
          if (user.website != null)
            _row(
              'Website',
              user.website!,
              onTap: () =>
                  _launch(context, Uri.parse('https://${user.website}')),
            )
          else
            _row('Website', '-'),
          _row('Address', '${a.street}, ${a.suite}\n${a.city} ${a.zipcode}'),
          _row('Geo', '${a.geo.lat}, ${a.geo.lng}'),
          _row('Company', '${user.company.name}\n${user.company.catchPhrase}'),
          if (kDebugMode && token != null)
            ListTile(
              title: const Text('Copy token (debug)'),
              subtitle: Text(
                token,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.copy),
              onTap: () {
                Clipboard.setData(ClipboardData(text: token));
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Token copied')));
              },
            ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {VoidCallback? onTap}) => ListTile(
    title: Text(label),
    subtitle: Text(value),
    onTap: onTap,
    trailing: onTap != null ? const Icon(Icons.open_in_new, size: 16) : null,
  );
}

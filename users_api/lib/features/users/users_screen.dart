import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'new_user_screen.dart';
import 'user.dart';
import 'user_detail_screen.dart';
import 'users_model.dart';
import 'widgets/offline_banner.dart';
import 'widgets/state_views.dart';
import 'widgets/user_tile.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _openSettings(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const NewUserScreen())),
        child: const Icon(Icons.add),
      ),
      body: _body(context, m),
    );
  }

  void _openSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => const SettingsSheet(),
    );
  }

  Widget _body(BuildContext context, UsersModel m) {
    if (m.loading && m.items.isEmpty) return const LoadingView();

    return switch (m.error) {
      NoConnectionException() when m.items.isEmpty => Offline(onRetry: m.load),
      NotFoundException() || UnauthorizedException() => const RequestError(
        'The request was rejected.',
      ),
      ServerException(:final status) => ServerError(status, onRetry: m.load),
      BadResponseException() => const GenericError(),
      null || NoConnectionException() => _FilteredUsers(
        items: m.items,
        fromCache: m.error != null || m.fromCache,
        onRetry: m.load,
      ),
    };
  }
}

class _FilteredUsers extends StatelessWidget {
  const _FilteredUsers({
    required this.items,
    required this.fromCache,
    required this.onRetry,
  });

  final List<User> items;
  final bool fromCache;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cityFilter = context.watch<SettingsModel>().city;
    final filtered = cityFilter == null
        ? items
        : items.where((u) => u.address.city == cityFilter).toList();
    return _UserContent(
      users: filtered,
      fromCache: fromCache,
      onRetry: onRetry,
    );
  }
}

class _UserContent extends StatelessWidget {
  const _UserContent({
    required this.users,
    required this.fromCache,
    required this.onRetry,
  });

  final List<User> users;
  final bool fromCache;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (fromCache) OfflineBanner(onRetry: onRetry),
      Expanded(child: UserList(users)),
    ],
  );
}

class UserList extends StatelessWidget {
  const UserList(this.users, {super.key});

  final List<User> users;

  @override
  Widget build(BuildContext context) {
    final m = context.read<UsersModel>();
    return RefreshIndicator(
      onRefresh: m.load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: users.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final u = users[i];
          return UserTile(
            user: u,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => UserDetailScreen(user: u),
              ),
            ),
          );
        },
      ),
    );
  }
}

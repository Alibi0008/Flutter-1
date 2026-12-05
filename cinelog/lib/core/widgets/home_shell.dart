import 'package:cinelog/core/widgets/watchlist_count_badge.dart';
import 'package:cinelog/features/catalogue/ui/catalogue_list_screen.dart';
import 'package:cinelog/features/catalogue/ui/home_screen.dart';
import 'package:cinelog/features/settings/ui/settings_screen.dart';
import 'package:cinelog/features/watchlist/ui/watchlist_list_screen.dart';
import 'package:cinelog/theme/app_colors.dart';
import 'package:cinelog/widgets/floating_nav_bar.dart';
import 'package:flutter/material.dart';

/// Adaptive root streaming shell: slim dark NavigationRail on desktop (>= 760px),
/// pinned [FloatingNavBar] at the bottom on mobile (< 760px).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 760;
    final stack = IndexedStack(
      index: _index,
      children: [
        HomeScreen(onOpenCatalog: () => setState(() => _index = 1)),
        const CatalogueListScreen(),
        const WatchlistListScreen(),
        const SettingsScreen(),
      ],
    );

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            _buildDesktopRail(context),
            const VerticalDivider(width: 1),
            Expanded(child: stack),
          ],
        ),
      );
    }

    return Scaffold(
      extendBody: true,
      body: stack,
      bottomNavigationBar: FloatingNavBar(
        currentIndex: _index,
        onSelect: (next) => setState(() => _index = next),
      ),
    );
  }

  Widget _buildDesktopRail(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return NavigationRail(
      selectedIndex: _index,
      onDestinationSelected: (next) => setState(() => _index = next),
      backgroundColor: scheme.surface,
      indicatorColor: AppColors.accentMuted,
      selectedIconTheme: IconThemeData(color: scheme.primary),
      unselectedIconTheme: const IconThemeData(color: AppColors.textMuted),
      labelType: NavigationRailLabelType.all,
      leading: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Icon(
          Icons.movie_filter_rounded,
          size: 30,
          color: scheme.primary,
        ),
      ),
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: Text('Home'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.search_rounded),
          selectedIcon: Icon(Icons.search_rounded),
          label: Text('Discover'),
        ),
        NavigationRailDestination(
          icon: WatchlistCountBadge(icon: Icons.bookmark_border_rounded),
          selectedIcon: WatchlistCountBadge(icon: Icons.bookmark_rounded),
          label: Text('Saved'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.tune_outlined),
          selectedIcon: Icon(Icons.tune_rounded),
          label: Text('Settings'),
        ),
      ],
    );
  }
}

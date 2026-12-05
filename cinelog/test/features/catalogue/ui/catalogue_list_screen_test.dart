import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/features/catalogue/data/fake_show_repository.dart';
import 'package:cinelog/features/catalogue/state/catalogue_notifier.dart';
import 'package:cinelog/features/catalogue/ui/catalogue_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('shows ServerException(503) with Retry and recovers on tap', (
    tester,
  ) async {
    final repo = FakeShowRepository(
      nextError: const ServerException(503, 'Service unavailable'),
    );
    final notifier = CatalogueNotifier(repo);

    await tester.pumpWidget(
      ChangeNotifierProvider<CatalogueNotifier>.value(
        value: notifier,
        child: const MaterialApp(home: CatalogueListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Server error (503)'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Breaking Bad'), findsOneWidget);
  });
}

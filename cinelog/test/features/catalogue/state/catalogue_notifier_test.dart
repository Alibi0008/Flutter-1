import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/features/catalogue/data/fake_show_repository.dart';
import 'package:cinelog/features/catalogue/state/catalogue_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CatalogueNotifier', () {
    test('loads initial page and appends on loadMore', () async {
      final notifier = CatalogueNotifier(FakeShowRepository());
      addTearDown(notifier.dispose);

      await notifier.loadInitial();
      expect(notifier.items.length, 4);
      expect(notifier.hasNextPage, isTrue);

      await notifier.loadMore();
      expect(notifier.items.length, 8);
      expect(notifier.hasNextPage, isFalse);
    });

    test('exposes NoConnectionException on offline failure', () async {
      final repo = FakeShowRepository(
        nextError: const NoConnectionException('offline'),
      );
      final notifier = CatalogueNotifier(repo);
      addTearDown(notifier.dispose);

      await notifier.loadInitial();
      expect(notifier.error, isA<NoConnectionException>());
      expect(notifier.items, isEmpty);
    });

    test('does not throw when disposed mid-flight', () async {
      final repo = FakeShowRepository(delay: const Duration(milliseconds: 30));
      final notifier = CatalogueNotifier(repo);

      final future = notifier.loadInitial();
      notifier.dispose();
      await future;
    });
  });
}

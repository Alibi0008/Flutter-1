import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

abstract interface class ItemsRepository {
  Future<List<String>> fetch();
}

class FakeItemsRepository implements ItemsRepository {
  FakeItemsRepository({this.shouldFail = false, this.items = const ['A', 'B']});

  bool shouldFail;
  List<String> items;

  @override
  Future<List<String>> fetch() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (shouldFail) throw Exception('No connection');
    return items;
  }
}

sealed class ItemsState {
  const ItemsState();
}

class ItemsLoading extends ItemsState {
  const ItemsLoading();
}

class ItemsError extends ItemsState {
  const ItemsError(this.message);
  final String message;
}

class ItemsEmpty extends ItemsState {
  const ItemsEmpty();
}

class ItemsData extends ItemsState {
  const ItemsData(this.items);
  final List<String> items;
}

class ItemsModel extends ChangeNotifier {
  ItemsModel(this._repo);

  final ItemsRepository _repo;
  ItemsState state = const ItemsLoading();

  Future<void> load() async {
    state = const ItemsLoading();
    notifyListeners();
    try {
      final list = await _repo.fetch();
      state = list.isEmpty ? const ItemsEmpty() : ItemsData(list);
    } catch (e) {
      state = ItemsError(e.toString());
    }
    notifyListeners();
  }
}

class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ItemsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Items')),
      body: switch (model.state) {
        ItemsLoading() => const Center(child: CircularProgressIndicator()),
        ItemsError(:final message) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message),
              const SizedBox(height: 12),
              FilledButton(onPressed: model.load, child: const Text('Retry')),
            ],
          ),
        ),
        ItemsEmpty() => const Center(child: Text('No items yet')),
        ItemsData(:final items) => ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) => ListTile(title: Text(items[i])),
        ),
      },
    );
  }
}

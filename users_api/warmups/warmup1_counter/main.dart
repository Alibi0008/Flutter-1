import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CounterModel extends ChangeNotifier {
  int _count = 0;
  int get count => _count;

  void increment() {
    _count++;
    notifyListeners();
  }
}

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => CounterModel(),
      child: const Warmup1App(),
    ),
  );
}

class Warmup1App extends StatelessWidget {
  const Warmup1App({super.key});

  @override
  Widget build(BuildContext context) =>
      const MaterialApp(home: FirstCounterScreen());
}

class FirstCounterScreen extends StatelessWidget {
  const FirstCounterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CounterModel>().count;
    return Scaffold(
      appBar: AppBar(title: const Text('Screen 1')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$count', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<CounterModel>().increment(),
              child: const Text('Increment'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SecondCounterScreen(),
                ),
              ),
              child: const Text('Open Screen 2'),
            ),
          ],
        ),
      ),
    );
  }
}

class SecondCounterScreen extends StatelessWidget {
  const SecondCounterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CounterModel>().count;
    return Scaffold(
      appBar: AppBar(title: const Text('Screen 2')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$count', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<CounterModel>().increment(),
              child: const Text('Increment'),
            ),
          ],
        ),
      ),
    );
  }
}

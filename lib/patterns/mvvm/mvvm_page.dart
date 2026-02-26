import 'package:flutter/material.dart';

class CounterViewModel {
  final ValueNotifier<int> counter = ValueNotifier<int>(0);

  void increment() => counter.value++;
  void decrement() => counter.value--;

  void dispose() => counter.dispose();
}

class MVVMPage extends StatefulWidget {
  const MVVMPage({super.key});

  @override
  State<MVVMPage> createState() => _MVVMPageState();
}

class _MVVMPageState extends State<MVVMPage> {
  late final CounterViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = CounterViewModel();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MVVM Example')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder<int>(
              valueListenable: _vm.counter,
              builder: (_, value, __) => Text('Value: $value', style: Theme.of(context).textTheme.headlineMedium),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton(
                  onPressed: _vm.decrement,
                  child: const Icon(Icons.remove),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _vm.increment,
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

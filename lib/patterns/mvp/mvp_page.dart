import 'package:flutter/material.dart';

// View contract
abstract class CounterView {
  void updateCounter(int value);
}

// Presenter
class CounterPresenter {
  final CounterView view;
  int _value = 0;

  CounterPresenter(this.view);

  void increment() {
    _value++;
    view.updateCounter(_value);
  }

  void decrement() {
    _value--;
    view.updateCounter(_value);
  }
}

// Widget implementing the View
class MVPPage extends StatefulWidget {
  const MVPPage({super.key});

  @override
  State<MVPPage> createState() => _MVPPageState();
}

class _MVPPageState extends State<MVPPage> implements CounterView {
  late final CounterPresenter _presenter;
  int _value = 0;

  @override
  void initState() {
    super.initState();
    _presenter = CounterPresenter(this);
  }

  @override
  void updateCounter(int value) {
    setState(() => _value = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MVP Example')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Value: $_value', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton(
                  onPressed: _presenter.decrement,
                  child: const Icon(Icons.remove),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _presenter.increment,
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

import 'package:flutter/material.dart';

// Model
class CounterModel {
  int value = 0;
}

// Controller
class CounterController {
  final CounterModel model;
  CounterController(this.model);

  void increment() {
    model.value++;
  }

  void decrement() {
    model.value--;
  }
}

// View
class MVCPage extends StatefulWidget {
  const MVCPage({super.key});

  @override
  State<MVCPage> createState() => _MVCPageState();
}

class _MVCPageState extends State<MVCPage> {
  final CounterModel _model = CounterModel();
  late final CounterController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CounterController(_model);
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MVC Example')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Value: ${_model.value}', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton(
                  onPressed: () {
                    _controller.decrement();
                    _refresh();
                  },
                  child: const Icon(Icons.remove),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    _controller.increment();
                    _refresh();
                  },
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

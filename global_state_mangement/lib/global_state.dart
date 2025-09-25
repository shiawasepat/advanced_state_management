import 'package:flutter/material.dart';
import 'counter.dart';

class GlobalState extends ChangeNotifier {
  final List<CounterAgent> _counters = [
    CounterAgent(label: 'Counter 1', color: Colors.red),
    CounterAgent(label: 'Counter 2', color: Colors.green),
  ];

  List<CounterAgent> get counters => List.unmodifiable(_counters);

  // Add new counter
  void newCounter() {
    _counters.add(
      CounterAgent(
        label: 'Counter ${_counters.length + 1}',
        color: Colors.blue,
      ),
    );
    notifyListeners();
  }

  // Remove counter
  void cutCounter(CounterAgent counter) {
    _counters.remove(counter);
    notifyListeners();
  }

  // Increment counter
  void increment(CounterAgent counter) {
    final index = _counters.indexOf(counter);
    if (index == -1) return;
    _counters[index].value++;
    notifyListeners();
  }

  // Decrement counter without going below zero
  void decrement(CounterAgent counter) {
    final index = _counters.indexOf(counter);
    if (index == -1) return;
    if (_counters[index].value > 0) {
      _counters[index].value--;
      notifyListeners();
    }
  }

  // Update label
  void updateLabel(CounterAgent counter, String newLabel) {
    final index = _counters.indexOf(counter);
    if (index == -1) return;
    _counters[index].label = newLabel;
    notifyListeners();
  }

  // Update color
  void updateColor(CounterAgent counter, Color newColor) {
    final index = _counters.indexOf(counter);
    if (index == -1) return;
    _counters[index].color = newColor;
    notifyListeners();
  }

  void reorder(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= _counters.length) return;
    if (newIndex < 0 || newIndex >= _counters.length) return;

    if (newIndex > oldIndex) {
      newIndex -= 1;
    }

    final counter = _counters.removeAt(oldIndex);
    _counters.insert(newIndex, counter);
    notifyListeners();
  }
}

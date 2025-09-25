import 'package:flutter/material.dart';

/// Each counter has:
/// - [value]: the current counter value
/// - [label]: a label for the counter
/// - [color]: a color associated with the counter

class CounterAgent {
  int value;
  String label;
  Color color;

  CounterAgent({
    this.value = 0,
    this.label = 'Counter',
    this.color = Colors.blue,
  });
}

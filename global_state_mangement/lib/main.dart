import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'global_state.dart';
import 'counter.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<GlobalState>(
      create: (_) => GlobalState(),
      child: const MaterialApp(home: CounterList()),
    );
  }
}

class CounterList extends StatelessWidget {
  const CounterList({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<GlobalState>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Global State Counter')),
      body: ReorderableListView(
        onReorder: (int oldIndex, int newIndex) =>
            state.reorder(oldIndex, newIndex),
        children: [
          for (int index = 0; index < state.counters.length; index++)
            CounterTile(
              key: ValueKey(state.counters[index]),
              counter: state.counters[index],
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: state.newCounter,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class CounterTile extends StatefulWidget {
  final CounterAgent counter;
  const CounterTile({Key? key, required this.counter}) : super(key: key);

  @override
  State<CounterTile> createState() => _CounterTileState();
}

class _CounterTileState extends State<CounterTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _editingLabel = false;
  late TextEditingController _labelController;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: widget.counter.label);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.12,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    _labelController.dispose();
    super.dispose();
  }

  void _doIncrement() {
    final global = Provider.of<GlobalState>(context, listen: false);
    global.increment(widget.counter);
    _controller.forward().then((_) => _controller.reverse());
  }

  void _doDecrement() {
    final global = Provider.of<GlobalState>(context, listen: false);
    global.decrement(widget.counter);
    _controller.forward().then((_) => _controller.reverse());
  }

  void _doRemove() {
    final global = Provider.of<GlobalState>(context, listen: false);
    global.cutCounter(widget.counter);
  }

  void _saveLabel() {
    final newLabel = _labelController.text.trim();
    if (newLabel.isNotEmpty) {
      Provider.of<GlobalState>(
        context,
        listen: false,
      ).updateLabel(widget.counter, newLabel);
    }
    setState(() => _editingLabel = false);
  }

  @override
  Widget build(BuildContext context) {
    // listen to GlobalState so label/color/value updates reflect automatically
    Provider.of<GlobalState>(context); // keep listening to changes
    final counter = widget.counter;

    return ScaleTransition(
      scale: _scaleAnimation,
      key: ValueKey(counter),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: ListTile(
          leading: CircleAvatar(backgroundColor: counter.color),
          title: _editingLabel
              ? Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _labelController,
                        autofocus: true,
                        onSubmitted: (_) => _saveLabel(),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.check),
                      onPressed: _saveLabel,
                    ),
                  ],
                )
              : GestureDetector(
                  onLongPress: () =>
                      setState(() => _editingLabel = true), // local state
                  child: Text(counter.label),
                ),
          subtitle: Text('Value: ${counter.value}'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.remove),
                onPressed: _doDecrement,
              ),
              IconButton(icon: const Icon(Icons.add), onPressed: _doIncrement),
              IconButton(icon: const Icon(Icons.delete), onPressed: _doRemove),
            ],
          ),
        ),
      ),
    );
  }
}

// - Displays category checkboxes for choosing which barriers appear.
// - Keeps selections temporary until Apply filters is pressed.
// - Updates the shared filters, with a Select all option to include every category.
import 'package:flutter/material.dart';
import '../store.dart';
class FilterPage extends StatefulWidget {
  const FilterPage({super.key, required this.store});
  final BarrierStore store;
  @override
  State<FilterPage> createState() => _FilterPageState();
}
class _FilterPageState extends State<FilterPage> {
  // Edit a copy so dismissing the sheet cancels unsaved filter changes.
  late final Set<String> selected = {...widget.store.selected};
  @override
  Widget build(BuildContext context) => SafeArea(child: SingleChildScrollView(child: Padding(padding: const EdgeInsets.all(16), child: Column(mainAxisSize: MainAxisSize.min, children: [
    const Text('Filter', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    TextButton(onPressed: () => setState(() { selected.clear(); selected.addAll(categories); }), child: const Text('Select all')),
    for (final c in categories) CheckboxListTile(title: Text(c), value: selected.contains(c), onChanged: (checked) => setState(() { if (checked == true) { selected.add(c); } else { selected.remove(c); } })),
    FilledButton(onPressed: () { widget.store.filter(selected); Navigator.pop(context); }, child: const Text('Apply filters')),
  ]))));
}

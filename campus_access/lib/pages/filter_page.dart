import 'package:flutter/material.dart';

import '../store.dart';

class FilterPage extends StatefulWidget {
  const FilterPage({super.key, required this.store});

  final BarrierStore store;

  @override
  State<FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<FilterPage> {
  // Keep changes local until the user applies them.
  late final Set<String> selected = {...widget.store.selected};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Filter')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextButton(
              onPressed: () => setState(() {
                selected
                  ..clear()
                  ..addAll(categories);
              }),
              child: const Text('Select all'),
            ),
            for (final category in categories)
              CheckboxListTile(
                title: Text(category),
                value: selected.contains(category),
                onChanged: (checked) => setState(() {
                  if (checked == true) {
                    selected.add(category);
                  } else {
                    selected.remove(category);
                  }
                }),
              ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                final categoriesToApply =
                    selected.isEmpty ? <String>{...categories} : selected;

                widget.store.filter(categoriesToApply);
                Navigator.pop(context);
              },
              child: const Text('Apply filters'),
            ),
          ],
        ),
      ),
    );
  }
}
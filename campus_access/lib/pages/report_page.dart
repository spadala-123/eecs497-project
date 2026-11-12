// - Collects a new barrier's name, category, description, and tapped map location.
// - Validates required information before adding the report to the shared store.
// - Clears submitted text and location, then switches to the Map tab.
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../store.dart';
import '../widgets/campus_map.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({
    super.key,
    required this.store,
    required this.onSubmitted,
  });

  final BarrierStore store;
  final VoidCallback onSubmitted;

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  static const michiganBlue = Color(0xFF00274C);
  // static const michiganMaize = Color(0xFFFFCB05);

  final form = GlobalKey<FormState>();
  final name = TextEditingController(), description = TextEditingController();
  String category = categories.first;
  LatLng? location;
  String? locationError;
  @override
  void dispose() { name.dispose(); description.dispose(); super.dispose(); }
  String? requiredText(String? value) => value == null || value.trim().isEmpty ? 'Please fill in this field.' : null;
  void submit() {
    final valid = form.currentState!.validate();
    setState(() => locationError = location == null ? 'Tap the map to choose a location.' : null);
    if (!valid || location == null) return;
    widget.store.add(Barrier(name.text.trim(), category, description.text.trim(), location!));
    name.clear(); description.clear();
    setState(() { location = null; });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Demo report added for this session.')));
    widget.onSubmitted();
  }
  @override
  Widget build(BuildContext context) => Form(key: form, child: ListView(padding: const EdgeInsets.all(20), children: [
    Text('New Barrier', style: Theme.of(context).textTheme.headlineSmall), const SizedBox(height: 20),
    TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Name of barrier'), validator: requiredText), const SizedBox(height: 16),
    DropdownButtonFormField<String>(initialValue: category, isExpanded: true, decoration: const InputDecoration(labelText: 'Category'), items: [for (final c in categories) DropdownMenuItem(value: c, child: Text(c))], onChanged: (v) => setState(() => category = v!)),
    const SizedBox(height: 16), const Text('Location — tap the map to place a pin'),
    SizedBox(height: 220, child: CampusMap(picked: location, onPick: (point) => setState(() { location = point; locationError = null; }))),
    if (locationError != null) Text(locationError!, style: const TextStyle(color: Colors.red)),
    if (location != null) Text('Selected: ${location!.latitude.toStringAsFixed(5)}, ${location!.longitude.toStringAsFixed(5)}'),
    const SizedBox(height: 16), TextFormField(controller: description, maxLines: 4, decoration: const InputDecoration(labelText: 'Description'), validator: requiredText),
    const SizedBox(height: 16), const Text('Photos: planned for a later version.'),
    const SizedBox(height: 16), FilledButton(onPressed: submit, child: const Text('Submit report')),
  ]));
}

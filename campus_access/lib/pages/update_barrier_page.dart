// - Displays the selected barrier and a form for describing changes.
// - Validates that the update contains text before adding it to the shared store.
// - Returns to the previous screen after submission; photo uploads are a placeholder.
import 'package:flutter/material.dart';

import '../store.dart';

class UpdateBarrierPage extends StatefulWidget {
  const UpdateBarrierPage({
    super.key,
    required this.store,
    required this.barrier,
  });

  final BarrierStore store;
  final Barrier barrier;

  @override
  State<UpdateBarrierPage> createState() =>
      _UpdateBarrierPageState();
}

class _UpdateBarrierPageState extends State<UpdateBarrierPage> {
  static const michiganBlue = Color(0xFF00274C);
  static const michiganMaize = Color(0xFFFFCB05);

  final form = GlobalKey<FormState>();
  final text = TextEditingController();
  @override
  void dispose() { text.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Update Barrier')), body: Form(key: form, child: ListView(padding: const EdgeInsets.all(20), children: [
    Text(widget.barrier.name, style: Theme.of(context).textTheme.headlineSmall),
    Text(widget.barrier.description), const SizedBox(height: 20),
    TextFormField(controller: text, maxLines: 5, decoration: const InputDecoration(labelText: 'Describe changes'), validator: (v) => v == null || v.trim().isEmpty ? 'Please describe the update.' : null),
    const SizedBox(height: 16), const Text('Photos: planned for a later version.'),
    FilledButton(onPressed: () { if (form.currentState!.validate()) { widget.store.update(widget.barrier, text.text.trim()); Navigator.pop(context); } }, child: const Text('Submit update')),
  ])));
}

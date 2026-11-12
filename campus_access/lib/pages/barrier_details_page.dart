// - Displays a barrier's name, category, description, coordinates, and updates.
// - Opens the update screen so users can describe changes to the barrier.
// - Allows users to mark a barrier resolved, removing it from the active map and list.
import 'package:flutter/material.dart';

import '../store.dart';
import '../services/subscription_service.dart';
import 'update_barrier_page.dart';
class BarrierDetailsPage extends StatelessWidget {
  const BarrierDetailsPage({super.key, required this.store, required this.barrier});
  final BarrierStore store;
  final Barrier barrier;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Barrier Info')), body: ListenableBuilder(listenable: store, builder: (context, _) => ListView(padding: const EdgeInsets.all(20), children: [
    Text(barrier.name, style: Theme.of(context).textTheme.headlineSmall),
    Text(barrier.category), const SizedBox(height: 16), Text(barrier.description),
    Text('Location: ${barrier.location.latitude.toStringAsFixed(5)}, ${barrier.location.longitude.toStringAsFixed(5)}'),
    const SizedBox(height: 24), const Text('Latest updates', style: TextStyle(fontWeight: FontWeight.bold)),
    if (barrier.updates.isEmpty) const Text('No updates yet.'),
    for (final update in barrier.updates) Card(child: Padding(padding: const EdgeInsets.all(12), child: Text(update))),
    const SizedBox(height: 24),
    FilledButton(onPressed: barrier.resolved ? null : () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => UpdateBarrierPage(store: store, barrier: barrier))), child: const Text('Submit update')),
    OutlinedButton(onPressed: barrier.resolved ? null : () { store.resolve(barrier); Navigator.pop(context); }, child: Text(barrier.resolved ? 'Resolved' : 'Mark as resolved')),
  ])));
}

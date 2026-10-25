// - Displays active reports matching the selected categories in a scrollable list.
// - Shows each barrier's name, category, description, and reporting time.
// - Opens the selected report's details and shows a message when no reports match.
import 'package:flutter/material.dart';
import '../store.dart';
import 'barrier_details_page.dart';
class BarrierListPage extends StatelessWidget {
  const BarrierListPage({super.key, required this.store});
  final BarrierStore store;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Barriers')), body: ListenableBuilder(listenable: store, builder: (context, _) => store.visible.isEmpty ? const Center(child: Text('No barriers match your filters.')) : ListView(children: [for (final b in store.visible) Card(margin: const EdgeInsets.all(12), child: ListTile(title: Text(b.name), subtitle: Text('${b.category}\n${b.description}\nReported ${b.created.toLocal()}'), isThreeLine: true, trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => BarrierDetailsPage(store: store, barrier: b)))))])));
}

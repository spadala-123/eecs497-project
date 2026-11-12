// - Displays the main campus map with barriers matching the current filters.
// - Provides View All and Filter buttons for browsing and narrowing reports.
// - Opens barrier details when a marker is selected and refreshes when data changes.
import 'package:flutter/material.dart';

import '../store.dart';
import '../widgets/campus_map.dart';
import 'barrier_list_page.dart';
import 'filter_page.dart';
import 'barrier_details_page.dart';

class MapPage extends StatelessWidget {
  const MapPage({super.key, required this.store});
  final BarrierStore store;
  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: store, builder: (context, _) => Stack(children: [
    CampusMap(barriers: store.visible, onBarrier: (b) => showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => FractionallySizedBox(heightFactor: .75, child: BarrierDetailsPage(store: store, barrier: b)))),
    Positioned(top: 16, left: 16, right: 16, child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      ElevatedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => BarrierListPage(store: store))), icon: const Icon(Icons.list_alt), label: const Text('View All')),
      FilledButton.icon(onPressed: () => showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => FilterPage(store: store)), icon: const Icon(Icons.tune), label: const Text('Filter')),
    ])),
    const Positioned(top: 76, left: 16, child: Chip(label: Text('Demo reports • not live conditions'))),
  ]));
}

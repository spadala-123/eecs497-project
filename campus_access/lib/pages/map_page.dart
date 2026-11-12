
import 'package:flutter/material.dart';

import '../store.dart';
import '../widgets/campus_map.dart';

import 'barrier_list_page.dart';
import 'filter_page.dart';
import 'barrier_details_page.dart';

class MapPage extends StatelessWidget {
  const MapPage({
    super.key,
    required this.store,
  });

  final BarrierStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Stack(
          children: [
            CampusMap(
              barriers: store.visible,
              onBarrier: (barrier) {
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => FractionallySizedBox(
                    heightFactor: 0.75,
                    child: BarrierDetailsPage(
                      store: store,
                      barrier: barrier,
                    ),
                  ),
                );
              },
            ),

            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => BarrierListPage(
                            store: store,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.list),
                    label: const Text('View All'),
                  ),

                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => FilterPage(
                            store: store,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.filter_list),
                    label: const Text('Filter'),
                  ),
                ],
              ),
            ),

            if (store.isLoading)
              const Positioned(
                top: 80,
                left: 16,
                right: 16,
                child: LinearProgressIndicator(),
              ),

            if (store.errorMessage != null)
              Positioned(
                top: 88,
                left: 16,
                right: 16,
                child: Card(
                  color: Colors.red.shade100,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'Unable to load barriers: '
                      '${store.errorMessage}',
                    ),
                  ),
                ),
              ),

            Positioned(
              bottom: 20,
              left: 16,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Text(
                    '${store.visible.length} barriers shown',
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

import '../store.dart';
import 'update_barrier_page.dart';
import '../widgets/campus_map.dart';

class BarrierDetailsPage extends StatelessWidget {
  const BarrierDetailsPage({
    super.key,
    required this.store,
    required this.barrier,
  });

  final BarrierStore store;
  final Barrier barrier;

  static const michiganBlue = Color(0xFF00274C);
  static const michiganMaize = Color(0xFFFFCB05);
  static const secondaryText = Color(0xFF64748B);

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: michiganBlue,
        ),
      ),
    );
  }

  Widget infoCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE1E6EC),
        ),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Barrier Info'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: michiganBlue,
        elevation: 0,
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // BARRIER HEADER
              Text(
                barrier.name,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: michiganBlue,
                ),
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: michiganMaize.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      barrier.category,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: michiganBlue,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // DESCRIPTION
              sectionTitle('Description'),

              infoCard(
                child: Text(
                  barrier.description,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: michiganBlue,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // LOCATION
              sectionTitle('Location'),

              infoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        height: 220,
                        child: CampusMap(
                          picked: barrier.location,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Barrier location shown on map',
                      style: TextStyle(
                        fontSize: 13,
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // UPDATES
              sectionTitle('Latest Updates'),

              if (barrier.updates.isEmpty)
                infoCard(
                  child: const Column(
                    children: [
                      Icon(
                        Icons.history_rounded,
                        size: 30,
                        color: secondaryText,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No updates yet',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: michiganBlue,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Be the first to share an update '
                        'about this barrier.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: secondaryText,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...barrier.updates.map(
                  (update) => Padding(
                    padding: const EdgeInsets.only(
                      bottom: 10,
                    ),
                    child: infoCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.update_rounded,
                            color: michiganBlue,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              update,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                color: michiganBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 28),

              // PRIMARY ACTION
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: barrier.resolved
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => UpdateBarrierPage(
                                store: store,
                                barrier: barrier,
                              ),
                            ),
                          );
                        },
                  icon: const Icon(
                    Icons.edit_note_rounded,
                  ),
                  label: const Text(
                    'Submit Update',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: michiganBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // SECONDARY ACTION
              SizedBox(
                height: 52,
                child: OutlinedButton(
                  onPressed: barrier.resolved
                      ? null
                      : () {
                          store.resolve(barrier);
                          Navigator.pop(context);
                        },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: michiganBlue,
                    side: const BorderSide(
                      color: michiganBlue,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    barrier.resolved ? 'Resolved' : 'Mark as Resolved',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

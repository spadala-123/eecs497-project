import 'package:flutter/material.dart';

import '../store.dart';
import '../widgets/campus_map.dart';
import 'barrier_list_page.dart';
import 'filter_page.dart';
import 'barrier_details_page.dart';

class MapPage extends StatelessWidget {
  const MapPage({super.key, required this.store});

  final BarrierStore store;

  static const michiganBlue = Color(0xFF00274C);
  static const michiganMaize = Color(0xFFFFCB05);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Stack(
          children: [
            // Existing map functionality remains unchanged.
            CampusMap(
              barriers: store.visible,
              onBarrier: (barrier) {
                showModalBottomSheet(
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

            // Floating map controls
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _MapButton(
                    icon: Icons.list_alt_outlined,
                    label: 'View All',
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
                  ),
                  _MapButton(
                    icon: Icons.tune,
                    label: 'Filter',
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => FilterPage(
                          store: store,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Demo disclaimer
            Positioned(
              top: 76,
              left: 16,
              right: 16,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: michiganBlue,
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Demo reports · Not live conditions',
                          style: TextStyle(
                            fontSize: 12,
                            color: michiganBlue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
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

// Reusable floating map button
class _MapButton extends StatelessWidget {
  const _MapButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: MapPage.michiganBlue,
      borderRadius: BorderRadius.circular(14),
      elevation: 3,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

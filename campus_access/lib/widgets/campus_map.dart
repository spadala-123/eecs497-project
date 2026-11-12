
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../store.dart';

/// Displays the University of Michigan campus map.
///
/// Uses OpenStreetMap instead of MapTiler.
/// No MapTiler API key is required.
///
/// Shows accessibility barriers as interactive markers.
class CampusMap extends StatelessWidget {
  const CampusMap({
    super.key,
    required this.barriers,
    required this.onBarrier,
  });

  final List<Barrier> barriers;
  final ValueChanged<Barrier> onBarrier;

  // University of Michigan Central Campus.
  static const LatLng campusCenter = LatLng(
    42.2780,
    -83.7382,
  );

  // =========================================
  // BUILD MAP
  // =========================================

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: const MapOptions(
        initialCenter: campusCenter,
        initialZoom: 15,
        minZoom: 11,
        maxZoom: 19,
      ),

      children: [
        // =====================================
        // OPENSTREETMAP BACKGROUND
        // =====================================

        TileLayer(
          urlTemplate:
              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'edu.umich.campus_access',
        ),

        // =====================================
        // ACCESSIBILITY BARRIER MARKERS
        // =====================================

        MarkerLayer(
          markers: barriers.map((barrier) {
            return Marker(
              point: barrier.location,
              width: 52,
              height: 52,
              alignment: Alignment.center,

              child: GestureDetector(
                onTap: () {
                  onBarrier(barrier);
                },

                child: Container(
                  decoration: BoxDecoration(
                    color: barrier.resolved
                        ? Colors.green
                        : const Color(0xFF00274C),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 3,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),

                  child: Center(
                    child: Icon(
                      barrier.resolved
                          ? Icons.check
                          : Icons.accessible_forward,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        // =====================================
        // MAP ATTRIBUTION
        // =====================================

        const RichAttributionWidget(
          attributions: [
            TextSourceAttribution(
              'OpenStreetMap contributors',
            ),
          ],
        ),
      ],
    );
  }
}

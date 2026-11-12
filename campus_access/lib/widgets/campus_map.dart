
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../store.dart';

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

  // Choose an icon for each barrier category.
  IconData getBarrierIcon(String category) {
    switch (category.toLowerCase()) {
      case 'construction':
        return Icons.construction;

      case 'sidewalks':
        return Icons.directions_walk;

      case 'ramps':
        return Icons.accessible;

      case 'building entrances':
        return Icons.door_front_door;

      case 'elevators':
        return Icons.elevator;

      case 'other':
        return Icons.warning_amber_rounded;

      default:
        return Icons.report_problem_outlined;
    }
  }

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
        // OpenStreetMap background.
        TileLayer(
          urlTemplate:
              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'edu.umich.campus_access',
        ),

        // Category-specific barrier markers.
        MarkerLayer(
          markers: barriers.map((barrier) {
            return Marker(
              point: barrier.location,
              width: 52,
              height: 52,
              alignment: Alignment.center,
              child: GestureDetector(
                onTap: () => onBarrier(barrier),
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
                      getBarrierIcon(barrier.category),
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        // Map attribution.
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

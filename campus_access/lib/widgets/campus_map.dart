import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../store.dart';

/// Interactive campus map using MapTiler Streets.
///
/// Supports:
/// - Viewing campus accessibility barriers
/// - Tapping markers to open barrier details
/// - Selecting a location for a new report
/// - Displaying a specific barrier location
class CampusMap extends StatelessWidget {
  const CampusMap({
    super.key,
    this.barriers = const [],
    this.onBarrier,
    this.onPick,
    this.picked,
  });

  final List<Barrier> barriers;
  final ValueChanged<Barrier>? onBarrier;
  final ValueChanged<LatLng>? onPick;
  final LatLng? picked;

  // University of Michigan brand colors
  static const michiganBlue = Color(0xFF00274C);
  static const michiganMaize = Color(0xFFFFCB05);

  // Default map center: University of Michigan Central Campus
  static const campusCenter = LatLng(42.2771, -83.7382);

  // MapTiler key supplied through --dart-define-from-file.
  static const mapTilerKey = String.fromEnvironment(
    'MAPTILER_KEY',
  );

  // MapTiler Streets raster tiles
  static const mapTilerUrl = 'https://api.maptiler.com/maps/streets-v4/256/'
      '{z}/{x}/{y}.png';

  /// Select the icon associated with each barrier category.
  IconData _barrierIcon(String category) {
    switch (category) {
      case 'Construction':
        return Icons.construction_rounded;

      case 'Sidewalks':
        return Icons.directions_walk_rounded;

      default:
        return Icons.accessible_rounded;
    }
  }

  /// Build a Michigan-themed, tappable barrier marker.
  Widget _buildBarrierMarker(Barrier barrier) {
    final isConstruction = barrier.category == 'Construction';

    final backgroundColor = isConstruction ? michiganMaize : michiganBlue;

    final foregroundColor = isConstruction ? michiganBlue : Colors.white;

    return Center(
      child: Material(
        elevation: 4,
        color: backgroundColor,
        shape: const CircleBorder(
          side: BorderSide(
            color: Colors.white,
            width: 3,
          ),
        ),
        child: IconButton(
          tooltip: '${barrier.category}: ${barrier.name}',
          onPressed: () => onBarrier?.call(barrier),
          icon: Icon(
            _barrierIcon(barrier.category),
            size: 24,
          ),
          color: foregroundColor,
          constraints: const BoxConstraints(
            minWidth: 48,
            minHeight: 48,
          ),
        ),
      ),
    );
  }

  /// Pin used when selecting or displaying a location.
  Widget _buildPickedMarker() {
    return const Icon(
      Icons.location_on_rounded,
      size: 44,
      color: michiganBlue,
      shadows: [
        Shadow(
          color: Colors.black26,
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ],
    );
  }

  /// MapTiler and OpenStreetMap attribution.
  /// Required because MapTiler uses OpenStreetMap map data.
  Widget _buildAttribution() {
    return Positioned(
      bottom: 4,
      right: 4,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 5,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            InkWell(
              onTap: () => launchUrl(
                Uri.parse(
                  'https://www.openstreetmap.org/copyright',
                ),
              ),
              child: const Text(
                '© OpenStreetMap contributors',
                style: TextStyle(
                  fontSize: 10,
                  color: michiganBlue,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            InkWell(
              onTap: () => launchUrl(
                Uri.parse(
                  'https://www.maptiler.com/copyright/',
                ),
              ),
              child: const Text(
                '© MapTiler',
                style: TextStyle(
                  fontSize: 10,
                  color: michiganBlue,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: picked ?? campusCenter,
            initialZoom: picked != null ? 18 : 17,
            onTap: (_, point) => onPick?.call(point),
          ),
          children: [
            // MapTiler is the only tile provider.
            TileLayer(
              urlTemplate: '$mapTilerUrl?key=$mapTilerKey',
              userAgentPackageName: 'edu.team17.campus_access',
            ),

            // Barrier markers and selected location pin.
            MarkerLayer(
              markers: [
                for (final barrier in barriers)
                  Marker(
                    point: barrier.location,
                    width: 58,
                    height: 58,
                    child: _buildBarrierMarker(barrier),
                  ),
                if (picked != null)
                  Marker(
                    point: picked!,
                    width: 48,
                    height: 48,
                    child: _buildPickedMarker(),
                  ),
              ],
            ),
          ],
        ),

        // Required attribution links.
        _buildAttribution(),
      ],
    );
  }
}

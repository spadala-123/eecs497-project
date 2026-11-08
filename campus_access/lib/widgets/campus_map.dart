import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../store.dart';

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

  static const michiganBlue = Color(0xFF00274C);
  static const michiganMaize = Color(0xFFFFCB05);

  // Read the CARTO key from the run configuration.
  // Never hardcode the key in this shared source file.
  static const cartoKey = String.fromEnvironment(
    'CARTO_BASEMAP_KEY',
  );
  static const mapTilerKey = String.fromEnvironment(
    'MAPTILER_KEY',
  );

  static const osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  static const cartoTileUrl = 'https://basemaps.cartocdn.com/'
      'rastertiles/light_all/{z}/{x}/{y}.png';

  bool get useCarto => cartoKey.isNotEmpty;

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
          iconSize: 24,
          constraints: const BoxConstraints(
            minWidth: 48,
            minHeight: 48,
          ),
        ),
      ),
    );
  }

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
            if (useCarto)
              InkWell(
                onTap: () => launchUrl(
                  Uri.parse(
                    'https://carto.com/attribution/',
                  ),
                ),
                child: const Text(
                  '© CARTO',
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
            initialCenter: const LatLng(
              42.2771,
              -83.7382,
            ),
            initialZoom: 17,
            onTap: (_, point) => onPick?.call(point),
          ),
          children: [
            TileLayer(
              urlTemplate: mapTilerKey.isNotEmpty
                  ? 'https://api.maptiler.com/maps/streets-v4/256/{z}/{x}/{y}.png?key=$mapTilerKey'
                  : osmTileUrl,
              userAgentPackageName: 'edu.team17.campus_access',
            ),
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
        _buildAttribution(),
      ],
    );
  }
}

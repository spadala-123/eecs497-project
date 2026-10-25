// - Displays an interactive OpenStreetMap centered on the U-M campus.
// - Shows tappable barrier markers that open their associated details.
// - Supports choosing a report location by tapping the map to place a pin.
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../store.dart';

// One map widget serves both the main screen and the report location picker.
// Internet is required for tiles; markers and list data remain in memory.
class CampusMap extends StatelessWidget {
  const CampusMap({super.key, this.barriers = const [], this.onBarrier, this.onPick, this.picked});
  final List<Barrier> barriers;
  final ValueChanged<Barrier>? onBarrier;
  final ValueChanged<LatLng>? onPick;
  final LatLng? picked;
  @override
  Widget build(BuildContext context) => Stack(children: [
    FlutterMap(options: MapOptions(initialCenter: const LatLng(42.2771, -83.7382), initialZoom: 17, onTap: (_, point) => onPick?.call(point)), children: [
      TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'edu.team17.campus_access'),
      MarkerLayer(markers: [
        for (final b in barriers) Marker(point: b.location, width: 56, height: 56, child: IconButton.filledTonal(tooltip: '${b.category}: ${b.name}', onPressed: () => onBarrier?.call(b), icon: Icon(b.category == 'Construction' ? Icons.construction : b.category == 'Sidewalks' ? Icons.directions_walk : Icons.accessible))),
        if (picked != null) Marker(point: picked!, child: const Icon(Icons.location_pin, size: 40)),
      ]),
    ]),
    const Positioned(bottom: 0, right: 0, child: ColoredBox(color: Colors.white, child: Padding(padding: EdgeInsets.all(4), child: Text('© OpenStreetMap contributors', style: TextStyle(fontSize: 11))))),
  ]);
}

// - Defines the Barrier model and the available barrier categories.
// - Holds fictional sample reports and new reports in memory for this session.
// - Adds, filters, updates, and resolves reports while notifying listening pages.
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

// Keep the data model small. A future database can replace this in-memory list.
const categories = ['Construction', 'Sidewalks', 'Ramps', 'Building entrances', 'Elevators', 'Other'];
class Barrier {
  Barrier(this.name, this.category, this.description, this.location);
  final String name, category, description;
  final LatLng location;
  final DateTime created = DateTime.now();
  bool resolved = false;
  final List<String> updates = [];
}
class BarrierStore extends ChangeNotifier {
  // These are fictional examples, not current campus conditions.
  final List<Barrier> barriers = [
    Barrier('Blocked Sidewalk Near Diag', 'Sidewalks', 'Demo: equipment blocks part of the sidewalk.', const LatLng(42.2769, -83.7382)),
    Barrier('Construction Near Dana', 'Construction', 'Demo: construction near the building entrance.', const LatLng(42.2777, -83.7377)),
    Barrier('Entrance Obstruction', 'Building entrances', 'Demo: temporary obstruction at an entrance.', const LatLng(42.2764, -83.7372)),
  ];
  Set<String> selected = categories.toSet();
  List<Barrier> get visible => barriers.where((b) => !b.resolved && selected.contains(b.category)).toList();
  void add(Barrier b) { barriers.insert(0, b); notifyListeners(); }
  void filter(Set<String> values) { selected = {...values}; notifyListeners(); }
  void resolve(Barrier b) { b.resolved = true; notifyListeners(); }
  void update(Barrier b, String text) { b.updates.insert(0, '${DateTime.now().toLocal()}: $text'); notifyListeners(); }
}

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../store.dart';

// Allows users to report accessibility barriers.
// Reports are saved to Firebase Firestore through BarrierStore.

class ReportPage extends StatefulWidget {
  const ReportPage({
    super.key,
    required this.store,
    required this.onSubmitted,
  });

  final BarrierStore store;
  final VoidCallback onSubmitted;

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final addressController = TextEditingController();

  String selectedCategory = categories.first;
  LatLng? selectedLocation;
  String? selectedAddress;
  bool isSearchingAddress = false;
  String? addressError;
  List<_AddressResult> addressMatches = [];
  final mapController = MapController();

  bool isSubmitting = false;

  // University of Michigan Central Campus.
  static const LatLng campusCenter = LatLng(
    42.2780,
    -83.7382,
  );

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    addressController.dispose();
    mapController.dispose();
    super.dispose();
  }

  // Explicit search only: no search-as-you-type/autocomplete.
  // The public Nominatim endpoint is suitable only for very light use
  // under its policy. Production use needs a properly provisioned service.
  Future<void> searchAddress() async {
    final typed = addressController.text.trim();
    if (typed.isEmpty) {
      setState(() => addressError = 'Enter a building name or street address.');
      return;
    }
    if (isSearchingAddress || isSubmitting) return;
    setState(() {
      isSearchingAddress = true;
      addressError = null;
      addressMatches = [];
    });

    try {
      final query = typed.toLowerCase().contains('ann arbor')
          ? typed
          : '$typed, Ann Arbor, Michigan';
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
        'q': query,
        'format': 'jsonv2',
        'limit': '5',
        'countrycodes': 'us',
      });
      final response = await http.get(uri);
      if (response.statusCode != 200) {
        throw Exception('Address search unavailable (${response.statusCode}).');
      }
      final data = jsonDecode(response.body) as List<dynamic>;
      final found = <_AddressResult>[];
      for (final item in data) {
        final json = item as Map<String, dynamic>;
        final lat = double.tryParse(json['lat'].toString());
        final lon = double.tryParse(json['lon'].toString());
        final label = json['display_name']?.toString();
        if (lat != null && lon != null && label != null) {
          found.add(_AddressResult(label, LatLng(lat, lon)));
        }
      }
      if (!mounted) return;
      setState(() {
        addressMatches = found;
        addressError = found.isEmpty
            ? 'No matching address found. Try a different building or street address.'
            : null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        addressError =
            'Address lookup failed. Try again, or select a point on the map.';
      });
    } finally {
      if (mounted) setState(() => isSearchingAddress = false);
    }
  }

  void selectAddress(_AddressResult result) {
    setState(() {
      selectedLocation = result.coordinates;
      selectedAddress = result.label;
      addressController.text = result.label;
      addressMatches = [];
      addressError = null;
    });
    mapController.move(result.coordinates, 17);
  }

  // =====================================
  // SUBMIT REPORT TO FIREBASE
  // =====================================

  Future<void> submitReport() async {
    if (isSubmitting) return;

    if (!formKey.currentState!.validate()) {
      return;
    }

    if (selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Choose an address result or select a location on the map.',
          ),
        ),
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final barrier = Barrier(
        nameController.text.trim(),
        selectedCategory,
        descriptionController.text.trim(),
        selectedLocation!,
      );

      // Save the barrier in Firebase Firestore.
      await widget.store.add(barrier);

      if (!mounted) return;

      // Reset the form after successful submission.
      nameController.clear();
      descriptionController.clear();
      addressController.clear();

      setState(() {
        selectedCategory = categories.first;
        selectedLocation = null;
        selectedAddress = null;
        addressMatches = [];
        addressError = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Barrier reported successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      // Return to the Map tab.
      widget.onSubmitted();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to submit report: $error',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  // =====================================
  // REPORT PAGE UI
  // =====================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report a Barrier'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // PAGE TITLE
              Text(
                'Report an Accessibility Barrier',
                style: Theme.of(context).textTheme.headlineSmall,
              ),

              const SizedBox(height: 8),

              const Text(
                'Help others navigate campus by '
                'reporting accessibility barriers.',
              ),

              const SizedBox(height: 24),

              // BARRIER NAME
              TextFormField(
                controller: nameController,
                maxLength: 200,
                enabled: !isSubmitting,
                decoration: const InputDecoration(
                  labelText: 'Barrier Name',
                  hintText: 'Example: Broken Elevator',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a barrier name.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // CATEGORY
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: isSubmitting
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() {
                            selectedCategory = value;
                          });
                        }
                      },
              ),

              const SizedBox(height: 16),

              // DESCRIPTION
              TextFormField(
                controller: descriptionController,
                maxLines: 4,
                maxLength: 2000,
                enabled: !isSubmitting,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Describe the accessibility issue.',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a description.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              // SELECT LOCATION
              Text(
                'Select Barrier Location',
                style: Theme.of(context).textTheme.titleMedium,
              ),

              const SizedBox(height: 8),

              const Text(
                'Search for a campus building or street address, or tap the map.',
              ),

              const SizedBox(height: 12),

              // Keyboard-accessible search alternative to the map.
              TextField(
                controller: addressController,
                enabled: !isSubmitting && !isSearchingAddress,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => searchAddress(),
                onChanged: (_) {
                  if (selectedAddress != null) {
                    setState(() => selectedAddress = null);
                  }
                },
                decoration: const InputDecoration(
                  labelText: 'Building name or street address',
                  hintText: 'e.g., Angell Hall or 530 S State St',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed:
                      isSubmitting || isSearchingAddress ? null : searchAddress,
                  icon: isSearchingAddress
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.search),
                  label: Text(
                      isSearchingAddress ? 'Searching...' : 'Find Address'),
                ),
              ),
              if (addressError != null) ...[
                const SizedBox(height: 8),
                Text(addressError!, style: const TextStyle(color: Colors.red)),
              ],
              if (addressMatches.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text('Choose a matching location:'),
                ...addressMatches.map((match) => ListTile(
                      leading: const Icon(Icons.place_outlined),
                      title: Text(match.label),
                      onTap: () => selectAddress(match),
                    )),
              ],
              const SizedBox(height: 12),
              SizedBox(
                height: 300,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: FlutterMap(
                    mapController: mapController,
                    options: MapOptions(
                      initialCenter: campusCenter,
                      initialZoom: 15,
                      minZoom: 11,
                      maxZoom: 19,
                      onTap: (tapPosition, location) {
                        if (isSubmitting) return;

                        setState(() {
                          selectedLocation = location;
                          selectedAddress = null;
                          addressMatches = [];
                        });
                      },
                    ),
                    children: [
                      // OPENSTREETMAP — NO MAPTILER KEY
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/'
                            '{z}/{x}/{y}.png',
                        userAgentPackageName: 'edu.umich.campus_access',
                      ),

                      // SELECTED LOCATION MARKER
                      if (selectedLocation != null)
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: selectedLocation!,
                              width: 48,
                              height: 48,
                              child: const Icon(
                                Icons.location_on,
                                size: 42,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),

                      // MAP ATTRIBUTION
                      const RichAttributionWidget(
                        attributions: [
                          TextSourceAttribution(
                            'OpenStreetMap contributors',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Text(
                selectedLocation == null
                    ? 'No location selected.'
                    : selectedAddress != null
                        ? 'Selected: $selectedAddress'
                        : 'Location selected on map.',
              ),

              const SizedBox(height: 24),

              // SUBMIT BUTTON
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: isSubmitting ? null : submitReport,
                  icon: const Icon(Icons.send),
                  label: Text(
                    isSubmitting ? 'Submitting...' : 'Submit Report',
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddressResult {
  const _AddressResult(this.label, this.coordinates);
  final String label;
  final LatLng coordinates;
}

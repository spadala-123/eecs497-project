
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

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

  String selectedCategory = categories.first;
  LatLng? selectedLocation;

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
    super.dispose();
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
            'Please select a location on the map.',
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

      setState(() {
        selectedCategory = categories.first;
        selectedLocation = null;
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
                'Tap the map to select where '
                'the barrier is located.',
              ),

              const SizedBox(height: 12),

              SizedBox(
                height: 300,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: campusCenter,
                      initialZoom: 15,
                      minZoom: 11,
                      maxZoom: 19,
                      onTap: (tapPosition, location) {
                        if (isSubmitting) return;

                        setState(() {
                          selectedLocation = location;
                        });
                      },
                    ),
                    children: [
                      // OPENSTREETMAP — NO MAPTILER KEY
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/'
                            '{z}/{x}/{y}.png',
                        userAgentPackageName:
                            'edu.umich.campus_access',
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
                    : 'Selected location: '
                      '${selectedLocation!.latitude.toStringAsFixed(5)}, '
                      '${selectedLocation!.longitude.toStringAsFixed(5)}',
              ),

              const SizedBox(height: 24),

              // SUBMIT BUTTON
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: isSubmitting ? null : submitReport,
                  icon: const Icon(Icons.send),
                  label: Text(
                    isSubmitting
                        ? 'Submitting...'
                        : 'Submit Report',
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

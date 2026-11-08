import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../store.dart';
import '../widgets/campus_map.dart';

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
  static const michiganBlue = Color(0xFF00274C);
  // static const michiganMaize = Color(0xFFFFCB05);

  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final description = TextEditingController();

  String category = categories.first;
  LatLng? location;
  String? locationError;

  @override
  void dispose() {
    name.dispose();
    description.dispose();
    super.dispose();
  }

  String? requiredText(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please fill in this field.';
    }
    return null;
  }

  void submit() {
    final valid = form.currentState!.validate();

    setState(() {
      locationError =
          location == null ? 'Tap the map to choose a location.' : null;
    });

    if (!valid || location == null) return;

    widget.store.add(
      Barrier(
        name.text.trim(),
        category,
        description.text.trim(),
        location!,
      ),
    );

    name.clear();
    description.clear();

    setState(() {
      location = null;
      locationError = null;
      category = categories.first;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Demo report added for this session.'),
      ),
    );

    widget.onSubmitted();
  }

  Widget sectionHeader(
    String title,
    String subtitle,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: michiganBlue,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE1E6EC),
        ),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Report a Barrier',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: michiganBlue,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Help the U-M community stay informed '
            'about accessibility barriers on campus.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 28),

          // SECTION 1: BARRIER DETAILS
          sectionHeader(
            'Barrier Details',
            'Tell us about the accessibility barrier.',
          ),

          sectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: name,
                  decoration: const InputDecoration(
                    labelText: 'Barrier name',
                    hintText: 'e.g., Elevator out of service',
                    prefixIcon: Icon(Icons.edit_outlined),
                  ),
                  validator: requiredText,
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Barrier category',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: [
                    for (final c in categories)
                      DropdownMenuItem(
                        value: c,
                        child: Text(c),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => category = value);
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // SECTION 2: LOCATION
          sectionHeader(
            'Location',
            'Tap the map to indicate where the barrier is.',
          ),

          sectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    height: 260,
                    child: CampusMap(
                      picked: location,
                      onPick: (point) {
                        setState(() {
                          location = point;
                          locationError = null;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (location != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: Color(0xFF15803D),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Location selected\n'
                            '${location!.latitude.toStringAsFixed(5)}, '
                            '${location!.longitude.toStringAsFixed(5)}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF166534),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Clear selected location',
                          onPressed: () {
                            setState(() => location = null);
                          },
                          icon: const Icon(Icons.close, size: 18),
                        ),
                      ],
                    ),
                  )
                else
                  const Row(
                    children: [
                      Icon(
                        Icons.touch_app_outlined,
                        size: 18,
                        color: michiganBlue,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Tap anywhere on the map to place a pin.',
                          style: TextStyle(
                            fontSize: 13,
                            color: michiganBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                if (locationError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    locationError!,
                    style: const TextStyle(
                      color: Color(0xFFB42318),
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 28),

          // SECTION 3: ADDITIONAL INFORMATION
          sectionHeader(
            'Additional Information',
            'Provide details to help others understand the barrier.',
          ),

          sectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: description,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText:
                        'Describe the barrier and how it affects accessibility...',
                    alignLabelWithHint: true,
                  ),
                  validator: requiredText,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(
                      Icons.photo_camera_outlined,
                      size: 19,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Photo uploads coming soon.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // SUBMIT BUTTON
          SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: submit,
              icon: const Icon(Icons.send_rounded),
              label: const Text(
                'Submit Report',
                style: TextStyle(
                  fontSize: 16,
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

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

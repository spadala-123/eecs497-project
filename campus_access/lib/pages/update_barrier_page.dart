import 'package:flutter/material.dart';

import '../store.dart';

class UpdateBarrierPage extends StatefulWidget {
  const UpdateBarrierPage({
    super.key,
    required this.store,
    required this.barrier,
  });

  final BarrierStore store;
  final Barrier barrier;

  @override
  State<UpdateBarrierPage> createState() => _UpdateBarrierPageState();
}

class _UpdateBarrierPageState extends State<UpdateBarrierPage> {
  static const michiganBlue = Color(0xFF00274C);
  static const michiganMaize = Color(0xFFFFCB05);

  final form = GlobalKey<FormState>();
  final text = TextEditingController();

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  void submitUpdate() {
    if (!form.currentState!.validate()) return;

    widget.store.update(
      widget.barrier,
      text.text.trim(),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update Barrier'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: michiganBlue,
        elevation: 0,
      ),
      body: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Submit an Update',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: michiganBlue,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Help others stay informed by sharing '
              'the latest conditions of this barrier.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 28),

            // EXISTING BARRIER DETAILS
            const Text(
              'Barrier Being Updated',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: michiganBlue,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFE1E6EC),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.barrier.name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: michiganBlue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: michiganMaize.withValues(
                        alpha: 0.20,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      widget.barrier.category,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: michiganBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.barrier.description,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // UPDATE FORM
            const Text(
              'Describe Changes',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: michiganBlue,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'What has changed since this barrier '
              'was last reported?',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade700,
              ),
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: text,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'e.g., Maintenance is underway, '
                    'but the elevator is still out of service.',
                alignLabelWithHint: true,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please describe the update.';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // PHOTO PLACEHOLDER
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

            const SizedBox(height: 28),

            // SUBMIT BUTTON
            SizedBox(
              height: 54,
              child: FilledButton.icon(
                onPressed: submitUpdate,
                icon: const Icon(
                  Icons.send_rounded,
                ),
                label: const Text(
                  'Submit Update',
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
      ),
    );
  }
}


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
  State<UpdateBarrierPage> createState() =>
      _UpdateBarrierPageState();
}

class _UpdateBarrierPageState
    extends State<UpdateBarrierPage> {
  final formKey = GlobalKey<FormState>();

  final TextEditingController updateController =
      TextEditingController();

  bool isSubmitting = false;

  @override
  void dispose() {
    updateController.dispose();
    super.dispose();
  }

  Future<void> submitUpdate() async {
    if (isSubmitting) return;

    if (!formKey.currentState!.validate()) {
      return;
    }

    if (widget.barrier.resolved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This barrier has already been resolved.',
          ),
        ),
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      await widget.store.update(
        widget.barrier,
        updateController.text.trim(),
      );

      if (!mounted) return;

      updateController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Barrier update submitted successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to submit update: $error',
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update Barrier'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Submit a Barrier Update',
                style: Theme.of(context)
                    .textTheme.headlineSmall,
              ),

              const SizedBox(height: 16),

              // Barrier information.
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.barrier.name,
                        style: Theme.of(context)
                            .textTheme.titleMedium,
                      ),

                      const SizedBox(height: 8),

                      Text(widget.barrier.category),

                      const SizedBox(height: 8),

                      Text(widget.barrier.description),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              TextFormField(
                controller: updateController,
                maxLines: 5,
                maxLength: 2000,
                enabled: !isSubmitting &&
                    !widget.barrier.resolved,
                decoration: const InputDecoration(
                  labelText: 'Describe the Update',
                  hintText:
                      'Example: The elevator is still broken.',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Please describe the update.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: isSubmitting ||
                          widget.barrier.resolved
                      ? null
                      : submitUpdate,
                  icon: const Icon(Icons.send),
                  label: Text(
                    isSubmitting
                        ? 'Submitting...'
                        : 'Submit Update',
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Center(
                child: TextButton(
                  onPressed: isSubmitting
                      ? null
                      : () => Navigator.pop(context),
                  child: const Text('Back'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

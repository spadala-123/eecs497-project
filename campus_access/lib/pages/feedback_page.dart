
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({
    super.key,
    this.isBug = false,
  });

  final bool isBug;

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final TextEditingController messageController =
      TextEditingController();

  bool isSubmitting = false;

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  Future<void> submitMessage() async {
    if (isSubmitting) return;

    final message = messageController.text.trim();

    if (message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a message.'),
        ),
      );
      return;
    }

    if (message.length > 2000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum 2000 characters.'),
        ),
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('User is not signed in.');
      }

      // Save to the correct Firestore collection.
      final collectionName =
          widget.isBug ? 'bug_report' : 'feedback';

      await FirebaseFirestore.instance
          .collection(collectionName)
          .add({
        'description': message,
        'userId': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'open',
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isBug
                ? 'Bug report submitted successfully!'
                : 'Feedback submitted successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      messageController.clear();
      Navigator.pop(context);

    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Submission failed: $error'),
          backgroundColor: Colors.red,
        ),
      );

    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBug = widget.isBug;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isBug ? 'Report a Bug' : 'Share Feedback',
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isBug
                  ? 'Report a Bug'
                  : 'Share Your Feedback',
              style: Theme.of(context).textTheme.headlineSmall,
            ),

            const SizedBox(height: 12),

            Text(
              isBug
                  ? 'Tell us what went wrong in the app.'
                  : 'Tell us how we can improve Campus Access.',
            ),

            const SizedBox(height: 20),

            TextField(
              controller: messageController,
              maxLines: 5,
              maxLength: 2000,
              enabled: !isSubmitting,
              decoration: InputDecoration(
                labelText: isBug
                    ? 'Describe the bug'
                    : 'Your feedback',
                hintText: isBug
                    ? 'Example: The map is not loading.'
                    : 'Example: Please add building search.',
                border: const OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isSubmitting
                    ? null
                    : submitMessage,
                icon: const Icon(Icons.send),
                label: Text(
                  isSubmitting
                      ? 'Submitting...'
                      : isBug
                          ? 'Submit Bug Report'
                          : 'Submit Feedback',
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
    );
  }
}

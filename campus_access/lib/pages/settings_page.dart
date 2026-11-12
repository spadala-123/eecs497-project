// - Displays the About Us content within the Settings tab.
// - Provides separate buttons for sharing feedback and reporting bugs.
// - Opens the feedback placeholder screen with the appropriate title.
import 'package:flutter/material.dart';
import 'about_page.dart';
import 'feedback_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const AboutContent(), const SizedBox(height: 24),
    const Text('Have Feedback?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    const Text('Help us improve campus accessibility.'),
    FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const FeedbackPage())), child: const Text('Share feedback')),
    const SizedBox(height: 16), const Text('Notice any bugs?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const FeedbackPage(isBug: true))), child: const Text('Report a bug')),
  ]);
}

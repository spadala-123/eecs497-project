// - Defines the reusable AboutContent widget displayed on the Settings page.
// - Explains the app's accessibility purpose and introduces Team 17.
// - Clarifies that this prototype uses demo data and does not provide verified routing.
import 'package:flutter/material.dart';
// Kept separately so the team can edit About without touching Settings.
class AboutContent extends StatelessWidget {
  const AboutContent({super.key});
  @override
  Widget build(BuildContext context) => const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('About Us', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)), SizedBox(height: 16),
    Text('Campus Access helps the University of Michigan community report temporary accessibility barriers and learn about obstacles before encountering them.'), SizedBox(height: 16),
    Text('Created by Team 17: Annice, Erica, Saanvi, and Serenity for EECS 497 – User-Centered Software Engineering.'), SizedBox(height: 16),
    Text('Class prototype. Reports are fictional examples and session-only submissions. This app does not provide accessible routing or verified live conditions.'),
  ]);
}

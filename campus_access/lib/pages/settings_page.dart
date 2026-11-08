import 'package:flutter/material.dart';

import 'feedback_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const michiganBlue = Color(0xFF00274C);
  static const michiganMaize = Color(0xFFFFCB05);
  static const secondaryText = Color(0xFF64748B);
  static const borderColor = Color(0xFFE1E6EC);

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: michiganBlue,
        ),
      ),
    );
  }

  Widget sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }

  Widget actionRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(icon, color: michiganBlue, size: 23),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: michiganBlue,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: secondaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Settings',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: michiganBlue,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Learn more about Campus Access and get in touch.',
          style: TextStyle(
            fontSize: 14,
            color: secondaryText,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),

        // APP OVERVIEW
        sectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Campus Access',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: michiganBlue,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'University of Michigan',
                    style: TextStyle(
                      fontSize: 13,
                      color: secondaryText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Divider(color: borderColor),
              const SizedBox(height: 12),
              const Text(
                'Campus Access helps the University of Michigan '
                'community report temporary accessibility barriers '
                'and learn about obstacles before encountering them.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: michiganBlue,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        // ABOUT US
        sectionTitle('About Us'),
        sectionCard(
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Created by Team 17: Annice, Erica, Saanvi, '
                'and Serenity for EECS 497 – '
                'User-Centered Software Engineering.',
                style: TextStyle(
                  fontSize: 14,
                  color: michiganBlue,
                  height: 1.6,
                ),
              ),
              SizedBox(height: 14),
              Text(
                'Class prototype. Reports are fictional examples '
                'and session-only submissions. This app does not '
                'provide accessible routing or verified live conditions.',
                style: TextStyle(
                  fontSize: 13,
                  color: secondaryText,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        // SUPPORT AND FEEDBACK
        sectionTitle('Support & Feedback'),
        sectionCard(
          child: Column(
            children: [
              actionRow(
                icon: Icons.chat_bubble_outline_rounded,
                title: 'Share Feedback',
                subtitle: 'Tell us how we can improve',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const FeedbackPage(),
                    ),
                  );
                },
              ),
              const Divider(color: borderColor, height: 24),
              actionRow(
                icon: Icons.bug_report_outlined,
                title: 'Report a Bug',
                subtitle: "Let us know what's not working",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const FeedbackPage(
                        isBug: true,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),
      ],
    );
  }
}

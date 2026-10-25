// - Starts the app and defines its shared colors, theme, and input styles.
// - Provides the Map, Report, and Settings bottom navigation tabs.
// - Creates the shared barrier store and preserves page state between tabs.
import 'package:flutter/material.dart';

import 'store.dart';
import 'pages/map_page.dart';
import 'pages/report_page.dart';
import 'pages/settings_page.dart';

void main() => runApp(const CampusAccessApp());

class CampusAccessApp extends StatelessWidget {
  const CampusAccessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Campus Access',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.grey,
          primary: const Color(0xff505050),
        ),
        scaffoldBackgroundColor: const Color(0xfff5f5f7),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(),
        ),
      ),
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // All three tabs share the same reports.
  final store = BarrierStore();

  // 0 = Map, 1 = Report, 2 = Settings.
  int tab = 0;

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // Keeps each tab's state, including an unfinished report.
        child: IndexedStack(
          index: tab,
          children: [
            MapPage(store: store),
            ReportPage(
              store: store,
              onSubmitted: () {
                setState(() => tab = 0);
              },
            ),
            const SettingsPage(),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: (value) {
                setState(() => tab = value);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.map_outlined),
                  label: 'Map',
                ),
                NavigationDestination(
                  icon: Icon(Icons.warning_amber),
                  label: 'Report',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  label: 'Settings',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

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

        // University of Michigan color palette
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00274C),
          primary: const Color(0xFF00274C),
          onPrimary: Colors.white,
          secondary: const Color(0xFFFFCB05),
          onSecondary: const Color(0xFF00274C),
          surface: Colors.white,
          onSurface: const Color(0xFF172B4D),
        ),

        scaffoldBackgroundColor: const Color(0xFFF7F9FC),

        // Text field styling
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE1E6EC),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE1E6EC),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFF00274C),
              width: 2,
            ),
          ),
        ),

        // Elevated button styling
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00274C),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
        ),

        // Navigation bar styling
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFFFCB05),
          elevation: 0,
        ),

        // Card styling
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(
              color: Color(0xFFE1E6EC),
            ),
          ),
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

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'screens/auth_screen.dart';
import 'theme.dart';

void main() => runApp(const CampusFlowApp());

class CampusFlowApp extends StatelessWidget {
  const CampusFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (context, mode, _) => MaterialApp(
        title: 'CampusFlow',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        darkTheme: appDarkTheme,
        themeMode: mode,
        home: const TitleScreen(),
      ),
    );
  }
}

class TitleScreen extends StatelessWidget {
  const TitleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset('assets/logo.jpg', height: 120),
            ),
            const SizedBox(height: 16),
            Text('CampusFlow', style: text.headlineLarge),
            const SizedBox(height: 8),
            Text('Gérez vos échéances', style: text.bodyLarge),
            const SizedBox(height: 8),
            Text(
              DateFormat('dd/MM/yyyy').format(DateTime.now()),
              style: text.bodyLarge,
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                ),
                child: const Text('Commencer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
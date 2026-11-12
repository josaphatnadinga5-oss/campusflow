import 'screens/echeances_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'theme.dart';

void main() => runApp(const CampusFlowApp());

class CampusFlowApp extends StatelessWidget {
  const CampusFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusFlow',
      theme: appTheme,
      home: const TitleScreen(),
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
            Image.asset('assets/logo.jpg', height: 120),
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
        FilledButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const EcheancesScreen()),
          ),
          child: const Text('Commencer'),
        ),
          ],
        ),
      ),
    );
  }
}
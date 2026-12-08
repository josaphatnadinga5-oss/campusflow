import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import 'auth_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final text = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = user?.name ?? 'Invité';

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 16),
          Center(
            child: CircleAvatar(
              radius: 44,
              child: Text(
                name.substring(0, 1).toUpperCase(),
                style: text.headlineLarge,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(child: Text(name, style: text.headlineSmall)),
          Center(child: Text(user?.email ?? '')),
          const SizedBox(height: 24),
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Mode sombre'),
              value: isDark,
              onChanged: (v) =>
              themeMode.value = v ? ThemeMode.dark : ThemeMode.light,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Se déconnecter'),
              onTap: () {
                AuthService.instance.logout();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                      (route) => false,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
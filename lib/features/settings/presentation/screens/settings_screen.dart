import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budget_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:budget_app/config/routes/app_router.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authController = ref.watch(authControllerProvider);
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(context, 'Account'),
          _buildSettingItem(
            context,
            icon: Icons.person,
            title: 'Profile',
            onTap: () => Navigator.pushNamed(context, AppRouter.profile),
          ),
          _buildSettingItem(
            context,
            icon: Icons.security,
            title: 'Security',
            onTap: () {
              // Navigate to security settings
            },
          ),
          _buildSettingItem(
            context,
            icon: Icons.notifications,
            title: 'Notifications',
            onTap: () {
              // Navigate to notification settings
            },
          ),
          const Divider(),
          _buildSectionHeader(context, 'Appearance'),
          _buildSettingItem(
            context,
            icon: Icons.dark_mode,
            title: 'Dark Mode',
            trailing: Switch(
              value: theme.brightness == Brightness.dark,
              onChanged: (value) {
                // Toggle theme
              },
            ),
            onTap: () {},
          ),
          const Divider(),
          _buildSectionHeader(context, 'Support'),
          _buildSettingItem(
            context,
            icon: Icons.help,
            title: 'Help Center',
            onTap: () {
              // Navigate to help center
            },
          ),
          _buildSettingItem(
            context,
            icon: Icons.privacy_tip,
            title: 'Privacy Policy',
            onTap: () {
              // Navigate to privacy policy
            },
          ),
          _buildSettingItem(
            context,
            icon: Icons.description,
            title: 'Terms of Service',
            onTap: () {
              // Navigate to terms of service
            },
          ),
          const Divider(),
          _buildSettingItem(
            context,
            icon: Icons.logout,
            title: 'Logout',
            textColor: Colors.red,
            onTap: () async {
              await authController.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context, 
                  AppRouter.login, 
                  (route) => false,
                );
              }
            },
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'App Version 1.0.0',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  Widget _buildSettingItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Widget? trailing,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: textColor ?? Theme.of(context).iconTheme.color),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
        ),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

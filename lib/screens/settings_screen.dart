import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          // Security Section
          _buildSectionHeader(context, 'Security'),
          SwitchListTile(
            title: const Text('Biometric Lock'),
            subtitle: const Text('Require fingerprint or face ID to open app'),
            value: settings.biometricEnabled,
            onChanged: (value) async {
              if (value) {
                final canAuth = await _checkBiometricAvailability(context);
                if (canAuth) {
                  ref.read(settingsProvider.notifier).setBiometricEnabled(true);
                }
              } else {
                ref.read(settingsProvider.notifier).setBiometricEnabled(false);
              }
            },
            secondary: const Icon(Icons.fingerprint),
          ),
          SwitchListTile(
            title: const Text('Auto-lock'),
            subtitle: const Text('Lock app when minimized'),
            value: settings.autoLockEnabled,
            onChanged: (value) {
              ref.read(settingsProvider.notifier).setAutoLockEnabled(value);
            },
            secondary: const Icon(Icons.lock_clock),
          ),

          const Divider(),

          // Privacy Section
          _buildSectionHeader(context, 'Privacy'),
          SwitchListTile(
            title: const Text('Hide masked numbers'),
            subtitle: const Text('Show only contact names in call history'),
            value: settings.hideMaskedNumbers,
            onChanged: (value) {
              ref.read(settingsProvider.notifier).setHideMaskedNumbers(value);
            },
            secondary: const Icon(Icons.visibility_off),
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever),
            title: const Text('Clear all data'),
            subtitle: const Text('Delete all contacts and call history'),
            onTap: () => _showClearDataDialog(context, ref),
          ),

          const Divider(),

          // Call Settings Section
          _buildSectionHeader(context, 'Call Settings'),
          SwitchListTile(
            title: const Text('Show caller ID'),
            subtitle: const Text('Display your masked number to recipients'),
            value: settings.showCallerID,
            onChanged: (value) {
              ref.read(settingsProvider.notifier).setShowCallerID(value);
            },
            secondary: const Icon(Icons.perm_identity),
          ),
          SwitchListTile(
            title: const Text('Record call history'),
            subtitle: const Text('Save call logs locally'),
            value: settings.recordCallHistory,
            onChanged: (value) {
              ref.read(settingsProvider.notifier).setRecordCallHistory(value);
            },
            secondary: const Icon(Icons.history),
          ),

          const Divider(),

          // About Section
          _buildSectionHeader(context, 'About'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('App version'),
            subtitle: Text('1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy policy'),
            onTap: () {
              // TODO: Show privacy policy
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Privacy policy - Coming soon')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Terms of service'),
            onTap: () {
              // TODO: Show terms
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Terms of service - Coming soon')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Future<bool> _checkBiometricAvailability(BuildContext context) async {
    final localAuth = LocalAuthentication();

    try {
      final canCheckBiometrics = await localAuth.canCheckBiometrics;
      final isDeviceSupported = await localAuth.isDeviceSupported();

      if (!canCheckBiometrics || !isDeviceSupported) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Biometric authentication not available'),
            ),
          );
        }
        return false;
      }

      final didAuthenticate = await localAuth.authenticate(
        localizedReason: 'Enable biometric lock',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      return didAuthenticate;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
      return false;
    }
  }

  void _showClearDataDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all data?'),
        content: const Text(
          'This will permanently delete all contacts, call history, and settings. '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () {
              // TODO: Implement clear all data
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All data cleared')),
              );
            },
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }
}

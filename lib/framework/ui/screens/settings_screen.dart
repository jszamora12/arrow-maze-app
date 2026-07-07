import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';

/// Pantalla de ajustes: idioma, sonido y cuenta (login/registro/logout).
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _email = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final vm = ref.watch(settingsViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: Text(strings.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(strings.language),
            trailing: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'es', label: Text('ES')),
                ButtonSegment(value: 'en', label: Text('EN')),
              ],
              selected: {vm.locale},
              onSelectionChanged: (s) => vm.setLocale(s.first),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.volume_up),
            title: Text(strings.sound),
            value: vm.soundEnabled,
            onChanged: vm.setSoundEnabled,
          ),
          const Divider(height: 32),
          Text(strings.account, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (vm.isAuthenticated) ...[
            ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.green),
              title: Text(strings.sessionActive),
            ),
            OutlinedButton.icon(
              onPressed: vm.logout,
              icon: const Icon(Icons.logout),
              label: Text(strings.logout),
            ),
          ] else ...[
            TextField(
              controller: _email,
              decoration: InputDecoration(labelText: strings.email),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _username,
              decoration: InputDecoration(
                labelText: '${strings.username} (${strings.register.toLowerCase()})',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _password,
              decoration: InputDecoration(labelText: strings.password),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            if (vm.authFailed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  strings.authError,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: vm.isBusy
                        ? null
                        : () => vm.login(_email.text.trim(), _password.text),
                    child: Text(strings.login),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: vm.isBusy
                        ? null
                        : () => vm.register(
                              _email.text.trim(),
                              _username.text.trim(),
                              _password.text,
                            ),
                    child: Text(strings.register),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_buttons.dart';

/// Pantalla de ajustes: preferencias (idioma, sonido, vibración) y cuenta
/// (login/registro/logout), separadas en secciones claras.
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
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          _SectionHeader(title: strings.preferences),
          ListTile(
            leading: const Icon(Icons.language,
                color: AppColors.textSecondary),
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
            secondary: const Icon(Icons.graphic_eq,
                color: AppColors.textSecondary),
            title: Text(strings.soundEffects),
            value: vm.sfxEnabled,
            onChanged: vm.setSfxEnabled,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.music_note,
                color: AppColors.textSecondary),
            title: Text(strings.music),
            value: vm.musicEnabled,
            onChanged: vm.setMusicEnabled,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.vibration,
                color: AppColors.textSecondary),
            title: Text(strings.vibration),
            value: vm.vibrationEnabled,
            onChanged: vm.setVibrationEnabled,
          ),
          const SizedBox(height: AppSpacing.xl),
          _SectionHeader(title: strings.account),
          const SizedBox(height: AppSpacing.sm),
          if (vm.isAuthenticated) ...[
            ListTile(
              leading:
                  const Icon(Icons.check_circle, color: AppColors.primary),
              title: Text(strings.sessionActive),
            ),
            const SizedBox(height: AppSpacing.sm),
            SecondaryButton(
              icon: Icons.logout,
              label: strings.logout,
              onPressed: vm.logout,
            ),
          ] else ...[
            TextField(
              controller: _email,
              decoration: InputDecoration(
                labelText: strings.email,
                prefixIcon: const Icon(Icons.alternate_email,
                    color: AppColors.textSecondary),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _username,
              decoration: InputDecoration(
                labelText:
                    '${strings.username} (${strings.register.toLowerCase()})',
                prefixIcon: const Icon(Icons.person_outline,
                    color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _password,
              decoration: InputDecoration(
                labelText: strings.password,
                prefixIcon: const Icon(Icons.lock_outline,
                    color: AppColors.textSecondary),
              ),
              obscureText: true,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (vm.authFailed)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(
                  strings.authError,
                  style: const TextStyle(color: AppColors.danger),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: strings.login,
                    onPressed: vm.isBusy
                        ? null
                        : () => vm.login(_email.text.trim(), _password.text),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: SecondaryButton(
                    label: strings.register,
                    onPressed: vm.isBusy
                        ? null
                        : () => vm.register(
                              _email.text.trim(),
                              _username.text.trim(),
                              _password.text,
                            ),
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

/// Encabezado de sección: caption en mayúsculas + línea divisoria.
class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(width: AppSpacing.md),
          const Expanded(child: Divider(color: AppColors.outline)),
        ],
      ),
    );
  }
}

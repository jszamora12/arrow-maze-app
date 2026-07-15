import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../adapters/viewmodels/settings_view_model.dart';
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
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  
  bool _isLoginMode = true;

  @override
  void dispose() {
    _email.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit(SettingsViewModel vm) async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_isLoginMode) {
      if (await vm.hasLocalProgress()) {
        if (!mounted) return;
        final strings = ref.read(stringsProvider);
        final proceed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(strings.localProgressWarningTitle),
            content: Text(strings.localProgressWarningBody),
            actions: [
              TertiaryButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                label: strings.cancel,
              ),
              PrimaryButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                label: strings.merge,
              ),
            ],
          ),
        );
        if (proceed != true) return;
      }
      vm.login(_email.text.trim(), _password.text);
    } else {
      vm.register(
        _email.text.trim(),
        _username.text.trim(),
        _password.text,
      );
    }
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
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _email,
                    decoration: InputDecoration(
                      labelText: strings.email,
                      prefixIcon: const Icon(Icons.alternate_email,
                          color: AppColors.textSecondary),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Requerido';
                      final regex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
                      if (!regex.hasMatch(val)) return 'Email inválido';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (!_isLoginMode) ...[
                    TextFormField(
                      controller: _username,
                      decoration: InputDecoration(
                        labelText: strings.username,
                        prefixIcon: const Icon(Icons.person_outline,
                            color: AppColors.textSecondary),
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Requerido';
                        final regex = RegExp(r'^[a-zA-Z0-9_]{3,20}$');
                        if (!regex.hasMatch(val)) {
                          return 'Entre 3 y 20 caracteres (sin espacios)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  TextFormField(
                    controller: _password,
                    decoration: InputDecoration(
                      labelText: strings.password,
                      prefixIcon: const Icon(Icons.lock_outline,
                          color: AppColors.textSecondary),
                    ),
                    obscureText: true,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Requerido';
                      if (val.length < 6) return 'Mínimo 6 caracteres';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (vm.authFailed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Text(
                        strings.authError,
                        style: const TextStyle(color: AppColors.danger),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  PrimaryButton(
                    label: _isLoginMode ? strings.login : strings.register,
                    onPressed: vm.isBusy ? null : () => _submit(vm),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: vm.isBusy
                        ? null
                        : () {
                            setState(() {
                              _isLoginMode = !_isLoginMode;
                              _formKey.currentState?.reset();
                            });
                          },
                    child: Text(
                      _isLoginMode
                          ? strings.noAccountPrompt
                          : strings.alreadyHaveAccountPrompt,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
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

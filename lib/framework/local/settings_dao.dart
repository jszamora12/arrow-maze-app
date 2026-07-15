import 'package:hive/hive.dart';

/// DAO Hive de las preferencias del usuario (idioma y sonido).
class SettingsDao {
  static const boxName = 'settings';
  static const _localeKey = 'locale';
  static const _legacySoundKey = 'sound';
  static const _sfxKey = 'sfx';
  static const _musicKey = 'music';
  static const _vibrationKey = 'vibration';
  static const _tutorialKey = 'tutorial';

  final Box<dynamic> _box;

  SettingsDao(this._box);

  String get locale => _box.get(_localeKey, defaultValue: 'es') as String;

  /// El toggle único de sonido anterior sirve de default al separar canales
  /// (quien tenía el sonido apagado no quiere que la migración se lo encienda).
  bool get _legacySound =>
      _box.get(_legacySoundKey, defaultValue: true) as bool;

  bool get sfxEnabled => _box.get(_sfxKey, defaultValue: _legacySound) as bool;

  bool get musicEnabled =>
      _box.get(_musicKey, defaultValue: _legacySound) as bool;

  Future<void> saveLocale(String code) => _box.put(_localeKey, code);

  Future<void> saveSfxEnabled(bool enabled) => _box.put(_sfxKey, enabled);

  Future<void> saveMusicEnabled(bool enabled) => _box.put(_musicKey, enabled);

  bool get vibrationEnabled =>
      _box.get(_vibrationKey, defaultValue: true) as bool;

  Future<void> saveVibrationEnabled(bool enabled) =>
      _box.put(_vibrationKey, enabled);

  bool get hasSeenTutorial =>
      _box.get(_tutorialKey, defaultValue: false) as bool;

  Future<void> saveHasSeenTutorial(bool value) =>
      _box.put(_tutorialKey, value);
}

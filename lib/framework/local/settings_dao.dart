import 'package:hive/hive.dart';

/// DAO Hive de las preferencias del usuario (idioma y sonido).
class SettingsDao {
  static const boxName = 'settings';
  static const _localeKey = 'locale';
  static const _soundKey = 'sound';
  static const _vibrationKey = 'vibration';

  final Box<dynamic> _box;

  SettingsDao(this._box);

  String get locale => _box.get(_localeKey, defaultValue: 'es') as String;

  bool get soundEnabled => _box.get(_soundKey, defaultValue: true) as bool;

  Future<void> saveLocale(String code) => _box.put(_localeKey, code);

  Future<void> saveSoundEnabled(bool enabled) => _box.put(_soundKey, enabled);

  bool get vibrationEnabled =>
      _box.get(_vibrationKey, defaultValue: true) as bool;

  Future<void> saveVibrationEnabled(bool enabled) =>
      _box.put(_vibrationKey, enabled);
}

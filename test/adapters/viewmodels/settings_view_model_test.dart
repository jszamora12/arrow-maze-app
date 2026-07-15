import 'dart:io';

import 'package:arrow_maze_app/adapters/viewmodels/settings_view_model.dart';
import 'package:arrow_maze_app/application/use_cases/base_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/use_case.dart';
import 'package:arrow_maze_app/framework/local/session_dao.dart';
import 'package:arrow_maze_app/framework/local/settings_dao.dart';
import 'package:arrow_maze_app/framework/remote/api_client.dart';
import 'package:arrow_maze_app/framework/remote/auth_remote_gateway.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import '../../application/support.dart' show FakePlayerRepository;

/// ApiClient falso solo para el flujo de auth.
class _FakeApiClient implements ApiClient {
  final bool failing;

  _FakeApiClient({this.failing = false});

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async => null;

  @override
  Future<dynamic> post(String path, {Object? body}) async {
    if (failing) throw Exception('credenciales inválidas');
    return {'token': 'jwt-test'};
  }
}

class _FakeSyncProgressUseCase implements UseCase<NoParams, void> {
  @override
  Future<void> execute(NoParams input) async {}
}

void main() {
  late Directory tempDir;
  late SessionDao session;
  late SettingsDao settings;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_settings');
    Hive.init(tempDir.path);
    session = SessionDao(await Hive.openBox<dynamic>(SessionDao.boxName));
    settings = SettingsDao(await Hive.openBox<dynamic>(SettingsDao.boxName));
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  SettingsViewModel buildViewModel({
    bool authFailing = false,
    UseCase<NoParams, void>? syncProgress,
  }) =>
      SettingsViewModel(
        settings: settings,
        auth: AuthRemoteGateway(_FakeApiClient(failing: authFailing)),
        sessionReader: session,
        sessionWriter: session,
        syncProgress: syncProgress ?? _FakeSyncProgressUseCase(),
        playerRepo: FakePlayerRepository(),
      );

  group('SettingsViewModel', () {
    test('should_default_to_spanish_with_all_channels_on_when_fresh', () {
      final vm = buildViewModel();

      expect(vm.locale, 'es');
      expect(vm.sfxEnabled, isTrue);
      expect(vm.musicEnabled, isTrue);
      expect(vm.vibrationEnabled, isTrue);
    });

    test('should_persist_sfx_and_music_channels_independently', () async {
      // Arrange
      final vm = buildViewModel();

      // Act: apagar solo la música
      await vm.setMusicEnabled(false);

      // Assert: sobrevive a un ViewModel nuevo y no arrastra a los efectos
      final reloaded = buildViewModel();
      expect(reloaded.musicEnabled, isFalse);
      expect(reloaded.sfxEnabled, isTrue);
    });

    test('should_persist_vibration_preference_when_changed', () async {
      // Arrange
      final vm = buildViewModel();

      // Act
      await vm.setVibrationEnabled(false);

      // Assert: el cambio sobrevive a un ViewModel nuevo (persistido en Hive)
      expect(buildViewModel().vibrationEnabled, isFalse);
    });

    test('should_persist_locale_when_changed', () async {
      // Arrange
      final vm = buildViewModel();

      // Act
      await vm.setLocale('en');

      // Assert: el cambio sobrevive a un ViewModel nuevo (persistido en Hive)
      expect(buildViewModel().locale, 'en');
    });

    test('should_store_token_and_report_session_when_login_succeeds',
        () async {
      // Arrange
      final vm = buildViewModel();

      // Act
      await vm.login('a@b.com', 'secret123');

      // Assert
      expect(vm.isAuthenticated, isTrue);
      expect(vm.authFailed, isFalse);
      expect(await session.authToken(), 'jwt-test');
    });

    test('should_flag_failure_and_stay_anonymous_when_login_fails', () async {
      // Arrange
      final vm = buildViewModel(authFailing: true);

      // Act
      await vm.login('a@b.com', 'wrong');

      // Assert
      expect(vm.isAuthenticated, isFalse);
      expect(vm.authFailed, isTrue);
    });

    test('should_clear_session_when_logging_out', () async {
      // Arrange
      final vm = buildViewModel();
      await vm.login('a@b.com', 'secret123');

      // Act
      await vm.logout();

      // Assert
      expect(vm.isAuthenticated, isFalse);
      expect(await session.authToken(), isNull);
    });
  });
}

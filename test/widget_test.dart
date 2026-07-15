import 'dart:io';

import 'package:arrow_maze_app/adapters/viewmodels/settings_view_model.dart';
import 'package:arrow_maze_app/application/use_cases/base_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/use_case.dart';
import 'package:arrow_maze_app/framework/i18n/app_strings.dart';
import 'package:arrow_maze_app/framework/local/session_dao.dart';
import 'package:arrow_maze_app/framework/local/settings_dao.dart';
import 'package:arrow_maze_app/framework/remote/api_client.dart';
import 'package:arrow_maze_app/framework/remote/auth_remote_gateway.dart';
import 'package:arrow_maze_app/framework/ui/providers.dart';
import 'package:arrow_maze_app/framework/ui/screens/menu_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'application/support.dart' show FakePlayerRepository;

class _FakeApiClient implements ApiClient {
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async => null;

  @override
  Future<dynamic> post(String path, {Object? body}) async => {'token': 't'};
}

class _NoopSync implements UseCase<NoParams, void> {
  @override
  Future<void> execute(NoParams input) async {}
}

void main() {
  late Directory tempDir;
  late SessionDao session;
  late SettingsDao settings;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_menu');
    Hive.init(tempDir.path);
    session = SessionDao(await Hive.openBox<dynamic>(SessionDao.boxName));
    settings = SettingsDao(await Hive.openBox<dynamic>(SettingsDao.boxName));
    // El tutorial ya fue visto: el menú no debe navegar a él al arrancar.
    await settings.saveHasSeenTutorial(true);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  testWidgets('should_show_title_and_play_button_when_menu_opens',
      (tester) async {
    final settingsVm = SettingsViewModel(
      settings: settings,
      auth: AuthRemoteGateway(_FakeApiClient()),
      sessionReader: session,
      sessionWriter: session,
      syncProgress: _NoopSync(),
      playerRepo: FakePlayerRepository(),
    );
    // No se dispone a mano: el ChangeNotifierProvider libera el notifier del
    // override al desmontarse el ProviderScope.

    // Se sobreescriben los providers para no depender del contenedor de DI real.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          stringsProvider.overrideWithValue(AppStrings.es),
          settingsViewModelProvider.overrideWith((ref) => settingsVm),
        ],
        child: const MaterialApp(home: MenuScreen()),
      ),
    );
    await tester.pump(); // corre el postFrame del chequeo de tutorial

    expect(find.text('Arrow Maze'), findsOneWidget);
    expect(find.text('Jugar'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
  });
}

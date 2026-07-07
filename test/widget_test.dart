import 'package:arrow_maze_app/framework/i18n/app_strings.dart';
import 'package:arrow_maze_app/framework/ui/providers.dart';
import 'package:arrow_maze_app/framework/ui/screens/menu_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('should_show_title_and_play_button_when_menu_opens',
      (tester) async {
    // Arrange & Act: se sobreescribe stringsProvider para no depender del
    // contenedor de DI (el composition root real requiere Hive y red)
    await tester.pumpWidget(
      ProviderScope(
        overrides: [stringsProvider.overrideWithValue(AppStrings.es)],
        child: const MaterialApp(home: MenuScreen()),
      ),
    );

    // Assert
    expect(find.text('Arrow Maze'), findsOneWidget);
    expect(find.text('Jugar'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
  });
}

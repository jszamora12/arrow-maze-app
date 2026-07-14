import 'package:arrow_maze_app/framework/ui/screens/cube_game_screen.dart';
import 'package:arrow_maze_app/framework/ui/widgets/cube/cube_game_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fase 3 — smoke test: la pantalla del cubo jugable se monta y pinta sin
/// excepciones, con su HUD.
void main() {
  testWidgets('should_render_cube_game_with_hud', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CubeGameScreen()));
    await tester.pump();

    expect(find.byType(CubeGameView), findsOneWidget);
    // El HUD muestra las flechas restantes (el nivel demo trae 4).
    expect(find.textContaining('flechas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

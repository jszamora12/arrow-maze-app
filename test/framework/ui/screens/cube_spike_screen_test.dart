import 'package:arrow_maze_app/framework/ui/screens/cube_spike_screen.dart';
import 'package:arrow_maze_app/framework/ui/widgets/cube/cube_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fase 0 — smoke test de runtime: el cubo se pinta sin excepciones y responde
/// a la rotación por arrastre.
void main() {
  String caption(WidgetTester tester) =>
      tester.widget<Text>(find.textContaining('caras visibles')).data!;

  testWidgets('should_render_a_visible_face_without_errors', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CubeSpikeScreen()));

    expect(find.byType(CubeView), findsOneWidget);
    // En la vista inicial (3/4) la cara frontal mira a la cámara.
    expect(find.text('FRONT'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('should_change_visible_faces_when_dragged', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CubeSpikeScreen()));

    final before = caption(tester);
    await tester.drag(find.byType(CubeView), const Offset(180, 0));
    await tester.pump();

    expect(caption(tester), isNot(before));
    expect(tester.takeException(), isNull);
  });
}

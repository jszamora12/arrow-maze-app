// Solver de puzzles por backtracking, compartido por los tests de assets e
// integración. No es un archivo de test (sin main).
import 'package:arrow_maze_app/domain/cube/cube_firing_service.dart';
import 'package:arrow_maze_app/domain/cube/surface_board.dart';
import 'package:arrow_maze_app/domain/entities/board.dart';
import 'package:arrow_maze_app/domain/value_objects/arrow_id.dart';
import 'package:arrow_maze_app/domain/value_objects/position.dart';

/// Busca un orden de disparo que despeje todas las flechas de [board], o
/// `null` si no existe. No muta el tablero: simula con conjuntos.
List<ArrowId>? solveClearingOrder(Board board) {
  final walls = board.wallPositions;
  final tiles = {for (final t in board.cells) t.position};
  final bodies = {for (final a in board.arrows) a.id: a.body};
  final arrowsById = {for (final a in board.arrows) a.id: a};

  bool canExit(ArrowId id, Set<ArrowId> remaining) {
    final arrow = arrowsById[id]!;
    final occupied = <Position>{
      for (final other in remaining)
        if (other != id) ...bodies[other]!,
    };
    final maxSteps = tiles.length + arrow.length + 2;
    for (var step = 1; step <= maxSteps; step++) {
      final moved = arrow.translatedBody(step);
      for (final pos in moved) {
        if (occupied.contains(pos) || walls.contains(pos)) return false;
      }
      if (moved.every((pos) => !tiles.contains(pos))) return true;
    }
    return false;
  }

  final failed = <String>{};

  List<ArrowId>? search(Set<ArrowId> remaining) {
    if (remaining.isEmpty) return [];
    final key = (remaining.map((a) => a.value).toList()..sort()).join(',');
    if (failed.contains(key)) return null;

    for (final id in remaining) {
      if (!canExit(id, remaining)) continue;
      final rest = search(remaining.difference({id}));
      if (rest != null) return [id, ...rest];
    }
    failed.add(key);
    return null;
  }

  return search(bodies.keys.toSet());
}

/// Versión para el cubo: busca un orden que despeje toda la [SurfaceBoard]
/// reusando la física real ([CubeFiringService]). No muta el tablero: prueba
/// con subconjuntos de flechas. Devuelve el orden, o `null` si no hay solución.
List<ArrowId>? solveCubeClearingOrder(SurfaceBoard board) {
  const firing = CubeFiringService();
  final byId = {for (final a in board.arrows) a.id: a};

  bool canExit(ArrowId id, Set<ArrowId> remaining) {
    final subset = [for (final r in remaining) byId[r]!];
    final candidate = SurfaceBoard(
      id: board.id,
      surface: board.surface,
      walls: board.walls,
      arrows: subset,
    );
    return firing.fire(candidate, id).isCleared;
  }

  final failed = <String>{};

  List<ArrowId>? search(Set<ArrowId> remaining) {
    if (remaining.isEmpty) return [];
    final key = (remaining.map((a) => a.value).toList()..sort()).join(',');
    if (failed.contains(key)) return null;

    for (final id in remaining) {
      if (!canExit(id, remaining)) continue;
      final rest = search(remaining.difference({id}));
      if (rest != null) return [id, ...rest];
    }
    failed.add(key);
    return null;
  }

  return search(byId.keys.toSet());
}

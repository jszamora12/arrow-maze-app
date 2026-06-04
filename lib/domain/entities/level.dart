import '../value_objects/difficulty.dart';
import '../value_objects/level_config.dart';
import '../value_objects/level_id.dart';
import 'board.dart';

/// A designed level: its layout plus the rules that score and bound it.
///
/// Entity identified by [LevelId]. It owns the [board] layout (the Composite +
/// graph the player will solve), its [difficulty] tier and its [config]
/// (par moves, optional time limit, base points). [number] is the 1-based order
/// used for progression and unlocking.
///
/// Whether a level is *unlocked* is deliberately not stored here — that is per
/// player progress, owned by the player-progress repository, not by the level
/// definition itself (SRP/aggregate boundaries).
class Level {
  final LevelId id;
  final int number;
  final Difficulty difficulty;
  final Board board;
  final LevelConfig config;

  Level({
    required this.id,
    required this.number,
    required this.difficulty,
    required this.board,
    required this.config,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Level && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Level(#$number, $id, $difficulty)';
}

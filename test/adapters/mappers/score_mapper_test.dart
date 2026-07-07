import 'package:arrow_maze_app/adapters/mappers/score_mapper.dart';
import 'package:arrow_maze_app/adapters/models/score_data.dart';
import 'package:arrow_maze_app/domain/value_objects/score.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ScoreMapper', () {
    test('should_roundtrip_score_when_mapping_to_data_and_back', () {
      // Arrange
      const score = Score(points: 850, moves: 4, time: Duration(seconds: 32));

      // Act
      final data = ScoreMapper.toData(score);
      final restored = ScoreMapper.toDomain(data);

      // Assert
      expect(restored, score);
    });

    test('should_serialize_time_as_seconds_when_mapping_to_data', () {
      const data = ScoreData(points: 100, moves: 2, timeSeconds: 45);

      final score = ScoreMapper.toDomain(data);

      expect(score.time, const Duration(seconds: 45));
      expect(ScoreMapper.toData(score).timeSeconds, 45);
    });
  });
}

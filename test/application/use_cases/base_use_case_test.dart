import 'package:arrow_maze_app/application/use_cases/base_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

/// Caso de uso de prueba que registra el orden de las llamadas del Template Method.
class _RecordingUseCase extends BaseUseCase<int, int> {
  final List<String> calls = [];
  bool failValidation = false;

  @override
  Future<void> validate(int input) async {
    calls.add('validate');
    if (failValidation) throw ArgumentError('entrada inválida');
  }

  @override
  Future<int> run(int input) async {
    calls.add('run');
    return input * 2;
  }
}

void main() {
  group('BaseUseCase (Template Method)', () {
    test('should_run_validate_before_run_when_executed', () async {
      // Arrange
      final useCase = _RecordingUseCase();

      // Act
      final result = await useCase.execute(5);

      // Assert
      expect(result, 10);
      expect(useCase.calls, ['validate', 'run']);
    });

    test('should_skip_run_when_validation_fails', () async {
      // Arrange
      final useCase = _RecordingUseCase()..failValidation = true;

      // Act & Assert
      await expectLater(useCase.execute(5), throwsArgumentError);
      expect(useCase.calls, ['validate']); // run nunca se ejecutó
    });
  });
}

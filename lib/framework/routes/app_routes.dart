import 'package:flutter/material.dart';

import '../../domain/value_objects/level_id.dart';
import '../../domain/value_objects/score.dart';
import '../ui/screens/game_over_screen.dart';
import '../ui/screens/game_screen.dart';
import '../ui/screens/leaderboard_screen.dart';
import '../ui/screens/level_select_screen.dart';
import '../ui/screens/menu_screen.dart';
import '../ui/screens/settings_screen.dart';
import '../ui/screens/victory_screen.dart';

/// Argumentos tipados de las rutas con parámetros.
class GameArgs {
  final LevelId levelId;
  const GameArgs(this.levelId);
}

class VictoryArgs {
  final LevelId levelId;
  final int levelNumber;
  final Score score;
  const VictoryArgs(this.levelId, this.levelNumber, this.score);
}

class DefeatArgs {
  final LevelId levelId;
  const DefeatArgs(this.levelId);
}

/// Tabla de navegación de la app.
class AppRoutes {
  static const menu = '/';
  static const levels = '/levels';
  static const game = '/game';
  static const victory = '/victory';
  static const defeat = '/defeat';
  static const settings = '/settings';
  static const leaderboard = '/leaderboard';

  static Route<dynamic>? onGenerateRoute(RouteSettings route) {
    switch (route.name) {
      case menu:
        return MaterialPageRoute(builder: (_) => const MenuScreen());
      case levels:
        return MaterialPageRoute(builder: (_) => const LevelSelectScreen());
      case game:
        final args = route.arguments as GameArgs;
        return MaterialPageRoute(builder: (_) => GameScreen(args: args));
      case victory:
        final args = route.arguments as VictoryArgs;
        return MaterialPageRoute(builder: (_) => VictoryScreen(args: args));
      case defeat:
        final args = route.arguments as DefeatArgs;
        return MaterialPageRoute(builder: (_) => GameOverScreen(args: args));
      case settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case leaderboard:
        final levelId = route.arguments as LevelId;
        return MaterialPageRoute(
          builder: (_) => LeaderboardScreen(levelId: levelId),
        );
    }
    return null;
  }
}

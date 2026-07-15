import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

import '../../domain/value_objects/level_id.dart';
import '../ui/theme/app_tokens.dart';
import '../../domain/value_objects/score.dart';
import '../ui/screens/cube_game_screen.dart';
import '../ui/screens/cube_level_select_screen.dart';
import '../ui/screens/cube_spike_screen.dart';
import '../ui/screens/game_over_screen.dart';
import '../ui/screens/game_screen.dart';
import '../ui/screens/leaderboard_screen.dart';
import '../ui/screens/level_select_screen.dart';
import '../ui/screens/menu_screen.dart';
import '../ui/screens/settings_screen.dart';
import '../ui/screens/tutorial_screen.dart';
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
  final bool is3d;
  const VictoryArgs(this.levelId, this.levelNumber, this.score,
      {this.is3d = false});
}

class DefeatArgs {
  final LevelId levelId;
  final bool is3d;
  const DefeatArgs(this.levelId, {this.is3d = false});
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
  static const cubeSpike = '/cube-spike';
  static const cubeLevels = '/cube-levels';
  static const cubeGame = '/cube-game';
  static const tutorial = '/tutorial';

  static Route<dynamic>? onGenerateRoute(RouteSettings route) {
    switch (route.name) {
      case menu:
        return _fadeThrough(route, const MenuScreen());
      case tutorial:
        return _fadeThrough(route, const TutorialScreen());
      case levels:
        return _fadeThrough(route, const LevelSelectScreen());
      case game:
        final args = route.arguments as GameArgs;
        return _sharedAxis(route, GameScreen(args: args));
      case victory:
        final args = route.arguments as VictoryArgs;
        return _sharedAxis(route, VictoryScreen(args: args));
      case defeat:
        final args = route.arguments as DefeatArgs;
        return _sharedAxis(route, GameOverScreen(args: args));
      case settings:
        return _fadeThrough(route, const SettingsScreen());
      case leaderboard:
        final levelId = route.arguments as LevelId;
        return _fadeThrough(route, LeaderboardScreen(levelId: levelId));
      case cubeSpike:
        return _fadeThrough(route, const CubeSpikeScreen());
      case cubeLevels:
        return _fadeThrough(route, const CubeLevelSelectScreen());
      case cubeGame:
        final args = route.arguments as GameArgs;
        return _sharedAxis(route, CubeGameScreen(args: args));
    }
    return null;
  }

  /// Navegación entre secciones: fade-through (Material motion).
  static Route<T> _fadeThrough<T>(RouteSettings settings, Widget page) =>
      PageRouteBuilder<T>(
        settings: settings,
        transitionDuration: AppDurations.medium,
        reverseTransitionDuration: AppDurations.medium,
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (_, animation, secondaryAnimation, child) =>
            FadeThroughTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          fillColor: AppColors.background,
          child: child,
        ),
      );

  /// Entrar/salir del flujo de juego: shared-axis horizontal (drill-in).
  static Route<T> _sharedAxis<T>(RouteSettings settings, Widget page) =>
      PageRouteBuilder<T>(
        settings: settings,
        transitionDuration: AppDurations.medium,
        reverseTransitionDuration: AppDurations.medium,
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (_, animation, secondaryAnimation, child) =>
            SharedAxisTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          transitionType: SharedAxisTransitionType.horizontal,
          fillColor: AppColors.background,
          child: child,
        ),
      );
}

import 'dart:convert';

import 'package:flutter/services.dart';

import '../../adapters/models/level_data.dart';
import '../../adapters/repositories/data_sources.dart';

/// Siembra la caché local con los 15 niveles empaquetados como assets.
///
/// Garantiza la regla offline-first: la primera pantalla de selección de
/// niveles funciona sin red ni backend. Si el backend luego publica un
/// catálogo más nuevo, LevelRepositoryImpl lo sobreescribe al refrescar.
class AssetLevelSeeder {
  /// Niveles planos (2D) de la progresión principal: `level_01`..`level_20`.
  static const int flatLevelCount = 20;

  /// Niveles de cubo (3D), un modo aparte: `level_21`..`level_23` (ids cube-0X).
  static const int cubeLevelCount = 3;

  /// Total de niveles empaquetados (se cargan `level_01`..`level_{levelCount}`).
  static const int levelCount = flatLevelCount + cubeLevelCount;

  /// Versión del catálogo empaquetado. Subirla invalida la caché local y
  /// fuerza la re-siembra (v2 = puzzle de flechas enredadas; v3 = puntas
  /// alineadas al segmento final del cuerpo; v4 = niveles 21-23 sobre cubo 3D;
  /// v5 = niveles de cubo con formas en L/U, no solo rectas; v6 = paredes
  /// decorativas en los niveles de cubo; v7 = re-siembra para restaurar los
  /// niveles de cubo en cachés que el catálogo remoto había sobreescrito).
  static const int formatVersion = 7;

  final AssetBundle _bundle;
  final ILevelLocalDataSource _local;

  AssetLevelSeeder(this._bundle, this._local);

  Future<void> seedIfNeeded() async {
    final cached = await _local.readLevels();
    final version = await _local.readCatalogVersion();
    if (cached.isNotEmpty && version >= formatVersion) return;

    final levels = <LevelData>[];
    for (var i = 1; i <= levelCount; i++) {
      final raw = await _bundle.loadString(
        'assets/levels/level_${i.toString().padLeft(2, '0')}.json',
      );
      levels.add(parseAssetLevel(raw));
    }
    await _local.saveLevels(levels);
    await _local.saveCatalogVersion(formatVersion);
  }

  /// El asset lleva el layout como objeto anidado (legible para el diseñador);
  /// el contrato interno lo transporta como cadena JSON (Published Language).
  static LevelData parseAssetLevel(String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return LevelData(
      id: json['id'] as String,
      number: json['number'] as int,
      difficulty: json['difficulty'] as String,
      layoutJson: jsonEncode(json['layout']),
      parMoves: json['parMoves'] as int,
      timeLimitSeconds: json['timeLimit'] as int?,
    );
  }
}

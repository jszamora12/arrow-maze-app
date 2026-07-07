import 'package:flutter/material.dart';

import '../../../domain/entities/cell.dart';
import '../../../domain/value_objects/cell_id.dart';
import 'cell_widget.dart';
import 'player_widget.dart';

/// El tablero completo: proyecta el grafo de celdas del dominio sobre una
/// cuadrícula usando la Position de cada celda.
class BoardWidget extends StatelessWidget {
  final List<Cell> cells;
  final CellId? playerCellId;
  final List<CellId> trail;
  final void Function(CellId) onCellTap;

  const BoardWidget({
    super.key,
    required this.cells,
    required this.onCellTap,
    this.playerCellId,
    this.trail = const [],
  });

  @override
  Widget build(BuildContext context) {
    if (cells.isEmpty) return const SizedBox.shrink();

    final rows = cells.map((c) => c.position.row).reduce((a, b) => a > b ? a : b) + 1;
    final cols = cells.map((c) => c.position.col).reduce((a, b) => a > b ? a : b) + 1;
    final byPosition = {for (final c in cells) (c.position.row, c.position.col): c};

    return AspectRatio(
      aspectRatio: cols / rows,
      child: Column(
        children: [
          for (var r = 0; r < rows; r++)
            Expanded(
              child: Row(
                children: [
                  for (var c = 0; c < cols; c++)
                    Expanded(child: _cellAt(byPosition[(r, c)])),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _cellAt(Cell? cell) {
    if (cell == null) return const SizedBox.shrink();
    return CellWidget(
      cell: cell,
      isPlayerHere: cell.id == playerCellId,
      isOnTrail: trail.contains(cell.id),
      onTap: () => onCellTap(cell.id),
      player: const PlayerWidget(),
    );
  }
}

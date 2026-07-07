import 'package:flutter/material.dart';

import '../../../domain/entities/cell.dart';

/// Una celda del tablero. La capa Framework decide el visual de cada tipo
/// (el dominio no sabe renderizarse: la Regla de Dependencia se respeta
/// mapeando aquí tipo → apariencia).
class CellWidget extends StatelessWidget {
  final Cell cell;
  final bool isPlayerHere;
  final bool isOnTrail;
  final VoidCallback? onTap;
  final Widget? player;

  const CellWidget({
    super.key,
    required this.cell,
    this.isPlayerHere = false,
    this.isOnTrail = false,
    this.onTap,
    this.player,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: cell.isInteractive ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: _background(scheme),
          borderRadius: BorderRadius.circular(8),
          border: isOnTrail
              ? Border.all(color: Colors.amber, width: 2)
              : Border.all(color: Colors.transparent, width: 2),
        ),
        child: Stack(
          children: [
            Center(child: _icon(scheme)),
            if (isPlayerHere && player != null) player!,
          ],
        ),
      ),
    );
  }

  Color _background(ColorScheme scheme) {
    final c = cell;
    if (c is WallCell) return Colors.blueGrey.shade800;
    if (c is EmptyCell) return Colors.transparent;
    if (c is ExitCell) return Colors.green.shade200;
    return scheme.surfaceContainerHighest;
  }

  Widget _icon(ColorScheme scheme) {
    final c = cell;
    if (c is ArrowCell) {
      // El orden del enum es horario empezando en up: index = cuartos de giro.
      return AnimatedRotation(
        turns: c.direction.index / 4,
        duration: const Duration(milliseconds: 150),
        child: Icon(Icons.arrow_upward, size: 28, color: scheme.primary),
      );
    }
    if (c is ExitCell) {
      return Icon(Icons.flag, size: 26, color: Colors.green.shade800);
    }
    return const SizedBox.shrink();
  }
}

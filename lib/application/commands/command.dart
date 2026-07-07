/// **Command** (interfaz): encapsula una acción del jugador como un objeto, de
/// modo que pueda ejecutarse de forma uniforme y, en la Fase 7, encolarse en un
/// historial para soportar deshacer/rehacer (undo/redo).
abstract interface class Command {
  /// Ejecuta la acción sobre su receptor.
  void execute();
}

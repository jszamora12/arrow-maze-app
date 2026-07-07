/// Contrato común de todo caso de uso de la aplicación.
///
/// Es el "Component" del patrón **Decorator**: los casos de uso concretos
/// ([BaseUseCase] y sus subclases) y los decoradores AOP (logging, manejo de
/// excepciones, autorización) implementan esta misma interfaz, de modo que un
/// ViewModel no distingue entre un caso de uso desnudo y uno envuelto (OCP:
/// se añaden aspectos sin tocar los casos de uso existentes).
abstract interface class UseCase<Input, Output> {
  Future<Output> execute(Input input);
}

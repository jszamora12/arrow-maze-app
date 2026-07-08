# Casos de Uso de la App — Resumen para el diagramador (rediseño de mecánica)

> Actualización del diagrama de la **capa de Casos de Uso de la App** tras el
> rediseño (2026-07-07). Tablas de añadido/eliminado/cambiado respecto al
> diagrama anterior. La arquitectura de la capa no cambia: todos los casos de
> uso extienden `BaseUseCase<Input, Output>` (**Template Method**: `execute` =
> `validate` + `run`), implementan la interfaz `UseCase<I, O>` (Component del
> **Decorator** AOP) y dependen de puertos de dominio (DIP). Los decoradores
> AOP (Logging, ExceptionHandling, Authorized) y el puerto `ISessionProvider`
> quedan intactos.

## AÑADIDO

| Elemento | Tipo | Firma / detalle | Dependencias |
|---|---|---|---|
| `FireArrowUseCase` | Caso de uso (central del juego) | `BaseUseCase<FireArrowCommand, FireResult>` — ejecuta el comando de disparo y aplica la política de cierre: tablero despejado → calcula score (**Strategy** vía `ScoringService`) y `session.win(score)`; presupuesto agotado con flechas → `session.lose()` | `ScoringService`; el comando lleva `ArrowFiringService` |
| `FireArrowCommand` | **Command** concreto | `execute()` → `session.fire(arrowId, firing)`; expone `result: FireResult?` tras ejecutar (habilita historial/undo futuro) | `GameSession`, `ArrowId`, `ArrowFiringService` |
| `RotateArrowUseCase` | Caso de uso (acción opcional con penitencia) | `BaseUseCase<RotateArrowCommand, GameState>` — rota la punta gastando 1 movimiento; si el último movimiento se gasta rotando, pierde ahí mismo | — |
| `RotateArrowCommand` | **Command** concreto | `execute()` → `session.rotateArrow(arrowId)` | `GameSession`, `ArrowId` |

## ELIMINADO

| Elemento | Motivo |
|---|---|
| `ResolvePathUseCase` | No hay camino que resolver: el disparo es la acción atómica |
| `CheckVictoryUseCase` | La política de cierre vive ahora dentro de `FireArrowUseCase` (victoria/derrota se evalúan tras cada acción) |
| `RotateCellUseCase` + `RotateCellCommand` | Las celdas ya no rotan; rotar es una acción sobre la **flecha**, con penitencia (`RotateArrowUseCase`) |

## CAMBIADO

| Elemento | Antes | Ahora |
|---|---|---|
| `GameServiceFacade` (**Facade**, capa Adapters) | `loadLevel / rotate(celda) / resolvePath / checkVictory / submitScore` | `loadLevel / fire(session, arrowId) / rotate(session, arrowId) / submitScore` — mismos decoradores AOP aplicados desde DI |
| Pila AOP en DI | Logging(ExceptionHandling(uc)) sobre 6 casos de uso | Igual, sobre los 5 actuales: LoadLevels, LoadLevel, FireArrow, RotateArrow, SubmitScore |

## SIN CAMBIOS (verificar en el diagrama)

| Elemento | Nota |
|---|---|
| `UseCase<I, O>` + `BaseUseCase` (**Template Method**) | Igual |
| `LoadLevelsUseCase` | Igual (catálogo + política de desbloqueo por progresión) |
| `LoadLevelUseCase` | Misma firma `LevelId → GameSession`; internamente el **Builder/Director** construye el tablero nuevo (tiles + flechas) |
| `SubmitScoreUseCase` | Igual (`IScoreRepository` + `IPlayerRepository`) |
| `Command` (interfaz) | Igual; cambian los comandos concretos (ver tablas) |
| Decoradores AOP: `LoggingUseCaseDecorator`, `ExceptionHandlingUseCaseDecorator`, `AuthorizedUseCaseDecorator` | Intactos |
| Puertos: `ILogger`, `ISessionProvider`, `ILevelRepository`, `IPlayerRepository`, `IScoreRepository` | Intactos |

## Flujo principal (para el diagrama de secuencia, si aplica)

1. UI (tap sobre una celda) → `GameViewModel.fireAt(position)`
2. VM hace hit-test (`board.arrowAt`) → `GameServiceFacade.fire(session, arrowId)`
3. Facade → `FireArrowUseCase.execute(FireArrowCommand)` (envuelto por Logging + ExceptionHandling)
4. Command → `GameSession.fire(arrowId, ArrowFiringService)` — **gasta 1 movimiento siempre**; el servicio simula la traslación rígida
5. Use case cierra: victoria (score por **Strategy** + `win`) o derrota (`lose`) o sigue jugando
6. VM refleja la fase, persiste el score (`SubmitScoreUseCase`) al ganar y dispara sonidos

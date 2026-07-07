# Dominio de la App — Resumen para el diagramador (rediseño de mecánica)

> Actualización del diagrama de clases de la **capa de Dominio de la App**
> tras el rediseño de la mecánica (2026-07-07): el juego real es *despejar
> flechas enredadas tocándolas*, no rotar celdas y caminar hacia una meta.
> Este documento lista exactamente qué se añade, qué se elimina y qué cambia
> respecto al diagrama V.1.2 aprobado. Los patrones aprobados se conservan:
> State, Composite, Strategy, Factory Method, Builder/Director, Value
> Objects, puertos de repositorio y GameSession como raíz de agregado.

## Mecánica (contexto para leer el diagrama)

- El tablero es una colección de **tiles** (suelo/pared) con forma
  posiblemente irregular. No hay celda de inicio ni meta.
- Cada **flecha** ocupa varias celdas contiguas (cuerpo tipo serpiente) y
  tiene una punta con dirección. El jugador la **toca para dispararla**: se
  traslada rígidamente en su dirección y se despeja solo si sale entera sin
  cruzar otra flecha ni una pared.
- **Cada acción gasta 1 movimiento** del presupuesto del nivel (salga o
  choque). Victoria = tablero sin flechas; derrota = presupuesto agotado.
- Acción opcional con penitencia: **rotar** la punta 90° también gasta 1
  movimiento.

## AÑADIDO (clases nuevas)

| Clase | Tipo | Atributos / métodos clave | Relaciones |
|---|---|---|---|
| `Arrow` | Entidad | `id: ArrowId`, `body: List<Position>` (cola→cabeza), `direction: Direction` (mutable), `colorIndex: int`; `head`, `length`, `occupies(Position)`, `translatedBody(steps)`, `rotate()` | Implementa `Interactive` (ISP); agregada por `Board` (composición 0..*); invariantes de contigüidad y no-repetición en el constructor |
| `ArrowId` | Value Object | `value: String`, igualdad por valor | Identidad de `Arrow` |
| `FireResult` | Value Object | `arrowId`, `outcome: FireOutcome`, `blockedBy: ArrowId?`, `blockedByWall: bool`, `isCleared` | Devuelto por `ArrowFiringService.fire` y `GameSession.fire` |
| `FireOutcome` | Enum (VO) | `cleared`, `blocked` | Parte de `FireResult` |
| `ArrowFiringService` | Servicio de dominio | `fire(Board, ArrowId): FireResult` — simula la traslación rígida paso a paso; choca con cuerpos ajenos o paredes; despeja al salir de los tiles | Usa `Board`, `Arrow`; el `GameSession` lo recibe por parámetro (doble despacho DDD) |
| `FloorCell` | Entidad (subtipo de `Cell`) | `isTraversable = true` | Producto de `FloorCellFactory` |

## ELIMINADO (quitar del diagrama)

| Clase | Motivo |
|---|---|
| `Player` | Ya no hay personaje que camina |
| `PlayerMovementService` | Sin movimiento por pasos |
| `PathResolutionService` | Sin camino inicio→meta que resolver |
| `ArrowCell` | La flecha ya no es una celda: es la entidad multi-celda `Arrow` |
| `EmptyCell` | La forma irregular se modela por *ausencia* de tile |
| `ExitCell` | No existe la meta |
| `MoveStatus`, `PathOutcome`, `MoveResult`, `PathResult` (traversal) | Reemplazados por `FireOutcome`/`FireResult` |
| Aristas del grafo dirigido en `Board` (`connect`, `neighbor`, `startCellId`) | El tablero ya no es un grafo de adyacencias: es forma (tiles) + flechas |

## CAMBIADO (actualizar en el diagrama)

| Clase | Antes | Ahora |
|---|---|---|
| `Board` | Grafo dirigido de celdas + Composite + `startCellId` + aristas | Colección irregular de tiles (mismo **Composite** `root: BoardComponent`) + flechas. API: `hasTileAt`, `tileAt`, `isWallAt`, `wallPositions`, `arrows`, `arrowById`, `arrowAt(Position)` (hit-test del tap), `removeArrow`, `remainingArrows`, `isCleared`. Invariantes: flechas sobre suelo, sin solaparse, un tile por posición |
| `Cell` | Abstracta con `isTraversable`, `isInteractive`, `isExit`; subtipos Arrow/Wall/Empty/Exit | Abstracta con solo `isTraversable`; subtipos `FloorCell` y `WallCell`. Sigue siendo hoja del **Composite** y producto del **Factory Method** |
| `Interactive` (ISP) | Implementada por `ArrowCell` (rotar celda) | Archivo propio; implementada por `Arrow` (rotar punta = acción opcional con penitencia) |
| `CellType` / fábricas | `arrow, wall, empty, exit` | `floor, wall` (`FloorCellFactory`, `WallCellFactory`; `CellFactoryProvider` igual) |
| `GameSession` | `rotate(CellId)`, `moveCount`, victoria vía CheckVictory | `fire(ArrowId, ArrowFiringService): FireResult` y `rotateArrow(ArrowId)` — **ambas gastan 1 movimiento siempre**; `movesUsed`, `movesRemaining`, `isBoardCleared`, `isOutOfMoves`. Conserva `begin/pause/resume/tick/win/lose` y el **State** intacto |
| `LevelConfig` | `parMoves` (par de referencia), `timeLimit` causaba derrota | `moveLimit` (**presupuesto de movimientos**, condición de derrota); `timeLimit` opcional solo presiona el score |
| `MovesAndTimeScoringStrategy` | basePoints − penalización por movimiento extra − tiempo | basePoints + **bono por movimiento restante** − penalización por segundo, piso 0, × multiplicador de dificultad (misma interfaz **Strategy**, mismo `TimeAttackScoringStrategy` alternativo) |
| `Position` | `step(Direction)` | + `translated(Direction, steps)` y `isAdjacentTo(Position)` (soporte de la traslación rígida y la contigüidad del cuerpo) |
| `JsonBoardBuilder` / `BoardFromJsonDirector` (**Builder**) | `addCell/addEdge` + metadata con startCellId | `addCell/addArrow` + metadata solo `BoardId`. Formato JSON: `{id, cells:[{id,type,row,col}], arrows:[{id,color,direction,body:[{row,col}]}]}` |

## SIN CAMBIOS (verificar que el diagrama los conserva tal cual)

`Direction` (VO, con `clockwise`), `CellId`, `LevelId`, `BoardId`,
`Difficulty` (multiplicador), `Score` (Comparable), `Level` (entidad),
`GameState` y sus 5 estados concretos (**State**), `BoardComponent` /
`BoardGroup` (**Composite**), `ScoringService` (contexto **Strategy**),
puertos `ILevelRepository` / `IPlayerRepository` / `IScoreRepository`.

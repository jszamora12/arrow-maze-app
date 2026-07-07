# Resumen estructurado del dominio — Arrow Maze (App)

> Documento de apoyo para generar el **Diagrama de Clases UML** en Lucid.
> Cubre la **Fase 1 (capa Domain)** completa. Todas las clases listadas pertenecen
> a la capa **Domain** de Clean Architecture (núcleo puro, sin dependencias de Flutter).
> Las capas Application, Adapters y Framework aún son stubs (fases posteriores).
>
> Convención de visibilidad: `+` público · `-` privado (prefijo `_` en Dart).

---

## 0. Catálogo de clases (vista general)

| # | Clase | Tipo | Paquete | Capa Clean | Patrón GoF | Rol en el patrón |
|---|-------|------|---------|-----------|------------|------------------|
| 1 | `Direction` | enum | value_objects | Domain | — | Value Object |
| 2 | `Position` | clase concreta | value_objects | Domain | — | Value Object |
| 3 | `CellId` | clase concreta | value_objects | Domain | — | Value Object (identidad) |
| 4 | `LevelId` | clase concreta | value_objects | Domain | — | Value Object (identidad) |
| 5 | `Difficulty` | enum | value_objects | Domain | — | Value Object |
| 6 | `Score` | clase concreta | value_objects | Domain | — | Value Object (Comparable) |
| 7 | `LevelConfig` | clase concreta | value_objects | Domain | — | Value Object |
| 8 | `MoveStatus` | enum | value_objects | Domain | — | Value Object |
| 9 | `PathOutcome` | enum | value_objects | Domain | — | Value Object |
| 10 | `MoveResult` | clase concreta | value_objects | Domain | — | Value Object |
| 11 | `PathResult` | clase concreta | value_objects | Domain | — | Value Object |
| 12 | `BoardComponent` | clase abstracta | entities | Domain | Composite | Component |
| 13 | `Interactive` | interfaz | entities | Domain | — (soporte ISP) | Interfaz de capacidad |
| 14 | `Cell` | clase abstracta | entities | Domain | Composite / Factory Method | Leaf / Product |
| 15 | `ArrowCell` | clase concreta | entities | Domain | Factory Method | ConcreteProduct |
| 16 | `WallCell` | clase concreta | entities | Domain | Factory Method | ConcreteProduct |
| 17 | `EmptyCell` | clase concreta | entities | Domain | Factory Method | ConcreteProduct |
| 18 | `ExitCell` | clase concreta | entities | Domain | Factory Method | ConcreteProduct |
| 19 | `BoardGroup` | clase concreta | entities | Domain | Composite | Composite |
| 20 | `Board` | clase concreta | entities | Domain | Composite (cliente) | Aggregate Root |
| 21 | `Player` | clase concreta | entities | Domain | — | Entity |
| 22 | `Level` | clase concreta | entities | Domain | — | Entity |
| 23 | `GameSession` | clase concreta | entities | Domain | State (contexto) | Aggregate Root |
| 24 | `CellType` | enum | factories | Domain | Factory Method | Selector de producto |
| 25 | `CellFactory` | clase abstracta | factories | Domain | Factory Method | Creator |
| 26 | `ArrowCellFactory` | clase concreta | factories | Domain | Factory Method | ConcreteCreator |
| 27 | `WallCellFactory` | clase concreta | factories | Domain | Factory Method | ConcreteCreator |
| 28 | `EmptyCellFactory` | clase concreta | factories | Domain | Factory Method | ConcreteCreator |
| 29 | `ExitCellFactory` | clase concreta | factories | Domain | Factory Method | ConcreteCreator |
| 30 | `CellFactoryProvider` | clase concreta | factories | Domain | Abstract Factory (despacho) | Registro de fábricas |
| 31 | `GameState` | clase abstracta | states | Domain | State | State (abstracto) |
| 32 | `MenuState` | clase concreta | states | Domain | State | ConcreteState |
| 33 | `PlayingState` | clase concreta | states | Domain | State | ConcreteState |
| 34 | `PausedState` | clase concreta | states | Domain | State | ConcreteState |
| 35 | `VictoryState` | clase concreta | states | Domain | State | ConcreteState |
| 36 | `GameOverState` | clase concreta | states | Domain | State | ConcreteState |
| 37 | `InvalidStateTransitionException` | clase concreta | states | Domain | — | Excepción |
| 38 | `ScoringStrategy` | clase abstracta | services | Domain | Strategy | Strategy (abstracto) |
| 39 | `MovesAndTimeScoringStrategy` | clase concreta | services | Domain | Strategy | ConcreteStrategy |
| 40 | `TimeAttackScoringStrategy` | clase concreta | services | Domain | Strategy | ConcreteStrategy |
| 41 | `ScoringService` | clase concreta | services | Domain | Strategy | Context |
| 42 | `PlayerMovementService` | clase concreta | services | Domain | — | Domain Service |
| 43 | `PathResolutionService` | clase concreta | services | Domain | — | Domain Service |
| 44 | `ILevelRepository` | interfaz | ports | Domain (puerto) | — (soporte DIP) | Repository Port |
| 45 | `IPlayerRepository` | interfaz | ports | Domain (puerto) | — (soporte DIP) | Repository Port |
| 46 | `IScoreRepository` | interfaz | ports | Domain (puerto) | — (soporte DIP) | Repository Port |

---

## 1. Value Objects

### `Direction` «enum»
| Valores |
|---------|
| `up`, `right`, `down`, `left` |

| Método (getter) | Retorno | Descripción |
|-----------------|---------|-------------|
| `+ clockwise` | `Direction` | Rota 90° horario |
| `+ counterClockwise` | `Direction` | Rota 90° antihorario |
| `+ opposite` | `Direction` | Dirección opuesta (180°) |

### `Position` «Value Object»
| Atributo | Tipo |
|----------|------|
| `+ row` | `int` |
| `+ col` | `int` |

| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ step` | `direction: Direction` | `Position` |
| `+ operator ==` | `other: Object` | `bool` |
| `+ hashCode` | — | `int` |

### `CellId` «Value Object (identidad)»
| Atributo | Tipo |
|----------|------|
| `+ value` | `String` |

(igualdad por valor: `==`, `hashCode`)

### `LevelId` «Value Object (identidad)»
| Atributo | Tipo |
|----------|------|
| `+ value` | `String` |

(igualdad por valor: `==`, `hashCode`)

### `Difficulty` «enum»
| Valor | scoreMultiplier |
|-------|-----------------|
| `easy` | `1.0` |
| `medium` | `1.5` |
| `hard` | `2.0` |

| Atributo | Tipo |
|----------|------|
| `+ scoreMultiplier` | `double` |

### `Score` «Value Object» — `implements Comparable<Score>`
| Atributo | Tipo |
|----------|------|
| `+ points` | `int` |
| `+ moves` | `int` |
| `+ time` | `Duration` |

| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ compareTo` | `other: Score` | `int` |
| `+ operator ==` | `other: Object` | `bool` |

### `LevelConfig` «Value Object»
| Atributo | Tipo |
|----------|------|
| `+ parMoves` | `int` |
| `+ timeLimit` | `Duration?` |
| `+ basePoints` | `int` |

| Método (getter) | Retorno |
|-----------------|---------|
| `+ isTimed` | `bool` |

### `MoveStatus` «enum»
`moved`, `reachedExit`, `blocked`, `offBoard`

### `PathOutcome` «enum»
`reachedExit`, `blocked`, `offBoard`, `looped`

### `MoveResult` «Value Object»
| Atributo | Tipo |
|----------|------|
| `+ status` | `MoveStatus` |
| `+ to` | `CellId?` |

| Método (getter) | Retorno |
|-----------------|---------|
| `+ didMove` | `bool` |

### `PathResult` «Value Object»
| Atributo | Tipo |
|----------|------|
| `+ path` | `List<CellId>` |
| `+ outcome` | `PathOutcome` |

| Método (getter) | Retorno |
|-----------------|---------|
| `+ isVictory` | `bool` |

---

## 2. Entidades + Composite

### `BoardComponent` «abstracta» — Composite: *Component*
| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ cellCount` (getter) | — | `int` |
| `+ collectCells` | — | `List<Cell>` |

### `Interactive` «interfaz» — capacidad ISP
| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ rotate` | — | `void` |

### `Cell` «abstracta» — Composite: *Leaf* · Factory Method: *Product*
| Atributo | Tipo |
|----------|------|
| `+ id` | `CellId` |
| `+ position` | `Position` |

| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ isTraversable` (getter, abstracto) | — | `bool` |
| `+ isInteractive` (getter, abstracto) | — | `bool` |
| `+ isExit` (getter, abstracto) | — | `bool` |
| `+ cellCount` (getter) | — | `int` |
| `+ collectCells` | — | `List<Cell>` |
| `+ operator ==` | `other: Object` | `bool` |

### `ArrowCell` «concreta» — `extends Cell implements Interactive`
| Atributo | Tipo |
|----------|------|
| `+ direction` | `Direction` |

| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ rotate` | — | `void` |
| `+ isTraversable` = `true` / `isInteractive` = `true` / `isExit` = `false` | — | `bool` |

### `WallCell` «concreta» — `extends Cell`
`isTraversable=false`, `isInteractive=false`, `isExit=false`

### `EmptyCell` «concreta» — `extends Cell`
`isTraversable=false`, `isInteractive=false`, `isExit=false`

### `ExitCell` «concreta» — `extends Cell`
`isTraversable=true`, `isInteractive=false`, `isExit=true`

### `BoardGroup` «concreta» — Composite: *Composite* · `implements BoardComponent`
| Atributo | Tipo |
|----------|------|
| `+ name` | `String` |
| `+ children` | `List<BoardComponent>` |

| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ add` | `component: BoardComponent` | `void` |
| `+ remove` | `component: BoardComponent` | `void` |
| `+ cellCount` (getter) | — | `int` |
| `+ collectCells` | — | `List<Cell>` |

### `Board` «concreta» — *Aggregate Root* · cliente de Composite
| Atributo | Tipo |
|----------|------|
| `- _cells` | `Map<CellId, Cell>` |
| `- _edges` | `Map<CellId, Map<Direction, CellId>>` |
| `+ root` | `BoardGroup` |
| `+ startCellId` | `CellId` |

| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ Board` (factory) | `{root: BoardGroup, startCellId: CellId}` | `Board` |
| `+ connect` | `from: CellId, direction: Direction, to: CellId` | `void` |
| `+ neighbor` | `from: CellId, direction: Direction` | `Cell?` |
| `+ cellById` | `id: CellId` | `Cell` |
| `+ rotateCell` | `id: CellId` | `void` |
| `+ cellCount` (getter) | — | `int` |
| `+ cells` (getter) | — | `List<Cell>` |
| `+ interactiveCells` (getter) | — | `List<Cell>` |
| `+ startCell` (getter) | — | `Cell` |

### `Player` «concreta» — Entity
| Atributo | Tipo |
|----------|------|
| `- _currentCellId` | `CellId` |
| `- _trail` | `List<CellId>` |

| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ currentCellId` (getter) | — | `CellId` |
| `+ trail` (getter) | — | `List<CellId>` |
| `+ moveTo` | `cellId: CellId` | `void` |
| `+ reset` | `startCellId: CellId` | `void` |

### `Level` «concreta» — Entity
| Atributo | Tipo |
|----------|------|
| `+ id` | `LevelId` |
| `+ number` | `int` |
| `+ difficulty` | `Difficulty` |
| `+ board` | `Board` |
| `+ config` | `LevelConfig` |

(igualdad por identidad: `==`, `hashCode` sobre `id`)

### `GameSession` «concreta» — *Aggregate Root* · Context del patrón State
| Atributo | Tipo |
|----------|------|
| `+ level` | `Level` |
| `+ board` | `Board` |
| `+ player` | `Player` |
| `- _state` | `GameState` |
| `- _moveCount` | `int` |
| `- _elapsed` | `Duration` |
| `- _score` | `Score?` |

| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ state` (getter) | — | `GameState` |
| `+ moveCount` (getter) | — | `int` |
| `+ elapsed` (getter) | — | `Duration` |
| `+ score` (getter) | — | `Score?` |
| `+ begin` | — | `void` |
| `+ pause` | — | `void` |
| `+ resume` | — | `void` |
| `+ rotate` | `id: CellId` | `void` |
| `+ tick` | `delta: Duration` | `void` |
| `+ win` | `score: Score` | `void` |
| `+ lose` | — | `void` |

---

## 3. Factory Method

### `CellType` «enum»
`arrow`, `wall`, `empty`, `exit`

### `CellFactory` «abstracta» — *Creator*
| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ create` | `id: CellId, position: Position, {direction: Direction = up}` | `Cell` |

### `ArrowCellFactory` / `WallCellFactory` / `EmptyCellFactory` / `ExitCellFactory` «concretas» — *ConcreteCreator*
Cada una `extends CellFactory` y sobreescribe `create(...) → Cell` devolviendo su producto concreto
(`ArrowCell`, `WallCell`, `EmptyCell`, `ExitCell` respectivamente).

### `CellFactoryProvider` «concreta» — Registro estilo Abstract Factory
| Atributo | Tipo |
|----------|------|
| `- _fabricas` (static const) | `Map<CellType, CellFactory>` |

| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ forType` | `type: CellType` | `CellFactory` |

---

## 4. State (ciclo de vida del juego)

### `GameState` «abstracta» — *State*
| Método (getter) | Retorno |
|-----------------|---------|
| `+ name` | `String` |
| `+ canRotate` | `bool` |
| `+ canMove` | `bool` |
| `+ isTerminal` | `bool` |

| Método (transición) | Retorno | Default |
|---------------------|---------|---------|
| `+ start` | `GameState` | lanza excepción |
| `+ pause` | `GameState` | lanza excepción |
| `+ resume` | `GameState` | lanza excepción |
| `+ win` | `GameState` | lanza excepción |
| `+ lose` | `GameState` | lanza excepción |

### ConcreteStates — todos `extends GameState`
| Estado | canRotate | canMove | isTerminal | Transiciones válidas |
|--------|-----------|---------|-----------|----------------------|
| `MenuState` | false | false | false | `start → PlayingState` |
| `PlayingState` | **true** | **true** | false | `pause → PausedState`, `win → VictoryState`, `lose → GameOverState` |
| `PausedState` | false | false | false | `resume → PlayingState` |
| `VictoryState` | false | false | **true** | — (terminal) |
| `GameOverState` | false | false | **true** | — (terminal) |

### `InvalidStateTransitionException` «concreta» — `implements Exception`
| Atributo | Tipo |
|----------|------|
| `+ message` | `String` |

---

## 5. Strategy + Servicios de dominio

### `ScoringStrategy` «abstracta» — *Strategy*
| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ score` | `{config: LevelConfig, moves: int, elapsed: Duration, difficulty: Difficulty}` | `Score` |

### `MovesAndTimeScoringStrategy` «concreta» — *ConcreteStrategy* (default)
| Atributo | Tipo |
|----------|------|
| `+ penaltyPerExtraMove` | `int` (= 50) |
| `+ penaltyPerSecond` | `int` (= 5) |

Sobreescribe `score(...) → Score`.

### `TimeAttackScoringStrategy` «concreta» — *ConcreteStrategy*
| Atributo | Tipo |
|----------|------|
| `+ penaltyPerSecond` | `int` (= 10) |

Sobreescribe `score(...) → Score`.

### `ScoringService` «concreta» — *Context* del Strategy
| Atributo | Tipo |
|----------|------|
| `+ strategy` | `ScoringStrategy` |

| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ calculate` | `{config: LevelConfig, moves: int, elapsed: Duration, difficulty: Difficulty}` | `Score` |

### `PlayerMovementService` «concreta» — Domain Service
| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ step` | `board: Board, player: Player` | `MoveResult` |

### `PathResolutionService` «concreta» — Domain Service
| Atributo | Tipo |
|----------|------|
| `- _movement` | `PlayerMovementService` |

| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ resolve` | `board: Board` | `PathResult` |

---

## 6. Ports (interfaces de repositorio — soportan DIP)

### `ILevelRepository` «interfaz»
| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ getAll` | — | `Future<List<Level>>` |
| `+ getById` | `id: LevelId` | `Future<Level?>` |

### `IPlayerRepository` «interfaz»
| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ completedLevels` | — | `Future<Set<LevelId>>` |
| `+ markCompleted` | `id: LevelId` | `Future<void>` |

### `IScoreRepository` «interfaz»
| Método | Parámetros | Retorno |
|--------|-----------|---------|
| `+ save` | `levelId: LevelId, score: Score` | `Future<void>` |
| `+ best` | `levelId: LevelId` | `Future<Score?>` |
| `+ leaderboard` | `levelId: LevelId, {limit: int = 10}` | `Future<List<Score>>` |

---

## 7. Tabla maestra de relaciones

> Notación UML: `──▷` herencia (extends) · `┄┄▷` realización/implementación (implements) ·
> `◆──` composición · `◇──` agregación · `┄┄>` dependencia (usa/crea).
> La dirección se lee de **Origen → Destino**.

| Origen | Relación | Destino | Multiplicidad | Notas |
|--------|----------|---------|---------------|-------|
| `ArrowCell` | herencia ──▷ | `Cell` | — | |
| `WallCell` | herencia ──▷ | `Cell` | — | |
| `EmptyCell` | herencia ──▷ | `Cell` | — | |
| `ExitCell` | herencia ──▷ | `Cell` | — | |
| `Cell` | realización ┄┄▷ | `BoardComponent` | — | Cell es el *Leaf* |
| `ArrowCell` | realización ┄┄▷ | `Interactive` | — | única celda interactiva |
| `BoardGroup` | realización ┄┄▷ | `BoardComponent` | — | BoardGroup es el *Composite* |
| `BoardGroup` | agregación ◇── | `BoardComponent` | `1 → 0..*` (children) | núcleo del Composite (recursivo) |
| `Cell` | composición ◆── | `CellId` | `1 → 1` | identidad |
| `Cell` | composición ◆── | `Position` | `1 → 1` | |
| `ArrowCell` | composición ◆── | `Direction` | `1 → 1` | dirección actual |
| `Board` | composición ◆── | `BoardGroup` | `1 → 1` | `root` (raíz Composite) |
| `Board` | composición ◆── | `Cell` | `1 → 1..*` | índice `_cells` |
| `Board` | dependencia ┄┄> | `Direction` | — | etiqueta de aristas `_edges` |
| `Board` | dependencia ┄┄> | `Interactive` | — | cast en `rotateCell` |
| `Player` | dependencia ┄┄> | `CellId` | `1 → 1..*` | celda actual + trail |
| `Level` | composición ◆── | `LevelId` | `1 → 1` | identidad |
| `Level` | composición ◆── | `Difficulty` | `1 → 1` | |
| `Level` | agregación ◇── | `Board` | `1 → 1` | |
| `Level` | composición ◆── | `LevelConfig` | `1 → 1` | |
| `GameSession` | agregación ◇── | `Level` | `1 → 1` | el nivel existe por sí mismo |
| `GameSession` | agregación ◇── | `Board` | `1 → 1` | compartido con `Level` |
| `GameSession` | composición ◆── | `Player` | `1 → 1` | la sesión lo crea |
| `GameSession` | composición ◆── | `GameState` | `1 → 1` | estado actual (State) |
| `GameSession` | dependencia ┄┄> | `Score` | `1 → 0..1` | puntuación final opcional |
| `MenuState` | herencia ──▷ | `GameState` | — | |
| `PlayingState` | herencia ──▷ | `GameState` | — | |
| `PausedState` | herencia ──▷ | `GameState` | — | |
| `VictoryState` | herencia ──▷ | `GameState` | — | |
| `GameOverState` | herencia ──▷ | `GameState` | — | |
| `GameState` | dependencia ┄┄> | `GameState` | — | transiciones devuelven nuevo estado |
| `GameState` | dependencia ┄┄> | `InvalidStateTransitionException` | — | lanza en transición ilegal |
| `ArrowCellFactory` | herencia ──▷ | `CellFactory` | — | |
| `WallCellFactory` | herencia ──▷ | `CellFactory` | — | |
| `EmptyCellFactory` | herencia ──▷ | `CellFactory` | — | |
| `ExitCellFactory` | herencia ──▷ | `CellFactory` | — | |
| `CellFactory` | dependencia ┄┄> | `Cell` | — | crea productos |
| `ArrowCellFactory` | dependencia ┄┄> | `ArrowCell` | — | crea producto concreto |
| `WallCellFactory` | dependencia ┄┄> | `WallCell` | — | crea producto concreto |
| `EmptyCellFactory` | dependencia ┄┄> | `EmptyCell` | — | crea producto concreto |
| `ExitCellFactory` | dependencia ┄┄> | `ExitCell` | — | crea producto concreto |
| `CellFactoryProvider` | agregación ◇── | `CellFactory` | `1 → 4` | mapa de fábricas |
| `CellFactoryProvider` | dependencia ┄┄> | `CellType` | — | clave del mapa |
| `MovesAndTimeScoringStrategy` | realización ┄┄▷ | `ScoringStrategy` | — | |
| `TimeAttackScoringStrategy` | realización ┄┄▷ | `ScoringStrategy` | — | |
| `ScoringStrategy` | dependencia ┄┄> | `Score` | — | retorno |
| `ScoringStrategy` | dependencia ┄┄> | `LevelConfig` | — | parámetro |
| `ScoringStrategy` | dependencia ┄┄> | `Difficulty` | — | parámetro |
| `ScoringService` | agregación ◇── | `ScoringStrategy` | `1 → 1` | estrategia activa (intercambiable) |
| `ScoringService` | dependencia ┄┄> | `Score` | — | retorno |
| `PlayerMovementService` | dependencia ┄┄> | `Board` | — | parámetro |
| `PlayerMovementService` | dependencia ┄┄> | `Player` | — | parámetro (lo muta) |
| `PlayerMovementService` | dependencia ┄┄> | `MoveResult` | — | retorno |
| `PlayerMovementService` | dependencia ┄┄> | `ArrowCell` | — | lee dirección |
| `PathResolutionService` | composición ◆── | `PlayerMovementService` | `1 → 1` | inyectado (DIP) |
| `PathResolutionService` | dependencia ┄┄> | `Board` | — | parámetro |
| `PathResolutionService` | dependencia ┄┄> | `PathResult` | — | retorno |
| `Score` | realización ┄┄▷ | `Comparable<Score>` | — | ordenamiento leaderboard |
| `MoveResult` | composición ◆── | `MoveStatus` | `1 → 1` | |
| `MoveResult` | dependencia ┄┄> | `CellId` | `1 → 0..1` | celda destino |
| `PathResult` | composición ◆── | `PathOutcome` | `1 → 1` | |
| `PathResult` | dependencia ┄┄> | `CellId` | `1 → 0..*` | ruta |
| `ILevelRepository` | dependencia ┄┄> | `Level`, `LevelId` | — | tipos de retorno/parám. |
| `IPlayerRepository` | dependencia ┄┄> | `LevelId` | — | |
| `IScoreRepository` | dependencia ┄┄> | `Score`, `LevelId` | — | |

---

## 8. Patrones GoF — resumen para etiquetar en el diagrama

| Patrón | Categoría | Participantes | Estereotipo sugerido en Lucid |
|--------|-----------|---------------|-------------------------------|
| **Factory Method** | Creacional | `CellFactory` (Creator), `ArrowCellFactory`/`WallCellFactory`/`EmptyCellFactory`/`ExitCellFactory` (ConcreteCreator), `Cell`/subtipos (Product) | «Factory Method» |
| **Composite** | Estructural | `BoardComponent` (Component), `Cell` (Leaf), `BoardGroup` (Composite) | «Composite» |
| **Strategy** | Comportamiento | `ScoringStrategy` (Strategy), `MovesAndTime…`/`TimeAttack…` (ConcreteStrategy), `ScoringService` (Context) | «Strategy» |
| **State** | Comportamiento | `GameState` (State), `MenuState`/`PlayingState`/`PausedState`/`VictoryState`/`GameOverState` (ConcreteState), `GameSession` (Context) | «State» |

---

## 9. Notas para el diagramado en Lucid

- **Una sola capa (Domain).** Conviene encerrar todo en un paquete/contenedor "Domain — Núcleo
  puro" y, dentro, sub-agrupar por: `value_objects`, `entities`, `factories`, `states`,
  `services`, `ports`.
- **Color por patrón** (sugerencia de leyenda): Factory Method = azul · Composite = verde ·
  Strategy = naranja · State = morado · sin patrón (VOs/entidades/servicios/puertos) = gris.
- **Marcar los Aggregate Roots** (`Board`, `GameSession`) con un estereotipo «aggregate root».
- **Marcar los Value Objects** con «value object» y las entidades con «entity» (lenguaje DDD).
- Los **puertos** (`I*Repository`) van en un sub-grupo "ports" en el borde del Domain: serán
  implementados por adaptadores en la capa Adapters (flecha de realización que **entra** al
  Domain, cumpliendo la Regla de Dependencia). En este diagrama de Fase 1 los adaptadores aún
  no existen, así que basta dejar las interfaces.
- Para no saturar: las dependencias hacia Value Objects pequeños (`CellId`, `Position`,
  `Direction`) pueden omitirse o dibujarse delgadas; las relaciones clave a resaltar son las de
  los 4 patrones GoF más los Aggregate Roots.

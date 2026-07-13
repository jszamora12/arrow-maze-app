# Arrow Maze — Game (Flutter)

[![CI](https://github.com/jszamora12/arrow-maze-app/actions/workflows/ci.yml/badge.svg)](https://github.com/jszamora12/arrow-maze-app/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter)
![Tests](https://img.shields.io/badge/tests-185%20passing-39FF6A)
![License](https://img.shields.io/badge/license-MIT-blue)

Mobile clone of the casual puzzle **Arrow Maze — Escape Puzzle** (SayGames Ltd.),
built as the semester project for *Desarrollo de Software*. Companion backend:
[arrow-maze-backend](https://github.com/jszamora12/arrow-maze-backend).

## Description

Arrow Maze is a **tap-to-clear** puzzle. The board holds multi-cell **arrows**
(a snake-like body with a head that points in a direction) tangled on a
possibly irregular grid. Tapping an arrow **fires** it: the whole body slides
along its own path and clears the board only if it exits without crossing
another arrow or a wall. **Every action spends one move** from the level
budget (whether it clears or bounces); you win by clearing the board and lose
when the move budget runs out. Long-pressing an arrow rotates its head (a
penance move that also costs one move).

Built with **Flutter/Dart**, state via **Riverpod (MVVM)**, HTTP with **Dio**,
local persistence with **Hive**, and dependency injection with **get_it**.
The game is **offline-first**: 15 hand-tuned levels ship as bundled assets and
are fully playable without the backend.

## Demo / Screenshots

> _Add a GIF or screenshots of the neon board, journey map and victory replay._
> `docs/screenshots/` — pending capture on device.

## Architecture

The app follows **Clean Mobile Architecture** (Petros Efthymiou): four rings
where the **dependency rule** points strictly inward toward the pure Domain.
Source: [`docs/diagrams/clean-architecture.mmd`](docs/diagrams/clean-architecture.mmd).

```mermaid
flowchart TB
    subgraph FW["4 - Framework & Drivers"]
        UI["UI Widgets / Screens"]
        RIV["ViewModels (MVVM - Riverpod)"]
        DI["get_it (Composition Root)"]
        LOCAL["Hive DAOs (local)"]
        REMOTE["Dio Gateways (remote)"]
        AUDIO["AudioManager - HapticsManager (Singleton)"]
    end
    subgraph AD["3 - Interface Adapters"]
        REPOIMPL["Repository Impl"]
        MAP["Mappers"]
        FACADE["GameServiceFacade (Facade)"]
    end
    subgraph APP["2 - Application (Use Cases)"]
        UC["UseCase - BaseUseCase (Template Method)"]
        DEC["AOP Decorators: Logging - Exception - Authorized"]
        CMD["Commands: FireArrow - RotateArrow"]
    end
    subgraph DOM["1 - Domain (pure core)"]
        ENT["Entities: Arrow - Board - Cell - GameSession"]
        SVC["Services: ArrowFiringService - ScoringService"]
        PORT["Ports: ILevelRepository - IPlayerRepository - IScoreRepository"]
    end
    UI --> RIV --> FACADE --> UC --> DEC
    UC --> PORT
    DEC --> PORT
    CMD --> ENT
    REPOIMPL -.implements.-> PORT
    MAP --> ENT
    UC --> SVC --> ENT
```

- **Domain** (`lib/domain/`): entities, value objects, domain services and
  repository ports. Pure Dart, zero Flutter imports, unit-testable in isolation.
- **Application** (`lib/application/`): use cases (`UseCase<I,O>`), the
  `Command` pattern and the AOP decorators.
- **Adapters** (`lib/adapters/`): ViewModels, mappers, repository
  implementations and the `GameServiceFacade`.
- **Framework** (`lib/framework/`): Flutter UI, `get_it` DI, Hive DAOs, Dio
  gateways, audio/haptics, i18n.

## Class Diagram

Business-logic classes (domain + use cases) for the current **tap-to-clear**
mechanic; stereotypes mark the layer and the GoF pattern each class plays.
Source: [`docs/diagrams/class-diagram.mmd`](docs/diagrams/class-diagram.mmd).

```mermaid
classDiagram
    UseCase <|.. BaseUseCase
    UseCase <|.. LoggingUseCaseDecorator
    UseCase <|.. ExceptionHandlingUseCaseDecorator
    UseCase <|.. AuthorizedUseCaseDecorator
    BaseUseCase <|-- FireArrowUseCase
    BaseUseCase <|-- RotateArrowUseCase
    BaseUseCase <|-- LoadLevelUseCase
    BaseUseCase <|-- LoadLevelsUseCase
    BaseUseCase <|-- SubmitScoreUseCase
    LoggingUseCaseDecorator o-- UseCase : wraps
    Command <|.. FireArrowCommand
    Command <|.. RotateArrowCommand
    FireArrowUseCase ..> FireArrowCommand
    FireArrowUseCase o-- ScoringService
    LoadLevelUseCase ..> ILevelRepository
    LoadLevelUseCase ..> BoardFromJsonDirector
    LoadLevelsUseCase ..> IPlayerRepository
    SubmitScoreUseCase ..> IScoreRepository

    Cell <|-- FloorCell
    Cell <|-- WallCell
    BoardComponent <|.. Cell
    BoardComponent <|.. BoardGroup
    BoardComponent <|.. Board
    CellFactory ..> Cell : creates
    BoardFromJsonDirector ..> JsonBoardBuilder
    JsonBoardBuilder ..> CellFactory
    JsonBoardBuilder ..> Board : builds

    GameState <|-- MenuState
    GameState <|-- PlayingState
    GameState <|-- VictoryState
    GameState <|-- GameOverState

    ScoringStrategy <|.. MovesAndTimeScoringStrategy
    ScoringService o-- ScoringStrategy

    GameSession o-- Board
    GameSession o-- GameState
    GameSession ..> ArrowFiringService
    ArrowFiringService ..> Board
    Board o-- Arrow
    Board o-- BoardComponent

    UseCase : «interface»
    UseCase : +execute(I) O
    BaseUseCase : «Template Method»
    BaseUseCase : +execute(I) O
    BaseUseCase : #validate(I)
    BaseUseCase : #run(I) O
    FireArrowUseCase : «use case»
    RotateArrowUseCase : «use case»
    LoadLevelUseCase : «use case»
    LoadLevelsUseCase : «use case»
    SubmitScoreUseCase : «use case»
    LoggingUseCaseDecorator : «Decorator · AOP»
    ExceptionHandlingUseCaseDecorator : «Decorator · AOP»
    AuthorizedUseCaseDecorator : «Decorator · AOP»
    Command : «interface»
    Command : +execute()
    FireArrowCommand : «Command»
    RotateArrowCommand : «Command»

    GameSession : «aggregate root»
    GameSession : +fire(ArrowId) FireResult
    GameSession : +rotateArrow(ArrowId)
    GameSession : +movesRemaining int
    Board : «aggregate · Composite»
    Board : +arrowAt(Position) Arrow
    Board : +removeArrow(ArrowId)
    Arrow : «entity»
    Arrow : +body List
    Arrow : +direction Direction
    Cell : «abstract»
    Cell : +isTraversable bool
    FloorCell : «leaf»
    WallCell : «leaf»
    BoardComponent : «interface · Composite»
    BoardGroup : «composite»
    CellFactory : «Factory Method»
    JsonBoardBuilder : «Builder»
    BoardFromJsonDirector : «Director»

    ArrowFiringService : «domain service»
    ArrowFiringService : +fire(Board, ArrowId) FireResult
    ScoringService : «domain service»
    ScoringService : +calculate(...) Score
    ScoringStrategy : «Strategy»
    MovesAndTimeScoringStrategy : «Strategy»

    GameState : «State · abstract»
    MenuState : «State»
    PlayingState : «State»
    VictoryState : «State»
    GameOverState : «State»

    ILevelRepository : «port»
    IPlayerRepository : «port»
    IScoreRepository : «port»
```

## Design Patterns (GoF)

| Pattern | Category | Where | Purpose |
|---|---|---|---|
| **Factory Method** | Creational | [`cell_factory.dart`](lib/domain/factories/cell_factory.dart) | Create tile types (floor/wall) without concrete coupling |
| **Builder + Director** | Creational | [`json_board_builder.dart`](lib/domain/builders/json_board_builder.dart) | Assemble a `Board` step-by-step from level JSON |
| **Singleton** | Creational | [`audio_manager.dart`](lib/framework/audio/audio_manager.dart), [`haptics_manager.dart`](lib/framework/haptics/haptics_manager.dart) | Single audio / haptics instance |
| **Composite** | Structural | [`board_component.dart`](lib/domain/entities/board_component.dart) | Treat tile groups and tiles uniformly |
| **Adapter** | Structural | [`api_client.dart`](lib/framework/remote/api_client.dart), Hive DAOs | Wrap Dio / Hive behind internal contracts |
| **Facade** | Structural | [`game_service_facade.dart`](lib/adapters/facades/game_service_facade.dart) | One door to the game use cases for the ViewModel |
| **Strategy** | Behavioral | [`scoring_strategy.dart`](lib/domain/services/scoring_strategy.dart) | Swappable scoring algorithm |
| **Command** | Behavioral | [`fire_arrow_command.dart`](lib/application/commands/fire_arrow_command.dart) | Encapsulate player actions (enables undo/replay) |
| **State** | Behavioral | [`game_state.dart`](lib/domain/states/game_state.dart) | Menu/Playing/Paused/Victory/GameOver lifecycle |
| **Template Method** | Behavioral | [`base_use_case.dart`](lib/application/use_cases/base_use_case.dart) | `execute` = `validate` + `run` skeleton |
| **Observer** | Behavioral | ViewModels (`ChangeNotifier`) + Riverpod | UI reacts to game state changes |

## SOLID Principles

- **SRP** — `ArrowFiringService` (firing physics) is separate from the `Arrow`
  entity (its shape) and from `ScoringService`. Each has one reason to change.
- **OCP** — new tile types are new `CellFactory` subclasses; scoring algorithms
  are new `ScoringStrategy` implementations. No existing code is edited.
- **LSP** — `FloorCell` and `WallCell` are substitutable wherever a `Cell` is
  expected; callers ask `isTraversable`, never the concrete type.
- **ISP** — the `Interactive` capability (rotate) lives only on `Arrow`; tiles
  don't implement it.
- **DIP** — use cases depend on domain ports (`ILevelRepository`, …); the
  `get_it` composition root injects the concrete Hive/Dio implementations.

## AOP (Aspect-Oriented Programming)

Cross-cutting concerns are implemented **without AOP libraries**, using the
**Decorator** pattern over the shared `UseCase<I,O>` interface (SOLID strategy,
van Deursen & Seemann ch. 10):

- [`LoggingUseCaseDecorator`](lib/application/decorators/logging_use_case_decorator.dart) — logs start/success/failure and duration.
- [`ExceptionHandlingUseCaseDecorator`](lib/application/decorators/exception_handling_use_case_decorator.dart) — centralized retries and fallbacks.
- [`AuthorizedUseCaseDecorator`](lib/application/decorators/authorized_use_case_decorator.dart) — requires an active session (`ISessionProvider`) before protected use cases.

The stack is assembled once in the DI composition root, so use cases and
ViewModels stay unaware they are being observed.

## Getting Started

**Prerequisites:** Flutter 3.44+, Dart 3.12+.

```bash
flutter pub get
flutter run              # runs on the connected device / simulator
flutter run -d chrome    # or in the browser (no native toolchain needed)
```

To point at a running backend: `--dart-define=API_BASE_URL=http://localhost:3000`
(the app works fully offline without it).

## Running Tests

```bash
flutter analyze          # static analysis (0 issues)
flutter test             # full suite (185 tests): domain, use cases,
                         # data layer, view models, widgets, integration
```

## AI Usage

This project used AI assistance under the course policy. See
[AI_USAGE.md](AI_USAGE.md) for tools, per-task log and critical evaluation.

## Contributing

- **Conventional Commits** in English: `feat(scope): …`, `fix`, `test`, `docs`,
  `refactor`, `ci`, `chore`.
- Branch off `main`, open a pull request; CI (lint → test) must pass.

## License

MIT.

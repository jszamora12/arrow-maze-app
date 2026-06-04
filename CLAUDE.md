# CLAUDE.md — Arrow Maze Project Context

> Este archivo es el contexto persistente del proyecto. Léelo al inicio de cada sesión.
> Al terminar cada sesión, actualiza la sección "Estado actual" con lo que se completó.

---

## Qué es este proyecto

Clon funcional del juego casual **Arrow Maze** (SayGames Ltd.). Proyecto semestral de la materia
Desarrollo de Software. Lo desarrolla una sola persona. Fecha de entrega: **3 de julio de 2026**.
Vale 20 puntos (10% de la práctica).

El juego: tablero en cuadrícula con celdas que contienen flechas. El jugador toca celdas para
rotar su flecha. Una vez configurado el camino, el personaje se mueve automáticamente
siguiendo las flechas hasta llegar a la salida.

**Dos repositorios independientes:**
- `arrow-maze-app` → app móvil Flutter
- `arrow-maze-backend` → API REST NestJS

---

## Stack tecnológico (ya decidido, no cuestionar)

### App móvil
- **Framework**: Flutter (Dart)
- **Gestión de estado**: Provider o Riverpod (patrón MVVM)
- **HTTP**: Dio
- **DB local**: Hive o SQLite
- **DI**: get_it
- **Tests**: flutter_test, mockito

### Backend
- **Framework**: NestJS (Node.js + TypeScript)
- **Base de datos**: Supabase (PostgreSQL)
- **Auth**: JWT
- **Documentación**: Swagger/OpenAPI
- **Tests**: Jest

### CI/CD
- GitHub Actions en ambos repos
- Pipeline: lint → test → build en cada PR

---

## Arquitectura (ya decidida, no cuestionar)

### App móvil — Clean Mobile Architecture (Efthymiou)
Cuatro capas, dependencias solo apuntan hacia adentro (Dependency Rule):

```
Framework (Flutter widgets, ViewModel)
    ↓
Application (Use Cases, interface UseCaseDataSource)
    ↓
Data (DataSourceImpl, interfaces RemoteDataSource y LocalDataSource)
    ↓
Framework-Data (RemoteDataGateway→HTTP, LocalDataGateway→DAO)
    ↑
Domain (Entities, Value Objects, Domain Services) ← núcleo puro
```

El ViewModel pertenece a la capa Framework. Un ViewModel puede llamar N Use Cases.
El Use Case depende de la interfaz UseCaseDataSource, nunca de la implementación concreta.
DataSourceImpl implementa UseCaseDataSource y decide si ir a remoto o local.

**Patrón de presentación: MVVM** (recomendado explícitamente por el profesor sobre MVI).

### Backend — Clean Architecture clásica (Uncle Bob)
```
Frameworks (NestJS, ORM, Supabase)
    ↓
Interface Adapters (Controllers, Repos concretos, Mappers, DTOs)
    ↓
Use Cases (Application Layer)
    ↓
Entities (Domain)
```

### Estructura de carpetas — App
```
lib/
  domain/
    entities/       → Cell, Board, Player, Level, GameSession
    value_objects/  → Direction, Position, Score, LevelConfig
    services/       → PathResolutionService, ScoringService
    ports/          → ILevelRepository, IPlayerRepository, IScoreRepository
  application/
    use_cases/      → RotateCellUseCase, StartPathUseCase, CheckVictoryUseCase...
    ports/          → UseCaseDataSource (interfaz al estilo Efthymiou)
  adapters/
    viewmodels/     → GameViewModel, LevelSelectViewModel, LeaderboardViewModel
    mappers/        → LevelMapper, PlayerMapper
    repositories/   → implementaciones concretas
  framework/
    ui/             → widgets, screens
    di/             → inyección de dependencias con get_it
    routes/         → navegación
    local/          → Hive/SQLite DAOs
    remote/         → Dio gateways
```

---

## Patrones GoF a implementar (ya decididos)

| Patrón | Categoría | Dónde vive | Para qué |
|--------|-----------|------------|----------|
| Factory Method | Creacional | Domain | Crear tipos de celda |
| Builder | Creacional | Application | Construir niveles desde JSON |
| Singleton | Creacional | Framework | AudioManager, SessionManager |
| Composite | Estructural | Domain | Tablero como grafo de celdas |
| Decorator | Estructural | Domain | LockedCellDecorator, CollectableCellDecorator |
| Adapter | Estructural | Framework | Envolver Dio y Hive |
| Facade | Estructural | Adapters | GameServiceFacade |
| Strategy | Comportamiento | Domain | Scoring, generación de niveles |
| Observer | Comportamiento | Adapters | UI reacciona a eventos del juego |
| Command | Comportamiento | Application | Historial de acciones + undo/redo |
| State | Comportamiento | Domain | MenuState, PlayingState, PausedState, VictoryState, GameOverState |
| Template Method | Comportamiento | Application | Flujo de nivel |

---

## Principios SOLID aplicados en este proyecto

- **SRP**: PlayerMovementService separado de PlayerRenderer y de PlayerRepository
- **OCP**: nuevos tipos de celda implementan ICell sin tocar código existente
- **LSP**: WallCell y ArrowCell intercambiables donde se espere ICell
- **ISP**: interfaces separadas IRenderable, ICollidable, IInteractable
- **DIP**: Use Cases dependen de ILevelRepository, nunca de implementación concreta

---

## AOP — Aspectos a implementar (sin librerías externas, usando SOLID)

Implementar como decoradores/proxies sobre los Use Cases:
1. Logging: interceptar execute() de Use Cases
2. Manejo de excepciones: reintentos/fallbacks centralizados
3. Autorización: verificar JWT antes de Use Cases protegidos

---

## Decisión clave sobre el tablero

El tablero se modela como un **grafo dirigido**. Cada nodo es una celda, cada arista es una
dirección válida. Esto permite formas arbitrarias y escalabilidad a 3D.
Los niveles se definen como archivos JSON que describen nodos y conexiones.

---

## Convención de commits (OBLIGATORIA)

Formato: tipo(scope): descripción en inglés
Tipos: feat, fix, test, docs, refactor, ci, chore

---

## Nomenclatura de tests

should_[resultado_esperado]_when_[condicion]
Ejemplo: should_return_victory_state_when_player_reaches_exit_cell

---

## Plan de fases

| Fase | Descripción | Estado |
|------|-------------|--------|
| 0 | Setup repos, estructura carpetas, CI básico | ✅ Completo |
| 1 | Dominio: entidades, VOs, servicios + tests unitarios | ✅ Completo |
| 2 | Diagramas: Clases + Capas CLEAN mobile y backend | ⬜ Pendiente |
| 3 | Use Cases + AOP logging | ⬜ Pendiente |
| 4 | Backend completo (NestJS + Supabase) | ⬜ Pendiente |
| 5 | Capa de datos app (DataSource, Gateways, DAOs) | ⬜ Pendiente |
| 6 | UI Flutter (ViewModels, screens, 15 niveles) | ⬜ Pendiente |
| 7 | AOP completo (3 aspectos) | ⬜ Pendiente |
| 8 | Tests completos + CI/CD funcional | ⬜ Pendiente |
| 9 | README + AI_USAGE.md (ambos repos) | ⬜ Pendiente |
| 10 | Deploy + pulido final | ⬜ Pendiente |

---

## Instrucciones para Claude Code al inicio de cada sesión

1. Leer este archivo completo
2. Revisar el estado actual (sección de abajo)
3. Revisar los últimos commits del repo con: git log --oneline -10
4. Preguntar qué fase/tarea abordar si no está especificado
5. Al terminar: actualizar "Estado actual" en este archivo y hacer commit

---

## Estado actual

> Actualizar al terminar cada sesión

**Última actualización**: 2026-06-04
**Fase activa**: 2 — Diagramas (Clases + Capas CLEAN)
**Completado**: Fase 0 (Setup) + Fase 1 (Dominio)

### Fase 1 — Qué se hizo (rama `feat/phase-1-domain`)

Marco teórico aplicado: **DDD** (Millett & Tune) + **Clean Mobile Architecture** (Efthymiou).
Todo es **Dart puro** (cero imports de Flutter/paquetes externos) bajo `lib/domain/`.

**Decisiones de modelado (las clases del CLAUDE.md eran propuestas; correcciones hechas):**
- Se añadieron VOs de identidad `CellId` y `LevelId` (DDD: las entidades necesitan
  identidad explícita; el grafo direcciona nodos por id, no por posición).
- Se añadió VO `Difficulty` (fácil/medio/difícil del enunciado) con multiplicador de score.
- "Player" = personaje móvil en el tablero (lenguaje ubicuo del enunciado, no la cuenta de
  usuario). La lógica de movimiento vive en `PlayerMovementService`, no en la entidad (SRP).
- `IRenderable` NO se incluye en el dominio: renderizar es de la capa Framework; meterlo
  violaría la Regla de Dependencia. ISP se materializa con `Interactive` (rotar).
- Tablero = **grafo dirigido** (nodos=celdas, aristas etiquetadas por `Direction`) sobre una
  estructura **Composite** (`BoardComponent`/`BoardGroup`). El grafo da formas arbitrarias y
  escalabilidad a 3D; el Composite trata grupos y celdas de forma uniforme.

**Entidades** (`lib/domain/entities/`):
- `Cell` (abstracta, leaf del Composite, identidad por `CellId`) + subtipos `ArrowCell`,
  `WallCell`, `EmptyCell`, `ExitCell`. `Interactive` (ISP) solo en `ArrowCell`.
- `BoardComponent` (Composite) + `BoardGroup` (composite).
- `Board` (aggregate root): grafo dirigido + Composite + invariantes (start traversable).
- `Player`, `Level` (id `LevelId`), `GameSession` (aggregate root del ciclo de juego).

**Value Objects** (`lib/domain/value_objects/`): `Direction` (enum con rotación), `Position`
(VO con `step`), `CellId`, `LevelId`, `Difficulty`, `Score` (Comparable), `LevelConfig`,
`traversal.dart` (`MoveStatus`, `PathOutcome`, `MoveResult`, `PathResult`).

**Patrones GoF del dominio implementados:**
- **Factory Method** → `lib/domain/factories/cell_factory.dart` (creator abstracto +
  `ArrowCellFactory`/`WallCellFactory`/… + `CellFactoryProvider` estilo Abstract Factory).
- **Composite** → `BoardComponent` + `BoardGroup` + `Cell` como leaf.
- **Strategy** → `lib/domain/services/scoring_strategy.dart`
  (`MovesAndTimeScoringStrategy` por defecto, `TimeAttackScoringStrategy`) + `ScoringService`.
- **State** → `lib/domain/states/game_state.dart` (`MenuState`, `PlayingState`, `PausedState`,
  `VictoryState`, `GameOverState`, con transiciones validadas).

**Servicios de dominio** (`lib/domain/services/`): `PlayerMovementService` (un paso),
`PathResolutionService` (resuelve el camino completo componiendo el anterior; detecta loops),
`ScoringService` (contexto del Strategy).

**Ports** (`lib/domain/ports/`): `ILevelRepository`, `IPlayerRepository`, `IScoreRepository`.

**Pruebas** (`test/domain/`, espejo de la estructura, patrón AAA, `should_*_when_*`):
17 archivos de test + helper `support.dart`. **106 tests en verde**, `flutter analyze` sin
issues. Cubre: rotación, grafo/adyacencia, Composite, LSP, transiciones de estado, scoring
(incluido swap de Strategy en runtime), resolución de camino (victoria/bloqueo/fuera/loop).

**Sistema de puntuación (criterio definido):** `basePoints − penalización_por_movimiento_extra
sobre el par − penalización_por_segundo`, con piso en 0, escalado por el multiplicador de
dificultad. Estrategia por defecto: `MovesAndTimeScoringStrategy`.

**Pendiente al cerrar Fase 1:** abrir PR de `feat/phase-1-domain` → `develop`/`main` y mergear.
Ver `CHECKLIST.md` (raíz del repo) para el avance contra todos los requisitos del enunciado.

### Fase 0 — Qué se hizo

**arrow-maze (Flutter app):**
- Flutter 3.44.1 instalado vía Homebrew cask
- `flutter create . --project-name arrow_maze_app --org com.arrowmaze` ejecutado
- Estructura Clean Architecture creada bajo `lib/`:
  - `domain/entities/`: cell, board, player, level, game_session
  - `domain/value_objects/`: direction, position, score, level_config
  - `domain/services/`: path_resolution_service, scoring_service
  - `domain/ports/`: i_level_repository, i_player_repository, i_score_repository
  - `application/use_cases/`: rotate_cell, start_path, check_victory, submit_score
  - `application/ports/`: use_case_data_source
  - `adapters/viewmodels/`: game, level_select, leaderboard
  - `adapters/mappers/`: level, player
  - `adapters/repositories/`: level_impl, player_impl, score_impl
  - `framework/ui/screens/`: game, level_select, menu, leaderboard
  - `framework/ui/widgets/`: cell, board, player
  - `framework/di/`: injection_container
  - `framework/routes/`: app_routes
  - `framework/local/`: level_dao, player_dao
  - `framework/remote/`: level_remote_gateway, score_remote_gateway
- `.github/workflows/ci.yml`: flutter analyze + flutter test en push/PR a main y develop
- `.gitignore` completo (Flutter + generated files + env)
- Commit inicial: `chore: initialize flutter project with clean architecture structure`

**arrow-maze-backend (NestJS):**
- Node.js 26.0.0 instalado vía Homebrew
- NestJS CLI 11.0.21 instalado vía npm
- `nest new . --package-manager npm --skip-git` ejecutado
- Estructura Clean Architecture creada bajo `src/`:
  - `domain/entities/`: cell, board, player, level, game-session
  - `domain/value_objects/`: direction, position, score
  - `domain/ports/`: i-level-repository, i-player-repository, i-score-repository
  - `application/use_cases/`: rotate-cell, start-path, check-victory, submit-score
  - `interface_adapters/controllers/`: levels, players, scores, auth
  - `interface_adapters/repositories/`: level, player, score
  - `interface_adapters/mappers/`: level, player
  - `interface_adapters/dtos/`: create-level, create-player, submit-score
  - `frameworks/database/`: supabase.module
  - `frameworks/auth/`: jwt.strategy, jwt-auth.guard
- `.github/workflows/ci.yml`: npm run lint + npm run test + npm run build en push/PR a main y develop
- `.gitignore` apropiado (node_modules excluido)
- Commits: `chore: initialize nestjs project with clean architecture structure` + `chore: add .gitignore and untrack node_modules`

**Siguiente tarea**: Fase 1 — implementar entidades del dominio, Value Objects, servicios de dominio y sus tests unitarios en el repo Flutter.

**Decisiones pendientes**:
- Confirmar Hive vs SQLite para DB local
- Definir criterios exactos del sistema de puntuación
- Diseñar los 15 niveles en JSON

**Notas importantes**:
- Diagramas visuales se hacen en claude.ai (tiene Lucid conectado), no aquí
- El profesor recomendó MVVM sobre MVI explícitamente
- El tablero debe modelarse como grafo dirigido para escalabilidad
- El enunciado pide dos diagramas de clases separados: uno mobile, uno backend

# CLAUDE.md — Arrow Maze Project Context

> Este archivo es el contexto persistente del proyecto. Léelo al inicio de cada sesión.
> Al terminar cada sesión, actualiza la sección "Estado actual" con lo que se completó.

---

## Qué es este proyecto

Clon funcional del juego casual **Arrow Maze** (SayGames Ltd.). Proyecto semestral de la materia
Desarrollo de Software. Lo desarrolla una sola persona. Fecha de entrega: **3 de julio de 2026**.
Vale 20 puntos (10% de la práctica).

El juego (mecánica REAL, corregida el 2026-07-07): tablero de forma posiblemente
irregular con **flechas multi-celda enredadas** (cuerpo tipo serpiente + punta con
dirección). El jugador **toca una flecha para dispararla**: se traslada rígidamente en
la dirección de su punta y se despeja solo si sale entera del tablero sin cruzar otra
flecha ni una pared. No hay inicio, ni meta, ni personaje. **Cada acción gasta 1
movimiento del presupuesto del nivel (salga o choque)**; victoria = tablero sin
flechas, derrota = presupuesto agotado. Acción opcional con penitencia: rotar la
punta 90° también cuesta 1 movimiento. Estética: fondo oscuro + flechas neón.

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

### Backend — Clean Architecture clásica (Uncle Bob) + DDD (Millett & Tune)
```
Frameworks (NestJS, ORM, Supabase) + Interface Adapters (Controllers, Repos, Mappers, DTOs)
    ↓
Use Cases (Application Layer)
    ↓
Entities (Domain) — organizado por Bounded Contexts (identity, level-catalog, player-progress, scoring)
```

**Nota de Alonzo (feedback directo, no cuestionar):** Interface Adapters NO se diagrama como
capa CLEAN separada y explícita en el backend — los Controllers/DTOs de NestJS ya cumplen ese
rol, así que se fusiona visualmente con Frameworks & Drivers en el diagrama de capas. El código
puede seguir viviendo en `src/interface_adapters/` (separación física está bien), pero el
**diagrama de capas CLEAN entregable** (enunciado §4.2) debe mostrar 3 agrupaciones efectivas,
no 4 anillos concéntricos distintos.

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

## Decisión clave sobre el tablero (actualizada con el rediseño 2026-07-07)

El tablero se modela como **forma + flechas**: una colección de tiles (suelo/pared,
organizada con Composite, forma posiblemente irregular) sobre la que viven flechas
multi-celda (entidad `Arrow`: cuerpo contiguo + punta con dirección). La física del
disparo (traslación rígida) vive en `ArrowFiringService`. Los niveles se definen como
archivos JSON que describen tiles y flechas (`{id, cells:[...], arrows:[...]}`).
(El modelo anterior de grafo dirigido con inicio/meta se descartó al descubrir que la
mecánica real de ArrowMaze es despejar flechas, no recorrer caminos.)

---

## Convención de commits (OBLIGATORIA)

Formato: tipo(scope): descripción en inglés
Tipos: feat, fix, test, docs, refactor, ci, chore

---

## Nomenclatura de tests

should_[resultado_esperado]_when_[condicion]
Ejemplo: should_return_victory_state_when_player_reaches_exit_cell

---

## Plan de fases (14 fases, 0-13 — DEFINITIVO, reemplaza cualquier tabla anterior)

Cada capa sigue el ciclo **diagramar → corregir con Alonzo → programar** antes de pasar a la
siguiente. No programar código de una capa sin su diagrama aprobado primero (excepción ya
ocurrida y aceptada: Fase 4 se adelantó a Fase 3-App por eficiencia; ver Estado actual).

| Fase | Descripción | Estado |
|------|-------------|--------|
| 0 | Setup repos + estructura de directorios | ✅ Completo |
| 1 | Diagramas: Capa de Dominio (App + Backend) — Lucid V.1.2 + Feedback #1 Alonzo | ✅ Completo |
| 2 | Código: Capa de Dominio (App + Backend), re-implementado sobre diagramas aprobados + tests. Feedback #2 Alonzo (Parcial #2): corrección de LevelRankingService/GlobalRankingService en scoring | ✅ Completo |
| 3 | Diagramas: Capa de Casos de Uso (App + Backend) — Use Cases + puertos en Lucid | 🟡 Backend ✅ · App ⬜ **pendiente — siguiente acción inmediata** |
| 4 | Código: Casos de Uso (App + Backend) — `application/use_cases/` + tests con mocks/fakes | ✅ Completo (backend 7 use cases incl. LoginUserUseCase; app 6 use cases + BaseUseCase Template Method + Command; 118 tests app en verde) |
| 5 | AOP — App: logging/exception wrapper sobre Use Cases; Backend: LoggingInterceptor + ExceptionFilter (NestJS); estrategia SOLID documentada | ✅ Completo |
| 6 | Diagramas: Capa de Infraestructura (App + Backend) — Backend: Controllers/DTOs/SupabaseRepos/JwtAdapter fusionados en un solo anillo (ver nota Alonzo arriba); App: HttpRepos/LocalRepos(Hive)/DTOs/Mappers | ⬜ Pendiente |
| 7 | Código: Backend completo — NestJS Controllers + DTOs, repos Supabase, JWT auth (register/login), Swagger/OpenAPI, wiring DI en `app.module.ts` | ✅ Completo |
| 8 | Código: Capa de datos App — repos locales (Hive), repos remotos (HTTP/Dio), modelos + Mappers, patrones Adapter/Facade (decisión: sin `UseCaseDataSource` genérico; repos implementan puertos de dominio) | ✅ Completo |
| 9 | Código: UI Flutter — ViewModels (Riverpod/MVVM), 6 pantallas (inicio, selección, juego, victoria, derrota, ajustes) + leaderboard, sonido + i18n (ES/EN), 15 niveles en JSON, Singleton (AudioManager) y Facade (GameServiceFacade) | ✅ Completo |
| 10 | Tests + CI/CD — integración (App+Backend), widget tests Flutter, GitHub Actions por PR | ✅ Completo (código; Pact no se hizo) |
| 11 | Documentación — README completo en inglés (ambos repos), AI_USAGE.md, diagrama de capas CLEAN embebido, `/docs` con fuentes editables | ⬜ Pendiente |
| 12 | Deploy — APK release en GitHub, backend deploy (Railway/Render). **Deadline: 03 julio 2026** | ⬜ Pendiente |
| 13 | Guía de Desarrollo Personal — documento de metodología completa (arquitectura, proceso de diseño, patrones GoF, AOP sin librerías, flujo Git, uso de IA, lecciones aprendidas) como referencia para proyectos futuros | ⬜ Pendiente |

**Bibliografía por sistema (no mezclar, citar en README):**
- **App**: *Clean Mobile Architecture* — Petros Efthymiou (capas Framework/Application/Data/Framework-Data/Domain, MVVM)
- **Backend**: *Domain-Driven Design* — Scott Millett & Nick Tune (Bounded Contexts, Aggregates, Domain Services, Shared Kernel) + *Clean Architecture* — Robert C. Martin (el esqueleto de 4 capas concéntricas que pide el enunciado)
- **Ambos**: *Design Patterns* — Gamma, Helm, Johnson, Vlissides (GoF) para el catálogo de patrones exigido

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

**Última actualización**: 2026-07-07 (maratón Fases 5→10)
**Fase activa**: 3 (App, diagrama) y 6 (diagramas de infraestructura) — todo el CÓDIGO de las fases 5, 7, 8, 9 y 10 está completo
**Completado**: Fases 0, 1, 2, 4, 5, 7, 8, 9, 10. Fase 3 completa solo para Backend.

### Rediseño de mecánica 2026-07-07 (post-maratón) — resumen

El usuario detectó al probar la app que la mecánica implementada (rotar celdas +
personaje que camina a una meta) NO era el ArrowMaze real. Se rediseñó completo en la
misma sesión (ver memoria `project-gameplay-redesign` y commit
`feat(game)!: redesign mechanic to tap-to-clear tangled arrows`):

- **Dominio**: nueva entidad `Arrow` (multi-celda) + `ArrowId` + `FireResult` +
  `ArrowFiringService` (traslación rígida); `Board` = tiles irregulares (floor/wall,
  Composite+Factory conservados) + flechas sin solaparse; `GameSession.fire/rotateArrow`
  gastan SIEMPRE 1 movimiento; `LevelConfig.moveLimit` = presupuesto (derrota al agotarlo);
  scoring recalibrado (bono por movimiento restante − tiempo). Eliminados: Player,
  PathResolutionService, PlayerMovementService, ArrowCell/EmptyCell/ExitCell, traversal.
  Patrones aprobados INTACTOS: State, Composite, Strategy, Factory, Builder/Director, VOs, ports.
- **Use cases**: `FireArrowUseCase`+`FireArrowCommand` (cierra victoria/derrota),
  `RotateArrowUseCase` (penitencia). Eliminados ResolvePath/RotateCell/CheckVictory.
- **Niveles**: formato nuevo + generador por colocación inversa con corredores
  prohibidos (garantiza orden de despeje válido); 15 puzzles; test de solvencia por
  backtracking dentro del presupuesto. Caché Hive versionada (`formatVersion`) para
  invalidar formatos viejos en dispositivos.
- **UI**: tema oscuro neón, tablero CustomPainter con flechas serpiente y glow,
  tap dispara / long-press rota, HUD flechas+movimientos restantes, sin botón Ir.
  El tiempo ya NO causa derrota (solo presiona el score).
- **Docs para Lucid**: `docs/dominio_resumen.md` y `docs/casos_de_uso_resumen.md`
  con tablas Añadido/Eliminado/Cambiado — actualizar los diagramas con eso.
- Verificado: 180 tests app en verde, analyze limpio, jugado a victoria en macOS.

### Maratón 2026-07-07 — resumen

**Backend** (43 unit + 11 e2e en verde, lint limpio):
- Fase 5 AOP: `LoggingInterceptor`, jerarquía `DomainException` (shared-kernel) +
  `HttpExceptionFilter` (400/401/404/409/422 en vez de 500), `BcryptPasswordHasher`,
  `JwtTokenIssuer` (+`JwtStrategy`/`JwtAuthGuard` protegiendo POST /scores, /players/sync
  y /levels; userId siempre sale del token, nunca del body).
- Fase 7: repos Supabase para los 4 puertos (`interface_adapters/repositories/supabase/`)
  con fallback automático a repos en memoria si faltan `SUPABASE_URL`/`SUPABASE_SERVICE_ROLE_KEY`
  (ver `.env.example` y `supabase/schema.sql`); `IEventBus` + `LoggingEventBus` (los use cases
  publican eventos tras persistir; `ProgressSynced` ya se emite); `ProgressSyncService` inyectado;
  `SyncProgress` ahora recibe primitivos (DTO plano) y devuelve resultado serializable;
  `IUsernameDirectory` resuelve usernames reales del leaderboard; DTOs con class-validator +
  Swagger en `/api`; ValidationPipe global (whitelist+transform) en `main.ts`; composition root
  completo en `app.module.ts` (use cases como clases puras vía useFactory).
- Fase 10: e2e con supertest (flujo completo) + CI restaurado (.github/workflows/ci.yml:
  lint→unit→e2e→build). **OJO: push necesita token con scope workflow.**

**App** (192 tests en verde, analyze limpio):
- Fase 5 AOP: interfaz `UseCase<I,O>` (Component del Decorator), `LoggingUseCaseDecorator`,
  `ExceptionHandlingUseCaseDecorator` (reintentos+fallback; AppException pasa intacta),
  `AuthorizedUseCaseDecorator` + puerto `ISessionProvider`; jerarquía `AppException`;
  puerto `ILogger` (impl: `PrintLogger`).
- Fase 8: capa de datos offline-first — modelos `LevelData`/`ScoreData`, contratos de data
  sources en `adapters/repositories/data_sources.dart`, gateways Dio (`ApiClient` Adapter +
  level/score/auth gateways), DAOs Hive (level/player/score/session/settings), mappers
  (basePoints=1000 constante, BoardId sale del layout), repos que implementan los puertos del
  dominio, composition root get_it (`framework/di/injection_container.dart`) apilando los
  decoradores AOP. `use_case_data_source.dart` eliminado (decisión: puertos de dominio directos).
- Fase 9 UI: ViewModels MVVM (Game/LevelSelect/Leaderboard/Settings) con Riverpod
  (ChangeNotifierProvider vía `flutter_riverpod/legacy.dart` — riverpod 3.x); 7 pantallas;
  `GameServiceFacade` (GoF Facade); `AudioManager` Singleton con placeholders silenciosos
  (`assets/audio/README.md`); i18n ES/EN (`AppStrings`); 15 niveles JSON deterministas en
  `assets/levels/` (generados; resolubles, verificado por test BFS); niveles hard con límite
  de tiempo (derrota por timeout en el ticker del GameViewModel).
- Fase 10: test de integración end-to-end (`test/integration/`) sobre el grafo real de DI
  con Hive temporal: juega el nivel 1 completo, verifica desbloqueo del 2 y persistencia.

**Pendiente que debe proveer el usuario** (no bloqueó nada, hay fallbacks dev):
1. Credenciales Supabase (`SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`) + ejecutar `supabase/schema.sql`.
2. `JWT_SECRET` de producción (dev usa fallback documentado).
3. Archivos de audio reales en `assets/audio/` (rotate/go/win/lose.mp3).
4. Push de backend requiere token GitHub con scope `workflow` (ci.yml restaurado).

**Siguientes fases**: 3-App y 6 (diagramas, fuera del maratón), 11 (docs), 12 (deploy), 13 (guía).

### Fase 4 — Casos de Uso (código) — resumen de lo hecho

**Backend** (`src/application/use_cases/<bounded-context>/`, capa transversal, NO dentro de
cada BC): 7 use cases completos — `RegisterUserUseCase`, `LoginUserUseCase` (creado esta
sesión, faltaba), `SubmitScoreUseCase`, `GetLeaderboardUseCase`, `SyncProgressUseCase`,
`GetLevelsUseCase`, `PublishLevelUseCase`. Sin Template Method (decisión deliberada: NestJS
resuelve cross-cutting concerns con Guards/Pipes/Interceptors en Fase 5). Build limpio, 5
tests Jest en verde. Documentación completa para el diagramador en
`arrow-maze-backend/docs/casos_de_uso_resumen.md` — **diagrama backend ya hecho por el
usuario**.

**Deuda técnica marcada para Fase 7 (backend completo):**
- Ningún use case despacha domain events (falta puerto `IEventBus` + `pullDomainEvents()`)
- `GetLeaderboardUseCase.usernames` llega `{}` desde el controller → se muestra 'Unknown'
- `ProgressSynced` (evento) definido en dominio pero nunca instanciado
- `SyncProgressUseCase` instancia `ProgressSyncService` con `new` (no inyectado)
- `app.module.ts` sigue siendo el scaffold por defecto de NestJS (wiring DI real = Fase 7)

**App** (`lib/application/`): `BaseUseCase<Input, Output>` (**Template Method**: `execute` =
`validate` + `run`) + `NoParams`; `Command` + `RotateCellCommand`; 6 use cases —
`LoadLevelsUseCase` (política de desbloqueo), `LoadLevelUseCase` (usa
`BoardFromJsonDirector`), `RotateCellUseCase` (Command), `ResolvePathUseCase`,
`CheckVictoryUseCase` (Strategy), `SubmitScoreUseCase`. 12 tests nuevos, **118 tests app en
verde total**, `flutter analyze` limpio.

**Cambios de dominio de la App a reflejar en su diagrama de casos de uso:**
1. `ILevelRepository` ganó el método `getLayoutJson(LevelId)` — necesario para que
   `LoadLevelUseCase` obtenga el JSON del tablero.
2. El `SyncProgressUseCase` originalmente planeado para la App **no se implementó**: la App
   no tiene agregado `PlayerProgress` (eso es exclusivo del dominio del backend). Se
   reemplazó por `LoadLevelsUseCase`, que sí encaja con `IPlayerRepository` de la App.

**Decisión arquitectónica (App):** los use cases dependen directamente de los **puertos de
dominio** (`ILevelRepository`/`IPlayerRepository`/`IScoreRepository`) + servicios de dominio,
tal como indica la sección DIP de este archivo. El `UseCaseDataSource`/`DataSourceImpl` de
Efthymiou es la **capa de datos (Fase 8)**; el stub vacío
`lib/application/ports/use_case_data_source.dart` queda intencionalmente para entonces.

### Fase 1 — Qué se hizo (rama `feat/phase-1-domain`)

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

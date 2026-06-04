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
| 0 | Setup repos, estructura carpetas, CI básico | ⬜ Pendiente |
| 1 | Dominio: entidades, VOs, servicios + tests unitarios | ⬜ Pendiente |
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

**Última actualización**: inicio del proyecto
**Fase activa**: 0 — Setup
**Completado**: nada aún
**Siguiente tarea**: crear repos en GitHub, estructura de carpetas, CI básico

**Decisiones pendientes**:
- Confirmar Hive vs SQLite para DB local
- Definir criterios exactos del sistema de puntuación
- Diseñar los 15 niveles en JSON

**Notas importantes**:
- Diagramas visuales se hacen en claude.ai (tiene Lucid conectado), no aquí
- El profesor recomendó MVVM sobre MVI explícitamente
- El tablero debe modelarse como grafo dirigido para escalabilidad
- El enunciado pide dos diagramas de clases separados: uno mobile, uno backend

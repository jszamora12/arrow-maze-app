# CHECKLIST — Proyecto Semestral Arrow Maze

Seguimiento de **todos** los requisitos del enunciado (NRC 25783, entrega 2026-07-03).
Marca: `[x]` hecho · `[~]` parcial / en progreso · `[ ]` pendiente.
Última actualización: 2026-06-04 (cierre de Fase 1).

> Leyenda de repos: **APP** = `arrow-maze` (Flutter) · **BE** = `arrow-maze-backend` (NestJS).

---

## 1. Funcionalidad del juego (App) — Rúbrica 4 pts

- [~] Motor de juego funcional (tablero grid, flechas rotables, movimientos)
  - [x] Lógica de dominio: rotación de flechas (`ArrowCell.rotate`)
  - [x] Lógica de dominio: movimiento paso a paso (`PlayerMovementService`)
  - [x] Lógica de dominio: resolución de camino + detección victoria/bloqueo/loop (`PathResolutionService`)
  - [x] Tablero como grafo dirigido con formas arbitrarias (`Board`)
  - [ ] Render del tablero y animación del personaje (UI) — Fase 6
- [ ] Pantalla de inicio (nombre, jugar, ajustes) — Fase 6
- [ ] Pantalla de selección de niveles (progreso + niveles bloqueados) — Fase 6
- [ ] ≥ 15 niveles diseñados a mano, dificultad progresiva, **diferentes formas** — Fase 6
- [~] Sistema de puntuación (criterios definidos)
  - [x] Criterio definido: movimientos sobre el par + tiempo, escalado por dificultad (`MovesAndTimeScoringStrategy`)
  - [ ] Integrado en el flujo de juego/UI — Fase 6
- [ ] Pantalla de victoria (puntuación + siguiente nivel) — Fase 6
- [ ] Pantalla de derrota (reintentar) — Fase 6
- [ ] Persistencia local del progreso (niveles completados + puntuaciones) — Fase 5
- [ ] Efectos de sonido y música con opción de silenciar — Fase 6
- [ ] Soporte ≥ 2 idiomas (español e inglés) — Fase 6

## 2. Principios SOLID — Rúbrica 2 pts

- [~] **SRP**: aplicado (`PlayerMovementService` separado de la entidad `Player`; scoring en servicio aparte) · falta documentar en README
- [~] **OCP**: aplicado (nuevos tipos de celda vía `CellFactory`; nuevas estrategias de scoring sin tocar el contexto) · falta README
- [~] **LSP**: aplicado (`ArrowCell`/`WallCell`/… sustituibles donde se espera `Cell`; test dedicado) · falta README
- [~] **ISP**: aplicado (`Interactive` segregada; celdas no rotables no la implementan) · falta README
- [~] **DIP**: aplicado (servicios dependen de abstracciones; use cases dependerán de los ports `I*Repository`) · falta README
- [ ] Sección "SOLID Principles" en ambos README con ejemplo de código por principio

## 3. Patrones de Diseño GoF — Rúbrica 3 pts (mín. 4, repartidos en las 3 categorías)

**Creacionales**
- [x] **Factory Method** — `lib/domain/factories/cell_factory.dart` (tipos de celda)
- [ ] **Builder** — construir niveles desde JSON (Application) — Fase 3
- [ ] **Singleton** — `AudioManager`/`SessionManager` (Framework) — Fase 6/7

**Estructurales**
- [x] **Composite** — `BoardComponent` + `BoardGroup` + `Cell` (leaf)
- [ ] **Decorator** — `LockedCellDecorator`/`CollectableCellDecorator` — Fase posterior
- [ ] **Adapter** — envolver Dio/Hive — Fase 5
- [ ] **Facade** — `GameServiceFacade` (Adapters) — Fase posterior

**Comportamiento**
- [x] **Strategy** — `ScoringStrategy` + `ScoringService`
- [x] **State** — `lib/domain/states/game_state.dart` (ciclo de vida del juego)
- [ ] **Observer** — UI reacciona a eventos del juego — Fase 6
- [ ] **Command** — historial + undo/redo de movimientos — Fase 3
- [ ] **Template Method** — flujo de nivel (`BaseLevel`) — Fase 3

> Estado: **4 patrones** ya implementados y testeados (Factory Method, Composite, Strategy, State) → umbral de la rúbrica alcanzado; el resto suma robustez.

## 4. Arquitectura CLEAN — Rúbrica 3 pts

- [~] Cuatro capas implementadas
  - [x] **Dominio (APP)**: entidades, VOs, servicios, ports — Dart puro, sin dependencias externas
  - [ ] **Application/Use Cases (APP)** — Fase 3
  - [ ] **Interface Adapters (APP)**: viewmodels, mappers, repos concretos — Fase 5/6
  - [ ] **Frameworks (APP)**: UI, DI, local, remote — Fase 5/6
  - [ ] **Capas del BE** (Domain/Use Cases/Adapters/Frameworks) — Fase 4
- [x] Regla de dependencia respetada en el dominio (no importa nada hacia afuera)
- [ ] Diagrama de capas CLEAN (imagen + fuente en `/docs`) — Fase 2
- [ ] Diagrama embebido en el README

## 5. AOP — Rúbrica 2 pts (mínimo 1 aspecto, sin librerías)

- [ ] Aspecto de **Logging/Trazabilidad** sobre `execute()` de los Use Cases — Fase 3
- [ ] Aspecto de **Manejo centralizado de excepciones** (reintentos/fallbacks) — Fase 7
- [ ] Aspecto de **Autorización** (sesión/JWT antes de casos de uso protegidos) — Fase 7
- [ ] Documentar la estrategia basada en SOLID en el README

## 6. Pruebas — Rúbrica 2 pts

- [x] **Unitarias** del dominio: patrón AAA + nomenclatura `should_[resultado]_when_[condición]`
  - [x] 106 tests en verde · `flutter analyze` sin issues
  - [x] Cobertura de entidades, VOs, factories, states y servicios del dominio
- [ ] Unitarias de **Use Cases** (con mocks/stubs) — Fase 3
- [ ] Pruebas de **integración** (use cases ↔ repos reales / DB en memoria; endpoints API) — Fase 8
- [ ] Pruebas de **widget/UI** y navegación — Fase 6/8
- [ ] Pruebas de **contrato** (Pact) cliente ↔ backend — Fase 8 (recomendado)
- [~] Pipeline CI/CD ejecuta las pruebas en cada PR
  - [x] Workflow definido (`.github/workflows/ci.yml`) en ambos repos
  - [ ] Verificado corriendo en GitHub Actions sobre PR real

## 7. Backend y API REST (BE) — Rúbrica 1 pt

- [~] Proyecto NestJS inicializado con estructura Clean Architecture (Fase 0)
- [ ] Autenticación de usuarios (registro + login) con **JWT**
- [ ] Endpoint para sincronizar progreso del jugador
- [ ] Tabla de clasificación global (**leaderboard**) por nivel
- [ ] Endpoint para obtener/actualizar definición de niveles
- [ ] Documentación **Swagger/OpenAPI**
- [ ] Manejo de errores HTTP y respuestas consistentes
- [ ] Comunicación cliente–servidor funcionando extremo a extremo

## 8. Documentación (README + commits) — Rúbrica 0.5 pt

- [ ] README profesional (APP): título+badges, descripción, demo/screenshots, arquitectura,
      patrones, SOLID, AOP, getting started, running tests, contributing, license
- [ ] README profesional (BE): misma estructura (sin demo del juego)
- [x] **Conventional Commits** en uso (`chore`, `feat`, `test`, `docs`, …) — historial limpio
- [ ] Hook de pre-commit con commitlint (recomendado)
- [ ] Diagramas embebidos en el README

## 9. Diagramas obligatorios — (parte de Documentación)

- [ ] **Diagrama de Clases** (APP): entidades, use cases, repos, servicios; relaciones; capa por color; patrones marcados — Fase 2
- [ ] **Diagrama de Clases** (BE) — Fase 2
- [ ] **Diagrama de Capas CLEAN** (APP y BE): 4 capas concéntricas + flechas de dependencia + leyenda + puertos/adaptadores — Fase 2
- [ ] Incluidos como imagen en README **y** como fuente editable en `/docs` (.drawio/.puml)

> Nota: los diagramas se elaboran en claude.ai (Lucid conectado), no en este entorno.

## 10. Documentación de uso de IA — Rúbrica 0.5 pt

- [ ] `AI_USAGE.md` en la raíz de **APP**: herramientas+modelos, registro por tarea (prompts,
      resultado, modificaciones, lecciones), evaluación crítica (% asistido, errores detectados)
- [ ] `AI_USAGE.md` en la raíz de **BE**

## 11. Defensa individual — Rúbrica 2 pts

- [ ] Cada integrante puede explicar arquitectura, patrones y código (incl. el asistido por IA)
- [ ] Historial de commits evidencia participación individual

## 12. Infraestructura y entrega

- [x] Estructura de carpetas Clean Architecture en ambos repos (Fase 0)
- [x] `.gitignore` correcto en ambos repos
- [x] Workflows de CI definidos en ambos repos
- [ ] Repos creados en **GitHub** (ambos)
- [ ] Ramas protegidas + flujo de Pull Requests
- [ ] Confirmar decisión Hive vs SQLite (DB local)
- [ ] Release del ejecutable funcional (Android/iOS) en GitHub
- [ ] Entregar URLs de ambos repos por Bandeja de Entrada M7

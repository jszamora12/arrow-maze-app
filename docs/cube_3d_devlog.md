# Devlog — Nivel 3D (cubo tipo Rubik)

> Registro cronológico del desarrollo de la funcionalidad de nivel 3D, desde la
> decisión inicial hasta la entrega. Se actualiza al cerrar cada fase.

## Objetivo

Añadir al juego (tablero 2D de flechas que se despejan al salir del tablero) un
**nivel 3D**: un cubo tipo Rubik **real y rotable con el dedo**, con las **6
caras** jugables. Cada cara es una rejilla con flechas enredadas. El jugador
toca una flecha y se dispara; se despeja si **sale por el horizonte de su cara**.
Puede **rotar el cubo** para jugar las demás caras.

Regla clave (definida con el usuario): una flecha es una **serpiente sobre la
superficie** — la cabeza vive en una cara, y el cuerpo puede **doblarse por
varias caras** siguiendo a la cabeza. Al disparar, la cabeza avanza al horizonte
y el cuerpo la sigue serpenteando por las costuras.

## Decisiones de arquitectura

| Tema | Decisión | Fundamento |
|------|----------|------------|
| Geometría | **Superficie (Rubik)**, no volumétrica NxNxN | Coincide con el boceto del usuario; sin oclusión; render más simple |
| Motor 3D | **`Matrix4` nativo de Flutter** (6 caras-widget + perspectiva + culling + depth-sort) | `flutter_scene` exige canal `master`/Native Assets preview → rompería build estable/CI. Nativo = 3D real, tap por celda nativo, reúso del painter 2D, cero deps |
| Enfoque OCP | **Parallel-additive** detrás de una interfaz de costura `PlayableBoard`, sin tocar el core 2D probado | Narrativa OCP defendible; no arriesga los 180+ tests existentes |
| Física de disparo | **Serpiente de cabeza** que cruza costuras (no traslación rígida de bloque, ambigua al doblar) | Definido por el usuario; además la traslación rígida no está bien definida sobre una superficie doblada |
| Ubicación | Feature folders: `domain/cube/`, `framework/ui/widgets/cube/` | Screaming architecture: el feature 3D se encuentra de un vistazo |

## Fase 0 — Spike de render ✅ (2026-07-14)

**Meta:** validar que se puede dibujar un cubo 3D rotable, con culling y
depth-sort, en Flutter nativo, antes de montar gameplay encima.

**Entregado:**
- `framework/ui/widgets/cube/cube_geometry.dart` — matemática pura del render:
  normales por cara, culling (`worldNormalZ`), depth-sort y matrices de
  colocación (`Matrix4`). Sobrevive a fases posteriores.
- `framework/ui/widgets/cube/cube_view.dart` — compone las caras-widget con
  `Transform`; el contenido de cada cara es inyectable (`faceBuilder`), así que
  en la Fase 2 se cambiarán las caras demo por el tablero real sin tocar la
  geometría. Cada cara es un widget → hit-testing del tap nativo.
- `framework/ui/screens/cube_spike_screen.dart` — pantalla de prueba: arrastrar
  para rotar; caras de color con rejilla.
- Ruta `AppRoutes.cubeSpike` + botón debug (`kDebugMode`) en el menú.

**Verificación:** 9 tests nuevos (7 de geometría: culling, orden por
profundidad, nunca >3 caras visibles, cara inferior excluible; 2 de widget:
pinta sin excepciones, arrastrar cambia las caras visibles). **Confirmado
visualmente por el usuario en macOS**: cubo sólido, perspectiva correcta,
culling correcto.

**Feedback del usuario que ajusta el alcance:**
- Usar las **6 caras** (incluida la inferior) — todas jugables.
- Añadir un **botón de lupa** (zoom in/out) abajo a la derecha → pendiente para
  cuando el cubo sea la vista de juego (Fase 2/3).

## Fase 1A — Topología de la superficie ✅ (2026-07-14)

**Meta:** convertir seis rejillas planas en una **superficie continua** por la
que caminar cruzando costuras (la "tabla de costuras").

**Entregado:**
- `domain/cube/cube_face.dart` — enum `CubeFace` (movido al dominio; el framework
  lo re-exporta para no romper imports).
- `domain/cube/face_coord.dart` — `FaceCoord(face, row, col)`, el análogo 3D de
  `Position`.
- `domain/cube/cube_surface.dart` — `CubeSurface.step(FaceCoord, Direction)` →
  `SurfaceStep(coord, heading)`. Cruza aristas y reorienta celda y rumbo al marco
  de la cara vecina.

**Decisión técnica:** en lugar de escribir a mano las 24 transiciones de arista
(frágil), se **derivan geométricamente** embebiendo cada cara en un cubo
`[-1,1]³` con su marco 3D (`normal = rowAxis × colAxis`) y resolviendo el cruce
con geometría (llevar la celda a su centro 3D, salir medio paso a la arista,
doblar 90° sobre la vecina, releer `(row,col)`). Correcto por construcción.

**Verificación:** 7 tests con invariantes fuertes — reversibilidad de las 24
costuras (6 caras × 4 rumbos) y cierre de vuelta al recorrer el ecuador, un
meridiano vertical y con varios tamaños de cara (n = 3,4,5,6,8). Suite total:
**206 tests en verde**, `analyze` limpio en archivos nuevos.

## Fase 1B — Entidades de la superficie ✅ (2026-07-14)

**Meta:** las entidades de dominio del cubo, como **añadido puro** (Opción A),
sin tocar el código 2D probado.

**Decisión `CubeArrow` (Opción A — entidad paralela independiente):** de tres
opciones (A independiente / B interfaz común que tocaría `Arrow` / C generalizar
`Arrow<Coord>` que reescribe el core), se eligió **A**: `CubeArrow` no comparte
jerarquía con la flecha 2D → cero modificación del código plano. Como un nivel
es 2D *o* 3D, nunca se mezclan en runtime. Reutiliza la interfaz `Interactive`
existente sin modificarla.

**Entregado:**
- `domain/entities/playable_board.dart` — `PlayableBoard`, interfaz de costura
  que usará `GameSession` (isCleared, remainingArrows, arrowById, removeArrow).
  Diseñada para que el `Board` 2D la cumpla sin cambiar comportamiento (adoptará
  `implements` en la Fase 2, junto al disparo — único toque a código viejo, y
  aditivo).
- `domain/cube/cube_arrow.dart` — `CubeArrow implements Interactive`; cuerpo
  `List<FaceCoord>` que puede repartirse por varias caras.
- `domain/cube/surface_board.dart` — `SurfaceBoard implements PlayableBoard`;
  raíz del agregado que valida invariantes (celdas válidas, sin solapes,
  contigüidad **incluyendo cruces de costura** vía `CubeSurface.areAdjacent`).

**Verificación:** 15 tests nuevos (7 `CubeArrow`, 8 `SurfaceBoard`, incluido el
clave `should_accept_a_body_that_crosses_a_seam` que prueba que un cuerpo
multi-cara valida como contiguo). Suite total: **221 tests en verde**, `analyze`
limpio en archivos nuevos.

## Fase 2 — Física de disparo + costura de integración ✅ (2026-07-14)

**Regla de disparo (Opción 1, definida con el usuario):** la cabeza avanza en su
dirección **dentro de su cara** hasta el borde; si el camino está libre despega
al horizonte y se despeja; si topa pared u otra flecha en ese camino, choca
(gasta el movimiento igual). Solo bloquea lo que está en la dirección de la
cabeza dentro de su cara; el cuerpo la sigue por su rastro, y lo que haya más
allá del borde (en otra cara) no cuenta.

**Entregado:**
- `domain/cube/cube_firing_service.dart` — `CubeFiringService` (Opción 1).
- `domain/services/firing_service.dart` — interfaz `FiringService` (costura de
  la física); `ArrowFiringService` y `CubeFiringService` la implementan (con
  parámetro `covariant` para su tipo de tablero).
- **Costura de integración** (único toque a código viejo, aditivo y sin cambiar
  comportamiento): `Board implements PlayableBoard`; `GameSession` y
  `FireArrowCommand` pasan a depender de `PlayableBoard`/`FiringService`; el
  `GameViewModel` 2D castea a `Board` donde usa API concreta.

**Verificación:** 6 tests nuevos de `CubeFiringService` (despeje, bloqueo por
pared y por flecha, ignora obstáculos tras el borde y detrás de la cabeza). El
widening obligó a castear en 5 tests 2D existentes; todos verdes. **Suite total:
227 en verde**, `analyze` limpio en archivos nuevos/tocados.

**Pendiente de F2:** el *dispatch* del Director por `layout.dimension` se hará
junto al builder del cubo (Fase 4), que aún no existe.

## Fase 3a — Cubo jugable: render + interacción ✅ (2026-07-14)

**Meta:** ver y jugar el cubo con una `SurfaceBoard` real, rotable, con
tap-para-disparar y zoom.

**Entregado:**
- `framework/ui/widgets/cube/cube_face_painter.dart` — pinta la porción de la
  `SurfaceBoard` en una cara (dot-grid, paredes, tramos de flecha con glow neón,
  punta); reutiliza `BoardTokens`. Los cuerpos multi-cara se dibujan partidos y
  se tocan en la arista compartida, dando continuidad.
- `framework/ui/widgets/cube/cube_game_view.dart` — compone las caras con el
  painter, enruta el tap a `(cara, celda)` (hit-testing nativo a través de la
  matriz 3D de cada cara) y rota con el arrastre.
- `adapters/viewmodels/cube_game_view_model.dart` — `CubeGameViewModel`: envuelve
  una `GameSession` real (con `SurfaceBoard`) y dispara con `CubeFiringService`,
  ejercitando la costura de la Fase 2 de punta a punta; expone rotación, zoom y
  el destello de bloqueo.
- `framework/ui/screens/cube_game_screen.dart` — pantalla demo (nivel construido
  en código, con una flecha multi-cara FRONT→RIGHT), HUD, botones de lupa y reset.
- Ruta `AppRoutes.cubeGame` + botón debug "3D game (F3)" en el menú.

**Verificación:** 6 tests nuevos (5 del ViewModel: despeje, bloqueo + destello,
ignora celda vacía, clamp de zoom, rotación; 1 smoke del screen). Suite total:
**233 en verde**, `analyze` limpio en archivos nuevos. Falta confirmación visual
del usuario en macOS.

## Fase 3a — ajustes por feedback visual ✅ (2026-07-14)

Tras probarlo en macOS (confirmado por el usuario): las caras se dibujan como
paneles sólidos (tinte + rejilla + borde neón por cara) para que el cubo se lea
como cubo en vez de flechas flotando; los cuerpos multi-cara se extienden hasta
la arista compartida (ya no se ven cortados); se corrigió un bug de repintado (el
board se muta en el sitio, así que la identidad no bastaba en `shouldRepaint`); y
se bajó el tinte de la rejilla.

## Fase 3b — Animación de despegue (serpiente 3D) ✅ (2026-07-14)

**v1 (descartada):** deslizaba solo la porción de la cabeza sobre su cara y
desvanecía el resto. Feedback del usuario: (1) debía **salir del cubo hacia el
horizonte** en vez de desvanecerse en el sitio, y (2) el **cuerpo debía seguir a
la cabeza cruzando las caras** (serpentear), no desvanecerse aparte.

**v2 (entregada) — overlay 3D:** la flecha en vuelo se dibuja como una serpiente
proyectada en 3D **por encima del cubo** (`CubeFlightPainter`), no recortada por
cara, así que puede salirse del cubo y su cuerpo cruza costuras con continuidad.
El "riel" es el cuerpo + una extensión recta desde la cabeza que se prolonga
fuera de la cara; la ventana visible se desliza por el riel (oruga, como el
disparo 2D). Proyecta cada celda con la MISMA matriz que `CubeView`
(`MatrixUtils.transformPoint` replicado a mano) para encajar con las caras.
`CubeView` ganó un slot `foreground`; `CubeGameViewModel` anima ~320 ms y bloquea
taps durante el vuelo.

**Verificación:** 1 test del arranque de la animación. Suite total: **234 en
verde**, `analyze` limpio. Falta confirmación visual del usuario en macOS.

## Fase 4 — Nivel en JSON + builder + dispatch ✅ (2026-07-14)

**Entregado:**
- `domain/cube/json_cube_board_builder.dart` — Concrete Builder que arma una
  `SurfaceBoard` desde JSON (gemelo del builder 2D; no lo toca).
- `BoardFromJsonDirector` ahora **despacha por `dimension`**: layout con
  `"dimension":"cube"` → `SurfaceBoard`; si no → `Board` plano. `construct`
  devuelve `PlayableBoard`. **Cierra el pendiente de la Fase 2.** El 2D queda
  intacto (constructor con `cubeBuilder` opcional).
- `assets/levels/cube_01.json` — nivel de superficie con 6 flechas en 5 caras,
  incluida una multi-cara (FRONT→RIGHT). No choca con el cargador 2D (que busca
  `level_XX.json` por nombre).
- `solveCubeClearingOrder` (solver_support) — solver por backtracking que reusa
  `CubeFiringService`.

**Verificación:** 4 tests nuevos (builder + dispatch: cubo→SurfaceBoard, parseo,
2D→Board; solvencia de `cube_01`). Suite total: **238 en verde**, `analyze`
limpio. El flujo 2D sigue igual.

## Fase 5 — Integración con el flujo real ✅ (2026-07-14)

**Meta:** que el cubo sea un nivel de verdad (no una pantalla de debug), jugable
desde la selección de niveles, con carga, física, puntuación y victoria por el
mismo flujo que el 2D.

**Entregado:**
- `Level.is3d` (derivado del `dimension` del layout por `LevelMapper`); el
  `LevelSelectScreen` enruta a la pantalla de cubo o a la plana según ese flag.
- `CubeGameScreen` reescrita como pantalla de juego real (carga por
  `cubeGameViewModelProvider`, navega a victoria/derrota, HUD, lupa + reset).
- `CubeGameViewModel` reescrito como VM de juego completo (gemelo del 2D): carga
  por la fachada, dispara (auto-selección de `CubeFiringService`), cierra
  victoria/derrota y envía la puntuación; añade cámara (rotación/zoom) y vuelo.
- `FireArrowCommand` **auto-elige la física por el tipo de tablero**
  (SurfaceBoard → CubeFiringService), así la misma fachada y caso de uso sirven
  para 2D y 3D. Cierra el último pendiente de la costura.
- **3 niveles de cubo** empaquetados (`level_21/22/23.json`, 18/25/30 flechas,
  bien poblados, con flecha multi-cara), generados con salidas independientes
  (solvencia garantizada). `AssetLevelSeeder.levelCount = 23`, `formatVersion = 4`.
- **Oclusión sutil**: cada cara se atenúa según cuánto mira a la cámara
  (`CubeFacePainter.frontFacing`) — da profundidad sin tapar el contenido.

**Verificación:** VM del cubo probado con la fachada real (carga, despeje,
bloqueo, victoria + score, ignorar vacío, zoom/rotación); `level_assets_test`
ahora es dimension-aware y valida la solvencia de los 3 niveles de cubo dentro
del presupuesto. Suite total: **239 en verde**, `analyze` limpio en archivos del
cubo.

## Fase 5b — Refinamientos por feedback ✅ (2026-07-14)

- **Modo Cubo 3D aparte** (no en la progresión 1-20): el mapa de niveles filtra
  los `is3d`; un botón "Cubo 3D" en el menú abre `CubeLevelSelectScreen` (nuevo
  `CubeLevelSelectViewModel`) con los 3 niveles **todos desbloqueados**. Los
  niveles siguen numerados 21-23 internamente (sin colisión con la progresión),
  mostrados como "Cubo 1/2/3".
- **Variedad de formas** en los niveles de cubo: el generador ahora mezcla
  flechas rectas con formas en **L y en U** (plantillas independientes con salida
  libre → solvencia garantizada). level_21/22/23 = 19/24/30 flechas.
- El botón de debug del cubo se retiró (el modo ya es un acceso real).

## Fix — caché de formato desactualizada (2026-07-14)

El usuario reportó que los niveles de cubo se veían todos rectos pese a que el
generador ya emitía formas en L/U. Causa: `AssetLevelSeeder` solo re-siembra si
`version < formatVersion`; al regenerar los niveles no subí `formatVersion`, así
que cualquier dispositivo que ya hubiera abierto el modo cubo servía para
siempre la copia vieja cacheada en Hive. Subido a v5 (y luego v6 al agregar
paredes) para forzar la re-siembra cada vez que cambia el contenido empaquetado.

## Fix — navegación "siguiente nivel" / "reintentar" / "volver" (2026-07-14)

Al subir `levelCount` a 23 y mezclar los niveles de cubo en el catálogo, la
pantalla de victoria construía el id del "siguiente nivel" con el formato plano
(`level-22`) y navegaba al juego 2D, incluso para un nivel de cubo (y el nivel
2D 20 ofrecía un "siguiente" roto a un inexistente `level-21`). Derrota tenía el
mismo problema con "reintentar"/"volver". Solución: se separaron los contadores
(`flatLevelCount=20` + `cubeLevelCount=3`) y se añadió `is3d` a
`VictoryArgs`/`DefeatArgs`; ambas pantallas calculan el id del siguiente nivel,
la ruta de juego y el destino de "volver" según la dimensión.

## Decisión — `Arrow.translatedBody` ahora reptante, no rígido (2026-07-14)

En paralelo (fuera de esta sesión), el usuario corrigió `Arrow.translatedBody`
(dominio 2D): el algoritmo original aplicaba una traslación vectorial rígida a
todo el cuerpo simultáneamente, lo que hacía que una flecha en L/U barriera
celdas paralelas que su cola nunca recorría realmente, generando colisiones
falsas. El nuevo algoritmo hace que cada segmento del cuerpo seleccione siempre
el camino exacto que dejó el segmento de adelante (reptación real). Mantenido y
commiteado tras confirmar que la suite completa (incluyendo escenarios 2D en
L/U) sigue en verde.

## Paredes decorativas en los niveles de cubo (2026-07-14)

Por pedido del usuario ("alguna que otra posible colisión o algunas paredes"):
se agregaron 1-2 paredes por nivel de cubo, calculadas por script en celdas que
**ningún** cuerpo ni carril de salida de ninguna flecha usa (verificado
programáticamente antes de escribir el JSON), así que son puramente decorativas
y no arriesgan la solvencia. No se intentó forzar colisión real entre flechas
(orden de disparo obligatorio) por el riesgo de romper la solvencia tan cerca de
la entrega — el usuario aceptó esta opción más segura.

## Pendiente

- **Documentación del nivel 3D:** README + diagrama Lucid de la costura OCP.
- **Detalles finales del proyecto** (fuera del alcance 3D).
- Mergear `feat/3d-cube-level` → `main` (tras pulir + documentar).

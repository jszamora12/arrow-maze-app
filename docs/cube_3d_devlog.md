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

## Pendiente

- **Fase 2** — física de disparo (`CubeFiringService`, serpiente que cruza
  costuras) + costura final: `Board implements PlayableBoard`, `GameSession`
  widening, Director dispatch por `layout.dimension`. **Antes de codear hay que
  cerrar la regla exacta de "despejar"** sobre superficie cerrada (ver duda
  abierta abajo).
- **Fase 2b/3** — render del cubo jugable (cada cara pinta su porción; cuerpos
  partidos por costura; enrutado de tap) + botón de zoom.
- **Fase 3** — animación de disparo serpiente + salida al horizonte + HUD.
- **Fase 4** — nivel `cube_01.json` con flechas multi-cara + builder + solvencia.
- **Fase 5** — integración + tests + jugarlo en macOS.

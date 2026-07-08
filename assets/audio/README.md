# Audio placeholders

El `AudioManager` espera estos archivos (mp3) en esta carpeta:

- `theme.mp3` — música de fondo, suena en bucle desde que se abre la app;
  se detiene/retoma automáticamente con el ajuste de sonido de Settings
- `rotate.mp3` — al rotar una flecha (long-press)
- `go.mp3` — vuelo de cada flecha durante el replay de victoria
- `blocked.mp3` — disparo bloqueado (por otra flecha o por una pared)
- `excite.mp3` — recompensa: una flecha salió del tablero y sumó puntos
- `win.mp3` — victoria
- `lose.mp3` — derrota

Si un archivo no existe, el `AudioManager` falla en silencio (el juego sigue
funcionando sin sonido). Colocar aquí los assets reales cuando estén listos.

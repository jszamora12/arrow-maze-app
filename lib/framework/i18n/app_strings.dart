/// Textos de la interfaz en los dos idiomas soportados (ES/EN).
///
/// Implementación mínima sin codegen: una clase inmutable por idioma. Las
/// pantallas leen la instancia activa desde el provider de ajustes; cambiar
/// de idioma es cambiar de instancia y reconstruir.
class AppStrings {
  final String appTitle;
  final String play;
  final String settings;
  final String selectLevel;
  final String level;
  final String locked;
  final String moves;
  final String arrowsLeft;
  final String movesLeft;
  final String time;
  final String rotateHint;
  final String skipReplay;
  final String victory;
  final String defeat;
  final String defeatHint;
  final String score;
  final String retry;
  final String nextLevel;
  final String backToLevels;
  final String backToMenu;
  final String language;
  final String soundEffects;
  final String music;
  final String account;
  final String email;
  final String username;
  final String password;
  final String login;
  final String register;
  final String logout;
  final String sessionActive;
  final String authError;
  final String loadError;
  final String best;
  final String noRecordYet;
  final String scoreInfoTitle;
  final String scoreInfoBody;
  final String leaderboardTitle;
  final String leaderboardEmpty;
  final String vibration;
  final String preferences;
  final String difficultyEasy;
  final String difficultyMedium;
  final String difficultyHard;
  final String noAccountPrompt;
  final String alreadyHaveAccountPrompt;
  final String localProgressWarningTitle;
  final String localProgressWarningBody;
  final String cancel;
  final String merge;
  
  // Tutorial strings
  final String tutorialSkip;
  final String tutorialNext;
  final String tutorialPlay;
  final String howToPlay;
  final String cubeMode;
  final String tutorialMechanic1Title;
  final String tutorialMechanic1Body;
  final String tutorialMechanic2Title;
  final String tutorialMechanic2Body;
  final String tutorialMechanic3Title;
  final String tutorialMechanic3Body;
  final String tutorialMechanic4Title;
  final String tutorialMechanic4Body;

  const AppStrings({
    required this.appTitle,
    required this.play,
    required this.settings,
    required this.selectLevel,
    required this.level,
    required this.locked,
    required this.moves,
    required this.arrowsLeft,
    required this.movesLeft,
    required this.time,
    required this.rotateHint,
    required this.skipReplay,
    required this.victory,
    required this.defeat,
    required this.defeatHint,
    required this.score,
    required this.retry,
    required this.nextLevel,
    required this.backToLevels,
    required this.backToMenu,
    required this.language,
    required this.soundEffects,
    required this.music,
    required this.account,
    required this.email,
    required this.username,
    required this.password,
    required this.login,
    required this.register,
    required this.logout,
    required this.sessionActive,
    required this.authError,
    required this.loadError,
    required this.best,
    required this.noRecordYet,
    required this.scoreInfoTitle,
    required this.scoreInfoBody,
    required this.leaderboardTitle,
    required this.leaderboardEmpty,
    required this.vibration,
    required this.preferences,
    required this.difficultyEasy,
    required this.difficultyMedium,
    required this.difficultyHard,
    required this.noAccountPrompt,
    required this.alreadyHaveAccountPrompt,
    required this.localProgressWarningTitle,
    required this.localProgressWarningBody,
    required this.cancel,
    required this.merge,
    required this.tutorialSkip,
    required this.tutorialNext,
    required this.tutorialPlay,
    required this.howToPlay,
    required this.cubeMode,
    required this.tutorialMechanic1Title,
    required this.tutorialMechanic1Body,
    required this.tutorialMechanic2Title,
    required this.tutorialMechanic2Body,
    required this.tutorialMechanic3Title,
    required this.tutorialMechanic3Body,
    required this.tutorialMechanic4Title,
    required this.tutorialMechanic4Body,
  });

  static const es = AppStrings(
    appTitle: 'Arrow Maze',
    play: 'Jugar',
    settings: 'Ajustes',
    selectLevel: 'Elige un nivel',
    level: 'Nivel',
    locked: 'Bloqueado',
    moves: 'Movimientos',
    arrowsLeft: 'Flechas',
    movesLeft: 'Movimientos',
    time: 'Tiempo',
    rotateHint: 'Toca una flecha para dispararla · mantenla pulsada para rotarla (gasta 1 movimiento)',
    skipReplay: 'Saltar animación',
    victory: '¡Victoria!',
    defeat: 'Derrota',
    defeatHint: 'Te quedaste sin movimientos y aún hay flechas en el tablero. ¡Inténtalo de nuevo!',
    score: 'Puntuación',
    retry: 'Reintentar',
    nextLevel: 'Siguiente nivel',
    backToLevels: 'Niveles',
    backToMenu: 'Menú',
    language: 'Idioma',
    soundEffects: 'Efectos de sonido',
    music: 'Música',
    account: 'Cuenta',
    email: 'Email',
    username: 'Usuario',
    password: 'Contraseña',
    login: 'Iniciar sesión',
    register: 'Crear cuenta',
    logout: 'Cerrar sesión',
    sessionActive: 'Sesión activa',
    authError: 'No se pudo iniciar sesión',
    loadError: 'No se pudieron cargar los niveles',
    best: 'Récord',
    noRecordYet: 'Todavía sin récord — ¡complétalo!',
    scoreInfoTitle: '¿Cómo se calcula la puntuación?',
    scoreInfoBody: 'Puntos base del nivel\n'
        '+ bono por cada movimiento que te sobre del presupuesto\n'
        '− una pequeña penalización por cada segundo\n'
        '× el multiplicador de dificultad (fácil ×1.0 · medio ×1.5 · difícil ×2.0).\n\n'
        'Despeja el tablero con pocos movimientos y rápido para el máximo puntaje.',
    leaderboardTitle: 'Clasificación',
    leaderboardEmpty: 'Aún no hay puntuaciones.\n¡Sé quien estrene este tablero!',
    vibration: 'Vibración',
    preferences: 'Preferencias',
    difficultyEasy: 'Fácil',
    difficultyMedium: 'Medio',
    difficultyHard: 'Difícil',
    noAccountPrompt: '¿No tienes cuenta? Regístrate',
    alreadyHaveAccountPrompt: '¿Ya tienes cuenta? Inicia sesión',
    localProgressWarningTitle: 'Progreso Local Detectado',
    localProgressWarningBody: 'Tienes niveles completados en este dispositivo. Al iniciar sesión, este progreso se combinará con el de la cuenta. ¿Deseas continuar?',
    cancel: 'Cancelar',
    merge: 'Combinar',
    tutorialSkip: 'Saltar',
    tutorialNext: 'Siguiente',
    tutorialPlay: '¡A jugar!',
    howToPlay: 'Cómo jugar',
    cubeMode: 'Cubo 3D',
    tutorialMechanic1Title: 'Dispara',
    tutorialMechanic1Body: 'Toca una flecha para lanzarla en la dirección que apunta.',
    tutorialMechanic2Title: 'Colisiones',
    tutorialMechanic2Body: 'Las flechas no pueden atravesarse. Encuentra el orden correcto.',
    tutorialMechanic3Title: 'Rotación',
    tutorialMechanic3Body: 'Mantén presionada una flecha para rotarla. ¡Cuidado, cuesta 1 movimiento!',
    tutorialMechanic4Title: 'Objetivo',
    tutorialMechanic4Body: 'Despeja todas las flechas del tablero antes de quedarte sin movimientos.',
  );

  static const en = AppStrings(
    appTitle: 'Arrow Maze',
    play: 'Play',
    settings: 'Settings',
    selectLevel: 'Pick a level',
    level: 'Level',
    locked: 'Locked',
    moves: 'Moves',
    arrowsLeft: 'Arrows',
    movesLeft: 'Moves',
    time: 'Time',
    rotateHint: 'Tap an arrow to fire it · long-press to rotate it (costs 1 move)',
    skipReplay: 'Skip animation',
    victory: 'Victory!',
    defeat: 'Defeat',
    defeatHint: 'You ran out of moves with arrows still on the board. Try again!',
    score: 'Score',
    retry: 'Retry',
    nextLevel: 'Next level',
    backToLevels: 'Levels',
    backToMenu: 'Menu',
    language: 'Language',
    soundEffects: 'Sound effects',
    music: 'Music',
    account: 'Account',
    email: 'Email',
    username: 'Username',
    password: 'Password',
    login: 'Log in',
    register: 'Sign up',
    logout: 'Log out',
    sessionActive: 'Signed in',
    authError: 'Could not sign in',
    loadError: 'Could not load levels',
    best: 'Best',
    noRecordYet: 'No record yet — clear it!',
    scoreInfoTitle: 'How is the score calculated?',
    scoreInfoBody: 'Level base points\n'
        '+ a bonus for every move left in your budget\n'
        '− a small penalty per second\n'
        '× the difficulty multiplier (easy ×1.0 · medium ×1.5 · hard ×2.0).\n\n'
        'Clear the board fast and in few moves for the top score.',
    leaderboardTitle: 'Leaderboard',
    leaderboardEmpty: 'No scores yet.\nBe the first to clear this board!',
    vibration: 'Vibration',
    preferences: 'Preferences',
    difficultyEasy: 'Easy',
    difficultyMedium: 'Medium',
    difficultyHard: 'Hard',
    noAccountPrompt: 'No account? Sign up',
    alreadyHaveAccountPrompt: 'Already have an account? Log in',
    localProgressWarningTitle: 'Local Progress Detected',
    localProgressWarningBody: 'You have completed levels on this device. By logging in, this progress will be merged with your cloud account. Do you wish to continue?',
    cancel: 'Cancel',
    merge: 'Merge',
    tutorialSkip: 'Skip',
    tutorialNext: 'Next',
    tutorialPlay: 'Play!',
    howToPlay: 'How to play',
    cubeMode: '3D Cube',
    tutorialMechanic1Title: 'Fire',
    tutorialMechanic1Body: 'Tap an arrow to launch it in the direction it points.',
    tutorialMechanic2Title: 'Collisions',
    tutorialMechanic2Body: 'Arrows cannot pass through each other. Find the right order.',
    tutorialMechanic3Title: 'Rotation',
    tutorialMechanic3Body: 'Long-press an arrow to rotate it. Careful, it costs 1 move!',
    tutorialMechanic4Title: 'Goal',
    tutorialMechanic4Body: 'Clear all arrows from the board before you run out of moves.',
  );

  /// Devuelve los textos para un código de idioma ('es' o 'en').
  static AppStrings byCode(String code) => code == 'en' ? en : es;
}

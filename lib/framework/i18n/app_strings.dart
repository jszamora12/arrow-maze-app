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
  final String par;
  final String time;
  final String go;
  final String victory;
  final String defeat;
  final String defeatHint;
  final String score;
  final String retry;
  final String nextLevel;
  final String backToLevels;
  final String backToMenu;
  final String language;
  final String sound;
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

  const AppStrings({
    required this.appTitle,
    required this.play,
    required this.settings,
    required this.selectLevel,
    required this.level,
    required this.locked,
    required this.moves,
    required this.par,
    required this.time,
    required this.go,
    required this.victory,
    required this.defeat,
    required this.defeatHint,
    required this.score,
    required this.retry,
    required this.nextLevel,
    required this.backToLevels,
    required this.backToMenu,
    required this.language,
    required this.sound,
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
  });

  static const es = AppStrings(
    appTitle: 'Arrow Maze',
    play: 'Jugar',
    settings: 'Ajustes',
    selectLevel: 'Elige un nivel',
    level: 'Nivel',
    locked: 'Bloqueado',
    moves: 'Movimientos',
    par: 'Par',
    time: 'Tiempo',
    go: '¡Ir!',
    victory: '¡Victoria!',
    defeat: 'Derrota',
    defeatHint: 'El camino no llegó a la salida. ¡Inténtalo de nuevo!',
    score: 'Puntuación',
    retry: 'Reintentar',
    nextLevel: 'Siguiente nivel',
    backToLevels: 'Niveles',
    backToMenu: 'Menú',
    language: 'Idioma',
    sound: 'Sonido',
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
  );

  static const en = AppStrings(
    appTitle: 'Arrow Maze',
    play: 'Play',
    settings: 'Settings',
    selectLevel: 'Pick a level',
    level: 'Level',
    locked: 'Locked',
    moves: 'Moves',
    par: 'Par',
    time: 'Time',
    go: 'Go!',
    victory: 'Victory!',
    defeat: 'Defeat',
    defeatHint: 'The path did not reach the exit. Try again!',
    score: 'Score',
    retry: 'Retry',
    nextLevel: 'Next level',
    backToLevels: 'Levels',
    backToMenu: 'Menu',
    language: 'Language',
    sound: 'Sound',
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
  );

  /// Devuelve los textos para un código de idioma ('es' o 'en').
  static AppStrings byCode(String code) => code == 'en' ? en : es;
}

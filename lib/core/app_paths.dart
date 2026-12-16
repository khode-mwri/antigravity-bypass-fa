import 'dart:io';

/// Where the app keeps its files (extracted engine, log, preferences).
///
/// The location can be overridden in two ways:
///  * the `AGFA_DATA_DIR` environment variable (portable mode / tests), and
///  * the `--data-dir=<path>` command-line switch, which is how the launch is
///    handed over to the elevated instance. On Windows an elevated process does
///    not inherit the caller's environment, so the switch is the only reliable
///    way to keep both instances on the same folder.
class AppPaths {
  static String? _override;

  static set overrideDir(String? value) {
    final trimmed = value?.trim();
    _override = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  static String? get overrideDir => _override;

  static Directory dataDir() {
    final env = Platform.environment;

    final explicit = _override;
    if (explicit != null) return Directory(explicit);

    final fromEnv = env['AGFA_DATA_DIR']?.trim();
    if (fromEnv != null && fromEnv.isNotEmpty) return Directory(fromEnv);

    if (Platform.isWindows) {
      final base =
          env['LOCALAPPDATA'] ?? '${env['USERPROFILE'] ?? '.'}\\AppData\\Local';
      return Directory('$base\\AntigravityBypassFA');
    }
    if (Platform.isMacOS) {
      return Directory(
        '${env['HOME'] ?? '.'}/Library/Application Support/AntigravityBypassFA',
      );
    }
    final home = env['HOME'] ?? '.';
    final base = env['XDG_DATA_HOME'] ?? '$home/.local/share';
    return Directory('$base/antigravity-bypass-fa');
  }
}

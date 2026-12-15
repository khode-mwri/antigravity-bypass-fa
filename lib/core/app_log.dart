import 'dart:io';

/// Minimal, crash-proof file logger.
///
/// A packaged GUI app has no console, so when a startup step stalls or throws
/// there is no visible trace. Every diagnostic line is appended to
/// `<data dir>/app.log`, which is also where users are pointed when they report
/// a problem.
class AppLog {
  static File? _file;
  static bool _failed = false;

  static Directory get _dir {
    final env = Platform.environment;
    final override = env['AGFA_DATA_DIR'];
    if (override != null && override.trim().isNotEmpty) {
      return Directory(override.trim());
    }
    if (Platform.isWindows) {
      final base = env['LOCALAPPDATA'] ?? '${env['USERPROFILE'] ?? '.'}\\AppData\\Local';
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

  static String get path => '${_dir.path}${Platform.pathSeparator}app.log';

  static void write(String message) {
    if (_failed) return;
    try {
      _file ??= _open();
      if (_file == null) return;
      final stamp = DateTime.now().toIso8601String();
      _file!.writeAsStringSync('$stamp  $message\n', mode: FileMode.append, flush: true);
    } catch (_) {
      _failed = true;
    }
  }

  static File? _open() {
    try {
      _dir.createSync(recursive: true);
      final file = File(path);
      if (!file.existsSync()) {
        file.createSync(recursive: true);
      }
      return file;
    } catch (_) {
      return null;
    }
  }
}

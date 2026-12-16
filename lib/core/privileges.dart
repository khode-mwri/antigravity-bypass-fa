import 'dart:convert';
import 'dart:io';

/// Elevation helpers.
///
/// The engine patches files under protected paths and rewrites system DNS, so
/// those operations need administrator/root rights. Instead of forcing the
/// whole app to start elevated (which opens a UAC prompt before the user even
/// sees the window, and fights with the C++ runner manifest), the app starts
/// normally and re-launches itself once the user asks for a privileged action.
class Privileges {
  /// True when the current process already has the rights the engine needs.
  static Future<bool> isElevated() async {
    try {
      if (Platform.isWindows) {
        final result = await Process.run('powershell', [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          r'[bool](([Security.Principal.WindowsPrincipal] '
              '[Security.Principal.WindowsIdentity]::GetCurrent())'
              '.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator))',
        ]);
        return result.stdout.toString().trim().toLowerCase() == 'true';
      }
      final result = await Process.run('id', ['-u']);
      return result.stdout.toString().trim() == '0';
    } catch (_) {
      // When in doubt, do not claim elevated rights: the engine will ask again
      // and fail with a clear message instead of silently doing nothing.
      return false;
    }
  }

  /// Re-launches the current executable with elevated rights, forwarding
  /// [extraArgs] (for example `--run=unlock` so the elevated instance performs
  /// the action the user already asked for).
  ///
  /// Returns true when a new elevated instance was started; the caller should
  /// then quit. Returns false when elevation was cancelled or unavailable.
  static Future<bool> relaunchElevated({List<String> extraArgs = const []}) async {
    final exe = Platform.resolvedExecutable;
    final args = <String>[...Platform.executableArguments, ...extraArgs];

    try {
      if (Platform.isWindows) {
        // Start-Process -Verb RunAs is the supported way to raise the UAC
        // prompt for another process.
        final quotedExe = _psQuote(exe);
        // Start-Process rejects an empty -ArgumentList, so the switch is only
        // added when there is something to forward.
        final commandArgs = args.isEmpty
            ? ''
            : ' -ArgumentList @(' + args.map(_psArg).join(', ') + ')';
        final command =
            'Start-Process -FilePath $quotedExe$commandArgs -Verb RunAs';
        final result = await Process.run('powershell', [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          command,
        ]);
        return result.exitCode == 0;
      }

      if (Platform.isMacOS) {
        final shellCommand = [exe, ...args].map(_shQuote).join(' ');
        final appleScriptString = shellCommand
            .replaceAll(r'\', r'\\')
            .replaceAll('"', r'\"');
        final result = await Process.run('/usr/bin/osascript', [
          '-e',
          'do shell script "$appleScriptString" with administrator privileges',
        ]);
        return result.exitCode == 0;
      }

      // Linux: pkexec asks polkit for rights.
      final result = await Process.run('pkexec', [exe, ...args]);
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  /// Quotes a value for a PowerShell single-quoted string.
  static String _psQuote(String value) => "'${value.replaceAll("'", "''")}'";

  /// Quotes one Start-Process argument: PowerShell joins the array with spaces,
  /// so arguments containing whitespace are wrapped in double quotes first.
  static String _psArg(String value) {
    final needsQuotes = value.isEmpty || value.contains(' ') || value.contains('\t');
    final arg = needsQuotes ? '"${value.replaceAll('"', r'\"')}"' : value;
    return _psQuote(arg);
  }

  /// Quotes a value for a POSIX shell.
  static String _shQuote(String value) => "'${value.replaceAll("'", r"'\''")}'";

  /// The command line that is currently running, for diagnostics.
  static String describeCommand() =>
      jsonEncode({'exe': Platform.resolvedExecutable, 'args': Platform.executableArguments});
}

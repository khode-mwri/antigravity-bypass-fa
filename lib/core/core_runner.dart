import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;

import '../i18n/findings_fa.dart';
import 'app_log.dart';
import 'app_paths.dart';

/// Visual tone of a status row, mirroring the core's own colour semantics.
enum Tone { ok, warn, muted }

enum Severity { error, warn, info }

class Finding {
  final String id;
  final Severity severity;
  final String zone;
  final String title;
  final String explanation;
  final String hint;
  final String? rawTitle;
  final String? rawHint;

  const Finding({
    required this.id,
    required this.severity,
    required this.zone,
    required this.title,
    required this.explanation,
    required this.hint,
    this.rawTitle,
    this.rawHint,
  });

  factory Finding.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();
    final translated = findingsFa[id];
    final severityRaw = (json['severity'] ?? 'info').toString();
    final zone = zonesFa[(json['zone'] ?? '').toString()] ??
        (json['zone'] ?? '').toString();
    final rawTitle = json['title_ru']?.toString();
    final rawHint = json['action_hint_ru']?.toString();

    return Finding(
      id: id,
      severity: switch (severityRaw) {
        'error' => Severity.error,
        'warning' => Severity.warn,
        _ => Severity.info,
      },
      zone: zone,
      title: translated?.title ?? rawTitle ?? id,
      explanation: translated?.explanation ??
          (json['explanation_ru']?.toString() ?? ''),
      hint: translated?.hint ?? rawHint ?? '',
      // With a translation, keep the original text as reference material for
      // the "raw details" section. For unknown ids the title already shows the
      // original, so there is nothing to repeat.
      rawTitle: translated == null ? null : rawTitle,
      rawHint: translated == null ? null : rawHint,
    );
  }
}

class StatusRow {
  final String key;
  final String label;
  final String value;
  final Tone tone;

  const StatusRow(this.key, this.label, this.value, this.tone);
}

class CoreState {
  final String? version;
  final bool healthy;
  final bool bypassEnabled;
  final String platform;
  final String architecture;
  final List<StatusRow> rows;
  final List<Finding> findings;
  final bool updateAvailable;
  final String modelState;

  const CoreState({
    required this.version,
    required this.healthy,
    required this.bypassEnabled,
    required this.platform,
    required this.architecture,
    required this.rows,
    required this.findings,
    required this.updateAvailable,
    required this.modelState,
  });

  static const empty = CoreState(
    version: null,
    healthy: false,
    bypassEnabled: false,
    platform: '',
    architecture: '',
    rows: [],
    findings: [],
    updateAvailable: false,
    modelState: '',
  );

  bool get hasErrors =>
      findings.any((finding) => finding.severity == Severity.error);
}

class RunResult {
  final int exitCode;
  final String stdout;
  final String stderr;
  final Duration duration;
  final bool timedOut;

  const RunResult({
    required this.exitCode,
    required this.stdout,
    required this.stderr,
    required this.duration,
    required this.timedOut,
  });

  bool get ok => exitCode == 0 && !timedOut;

  String get combined {
    final parts = <String>[
      if (stdout.trim().isNotEmpty) stdout.trim(),
      if (stderr.trim().isNotEmpty) stderr.trim(),
    ];
    return parts.join('\n');
  }
}

/// Locates, extracts and runs the bundled open-source core binary
/// (`antigravity-bypass-russia`, MIT) through its non-interactive CLI.
class CoreRunner {
  // The macOS release is a self-extracting launcher (a bash script that unpacks
  // the native engine and forwards its arguments), so it is shipped as-is.
  static const _assetByPlatform = <String, String>{
    'windows': 'assets/core/antigravity-bypass-windows.exe',
    'linux': 'assets/core/antigravity-bypass-linux-x64',
    'macos': 'assets/core/antigravity-bypass-macos.sh',
  };

  String? _resolvedPath;
  String? _lastExtractedVersion;

  /// Directory that holds the extracted core binary.
  static Directory dataDir() => AppPaths.dataDir();

  String get _binaryName {
    if (Platform.isWindows) return 'core.exe';
    if (Platform.isMacOS) return 'core.sh';
    return 'core';
  }

  /// Extracts the bundled core (once per core build) and returns its path.
  Future<String> ensureBinary(String version) async {
    if (_resolvedPath != null && _lastExtractedVersion == version) {
      return _resolvedPath!;
    }

    final assetKey = Platform.isWindows
        ? 'windows'
        : Platform.isMacOS
            ? 'macos'
            : 'linux';
    final asset = _assetByPlatform[assetKey];
    if (asset == null) {
      throw UnsupportedError('unsupported platform: ${Platform.operatingSystem}');
    }

    final dir = dataDir();
    await dir.create(recursive: true);
    final file = File('${dir.path}${Platform.pathSeparator}$_binaryName');
    final stamp = File('${file.path}.version');

    final upToDate = await file.exists() &&
        await stamp.exists() &&
        (await stamp.readAsString()).trim() == version;
    if (!upToDate) {
      final data = await rootBundle.load(asset);
      await file.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        flush: true,
      );
      if (!Platform.isWindows) {
        await Process.run('chmod', ['+x', file.path]);
      }
      await stamp.writeAsString(version);
    }

    _resolvedPath = file.path;
    _lastExtractedVersion = version;
    return file.path;
  }

  Future<RunResult> run(
    List<String> args, {
    required String coreVersion,
    Duration timeout = const Duration(minutes: 5),
    bool privileged = false,
  }) async {
    final binary = await ensureBinary(coreVersion);
    final watch = Stopwatch()..start();

    final command = _commandFor(binary, args, privileged: privileged);
    final process = await Process.start(
      command.$1,
      command.$2,
      workingDirectory: dataDir().path,
      runInShell: false,
    );

    // The core always writes UTF-8 (it switches its own console code page), and
    // we capture bytes ourselves so no platform code page can mangle the text.
    final out = process.stdout.transform(utf8.decoder).join();
    final err = process.stderr.transform(utf8.decoder).join();

    int exitCode;
    var timedOut = false;
    try {
      final finished = await process.exitCode.timeout(timeout);
      exitCode = finished;
    } on TimeoutException {
      timedOut = true;
      process.kill();
      exitCode = -1;
    }

    AppLog.write('run: exit=$exitCode timedOut=$timedOut');
    final stdoutText = await out.catchError((_) => '');
    final stderrText = await err.catchError((_) => '');
    watch.stop();

    return RunResult(
      exitCode: exitCode,
      stdout: stdoutText,
      stderr: stderrText,
      duration: watch.elapsed,
      timedOut: timedOut,
    );
  }

  /// Builds the (program, arguments) pair that performs an operation.
  ///
  /// On Windows the desktop build runs elevated from the start (the runner
  /// manifest asks for administrator rights), so the core inherits it. On macOS
  /// and Linux a GUI process cannot show a terminal password prompt, so mutating
  /// commands are wrapped in the platform's graphical elevator.
  (String, List<String>) _commandFor(
    String binary,
    List<String> args, {
    required bool privileged,
  }) {
    // The macOS engine ships as a launcher script.
    final List<String> invocation = Platform.isMacOS && binary.endsWith('.sh')
        ? <String>['/bin/bash', binary, ...args]
        : <String>[binary, ...args];

    if (!privileged) {
      return (invocation.first, invocation.sublist(1));
    }

    if (Platform.isMacOS) {
      // Build a single-quoted POSIX command, then escape it for the AppleScript
      // string literal (backslashes and double quotes).
      final shellCommand = invocation
          .map((part) => "'" + part.replaceAll("'", r"'\''") + "'")
          .join(' ');
      final appleScriptString = shellCommand
          .replaceAll(r'\', r'\\')
          .replaceAll('"', r'\"');
      final script =
          'do shell script "$appleScriptString" with administrator privileges';
      return ('/usr/bin/osascript', ['-e', script]);
    }

    if (Platform.isLinux) {
      return ('pkexec', invocation);
    }

    return (invocation.first, invocation.sublist(1));
  }

  /// Reads the machine-readable diagnosis (`doctor --json`).
  Future<CoreState> loadState({String coreVersion = '3.2.1'}) async {
    // Both commands are independent and the diagnosis can take several seconds,
    // so they run at the same time to keep start-up fast.
    final results = await Future.wait([
      run(
        ['doctor', '--json'],
        coreVersion: coreVersion,
        timeout: const Duration(minutes: 3),
      ),
      run(
        ['status'],
        coreVersion: coreVersion,
        timeout: const Duration(minutes: 1),
      ),
    ]);
    final doctor = results[0];
    final status = results[1];

    Map<String, dynamic>? json;
    for (final candidate in _jsonCandidates(doctor.stdout)) {
      try {
        json = jsonDecode(candidate) as Map<String, dynamic>;
        break;
      } catch (_) {
        // keep looking
      }
    }

    final allRows = parseStatusOutput(status.stdout);
    // The app only patches files and leaves the network to the user's TUN VPN,
    // so the DNS-bypass rows ("Обход", "Фоновая служба") are not shown.
    final rows = allRows
        .where((row) => row.key != 'bypass' && row.key != 'service')
        .toList();
    final patched = allRows.any(
      (row) =>
          (row.key == 'core' || row.key == 'ide' || row.key == 'cli') &&
          row.tone == Tone.ok,
    );

    // Findings about the DNS-based bypass are not actionable in patch-only
    // mode (the network is handled by the VPN tunnel): "bypass_not_enabled"
    // would always fire, and "tun_vpn_fake_ip" is expected with a TUN VPN.
    const dnsOnlyFindings = {'bypass_not_enabled', 'tun_vpn_fake_ip'};
    final findings = <Finding>[
      for (final raw in (json?['findings'] as List<dynamic>? ?? const []))
        if (raw is Map<String, dynamic>)
          if (!dnsOnlyFindings.contains((raw['id'] ?? '').toString()))
            Finding.fromJson(raw),
    ];

    final version = json?['bypass_version']?.toString();

    return CoreState(
      version: version,
      healthy: json?['healthy'] == true,
      bypassEnabled: patched,
      platform: json?['os']?.toString() ?? '',
      architecture: json?['architecture']?.toString() ?? '',
      rows: rows,
      findings: findings,
      updateAvailable: json?['update_available'] == true,
      modelState: (json?['model_state'] ?? '').toString(),
    );
  }

  /// The JSON document may be surrounded by progress lines; pick the object.
  Iterable<String> _jsonCandidates(String text) sync* {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    yield trimmed;
    final start = trimmed.indexOf('{');
    final end = trimmed.lastIndexOf('}');
    if (start >= 0 && end > start) {
      yield trimmed.substring(start, end + 1);
    }
  }

  /// Parses the framed `status` output of the core into rows.
  static List<StatusRow> parseStatusOutput(String text) {
    const labels = <String, String>{
      'Обход': 'bypass',
      'Фоновая служба': 'service',
      'Antigravity IDE': 'ide',
      'Antigravity CLI': 'cli',
      'Antigravity': 'core',
      'Модель (журнал)': 'model',
    };

    final rows = <StatusRow>[];
    for (final line in const LineSplitter().convert(text)) {
      if (!line.contains('│')) continue;
      final cells = line.split('│');
      if (cells.length < 3) continue;
      final body = cells[1].trim();
      // Longest label first: "Antigravity IDE" must win over "Antigravity".
      final ordered = labels.entries.toList()
        ..sort((a, b) => b.key.length.compareTo(a.key.length));
      for (final entry in ordered) {
        if (!body.startsWith(entry.key)) continue;
        final value = body.substring(entry.key.length).trim();
        rows.add(_row(entry.value, value));
        break;
      }
    }

    // Keep the core's order regardless of parsing order.
    const order = ['bypass', 'service', 'core', 'ide', 'cli', 'model'];
    rows.sort((a, b) => order.indexOf(a.key).compareTo(order.indexOf(b.key)));
    return rows;
  }

  static StatusRow _row(String key, String rawValue) {
    final value = rawValue.replaceAll(RegExp(r'^[–\-✓×✗]\s*'), '').trim();
    final (text, tone) = translateStatusValue(value);
    return StatusRow(key, key, text, tone);
  }

  /// Maps a Russian status value to Persian text plus a tone.
  ///
  /// Negative phrases must be matched before their positive substrings
  /// ("Не настроено" contains "Настроено").
  static (String, Tone) translateStatusValue(String value) {
    bool has(String needle) => value.contains(needle);

    if (has('Не отвечает') || has('не отвечает')) {
      return ('پاسخ نمی‌دهد', Tone.warn);
    }
    if (has('устаревшая версия')) {
      return ('در حال اجرا · نسخهٔ قدیمی', Tone.warn);
    }
    if (has('Переустановите')) {
      return ('نیاز به نصب مجدد', Tone.warn);
    }
    if (has('Настроено частично')) {
      return ('نیمه‌کاره', Tone.warn);
    }
    if (has('Не настроено')) {
      return ('پیکربندی نشده', Tone.warn);
    }
    if (has('Настроено')) {
      return ('پیکربندی شده', Tone.ok);
    }
    if (has('Никогда') || has('Нет свежих') || has('Нет событий')) {
      return ('رویدادی ثبت نشده', Tone.muted);
    }
    if (has('Работает') || has('Включен') || has('Включён')) {
      return ('در حال اجرا', Tone.ok);
    }
    if (has('Выключен') || has('Выключена')) {
      return ('خاموش', Tone.muted);
    }
    if (has('Не найден')) {
      return ('پیدا نشد', Tone.muted);
    }
    if (has('Частично')) {
      return ('نیمه‌کاره', Tone.warn);
    }
    if (value.isEmpty) {
      return ('نامشخص', Tone.muted);
    }
    // Unknown value: show it verbatim rather than inventing a meaning.
    return (value, Tone.muted);
  }
}

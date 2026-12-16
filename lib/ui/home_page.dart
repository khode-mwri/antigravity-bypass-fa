import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_log.dart';
import '../core/app_paths.dart';
import '../core/core_runner.dart';
import '../core/privileges.dart';
import '../i18n/fa.dart';
import 'theme.dart';

/// What each action button does, so the same definition drives the buttons,
/// the progress label and the hand-over to the elevated instance.
class _ActionSpec {
  final List<String> args;
  final String busyText;
  final bool privileged;

  const _ActionSpec(this.args, this.busyText, {this.privileged = true});
}

const Map<String, _ActionSpec> _actions = {
  'patch-files': _ActionSpec(['patch-files'], Fa.workingPatch),
  'tune': _ActionSpec(['tune'], Fa.workingTune),
  'rollback': _ActionSpec(['rollback'], Fa.workingRollback),
  'report': _ActionSpec(['report'], Fa.workingReport, privileged: false),
};

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.pendingAction});

  /// Action requested before a re-launch with administrator rights.
  final String? pendingAction;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final CoreRunner _runner = CoreRunner();

  CoreState _state = CoreState.empty;
  bool _loading = true;
  bool _elevated = false;
  bool _checkingElevation = true;
  bool _busy = false;
  String? _fatalError;
  String _busyText = Fa.workingCheck;
  String _lastLog = '';
  String _lastLogTitle = '';
  bool _pendingHandled = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await Future.wait([_loadElevation(), _refresh(initial: true)]);
    if (!mounted) return;
    _maybeRunPending();
  }

  /// Runs the action that caused the elevation re-launch, once.
  void _maybeRunPending() {
    final pending = widget.pendingAction;
    if (pending == null || _pendingHandled) return;
    _pendingHandled = true;
    final spec = _actions[pending];
    if (spec == null) {
      AppLog.write('pending "$pending" unknown');
      return;
    }
    if (spec.privileged && !_elevated) {
      AppLog.write('pending "$pending" skipped: not elevated');
      return;
    }
    AppLog.write('pending "$pending": running');
    _runCommand(pending);
  }

  Future<void> _loadElevation() async {
    AppLog.write('elevation: check start');
    final elevated = await Privileges.isElevated();
    AppLog.write('elevation: $elevated');
    if (!mounted) return;
    setState(() {
      _elevated = elevated;
      _checkingElevation = false;
    });
  }

  Future<void> _requestElevation({String? action}) async {
    final extra = <String>[
      '--data-dir=${AppPaths.dataDir().path}',
      if (action != null) '--run=$action',
    ];
    final started = await Privileges.relaunchElevated(extraArgs: extra);
    if (!mounted) return;
    if (!started) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(Fa.elevationDenied)),
      );
      return;
    }
    // The elevated instance continues on its own; leaving this one running
    // would show two windows.
    exit(0);
  }

  // ── state loading ─────────────────────────────────────────────────────────

  Future<void> _refresh({bool initial = false}) async {
    AppLog.write('refresh: start (initial=$initial)');
    if (!initial) setState(() => _loading = true);
    try {
      final state = await _runner.loadState();
      if (!mounted) return;
      setState(() {
        _state = state;
        _fatalError = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _fatalError = _describe(error);
        _loading = false;
      });
    }
  }

  String _describe(Object error) {
    final text = error.toString();
    if (text.contains('Unable to load asset')) {
      return '${Fa.errCoreMissing}\n${Fa.errCoreMissingBody}';
    }
    return '$Fa.errGeneric: $text';
  }

  // ── running core commands ─────────────────────────────────────────────────

  Future<void> _runCommand(String action) async {
    final spec = _actions[action];
    if (spec == null || _busy) return;
    if (spec.privileged && !_elevated) {
      await _showElevationDialog(action);
      return;
    }
    setState(() {
      _busy = true;
      _busyText = spec.busyText;
    });

    RunResult? result;
    String? failure;
    try {
      result = await _runner.run(
        spec.args,
        coreVersion: _coreVersion,
        // On macOS/Linux the core asks for elevation itself (osascript/pkexec)
        // when it is not already running privileged.
        privileged: spec.privileged && !_elevated,
      );
    } catch (error) {
      failure = _describe(error);
    }

    if (!mounted) return;
    setState(() {
      _busy = false;
      _lastLog = result?.combined ?? failure ?? '';
      _lastLogTitle = spec.busyText;
    });

    final ok = failure == null && (result?.ok ?? false);
    String? detail = failure;
    if (!ok && detail == null) {
      if (result!.timedOut) {
        detail = Fa.errTimeout;
      } else {
        detail = _lastMeaningfulLine(result);
      }
    }
    _showOutcome(ok, detail);
    await _refresh();
  }

  /// Last non-empty output line, shortened so the snack bar stays readable.
  String? _lastMeaningfulLine(RunResult result) {
    final lines = result.combined
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    if (lines.isEmpty) return null;
    final last = lines.last;
    return last.length > 160 ? '${last.substring(0, 157)}…' : last;
  }

  String get _coreVersion => _state.version ?? '3.2.1';

  void _showOutcome(bool ok, String? detail) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 6),
        content: Row(
          children: [
            Icon(
              ok ? Icons.check_circle_rounded : Icons.error_rounded,
              color: ok ? Palette.accent : Palette.error,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(ok ? Fa.doneOk : (detail ?? Fa.doneFail))),
            if (!ok && _lastLog.isNotEmpty)
              TextButton(
                onPressed: _openLog,
                child: const Text(Fa.actionShowLog),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showElevationDialog(String action) async {
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Palette.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(Fa.adminTitle),
        content: const Text(Fa.adminNotice, style: TextStyle(height: 1.9)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(Fa.no),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(Fa.adminRestart),
          ),
        ],
      ),
    );
    if (go == true) {
      await _requestElevation(action: action);
    }
  }

  Future<void> _confirmRollback() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Palette.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(Fa.confirmRollbackTitle),
        content: const Text(Fa.confirmRollbackBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(Fa.no),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Palette.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(Fa.yes),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _runCommand('rollback');
    }
  }

  void _openLog() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Palette.cardAlt,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(_lastLogTitle.isEmpty ? Fa.actionShowLog : _lastLogTitle),
        content: SizedBox(
          width: 640,
          height: 380,
          child: Container(
            decoration: BoxDecoration(
              color: Palette.canvas,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Palette.border),
            ),
            padding: const EdgeInsets.all(14),
            child: SingleChildScrollView(
              child: SelectableText(
                _lastLog.isEmpty ? '—' : _lastLog,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  height: 1.6,
                  color: Palette.textMuted,
                ),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: _lastLog));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(Fa.copiedLog)),
              );
            },
            child: const Icon(Icons.copy_rounded, size: 18),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(Fa.close),
          ),
        ],
      ),
    );
  }

  // ── build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _Backdrop(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1040),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(26, 22, 26, 34),
                  children: [
                    _Header(
                      version: _state.version,
                      loading: _loading,
                      onRefresh: () => _refresh(),
                    ),
                    const SizedBox(height: 18),
                    if (!_checkingElevation && !_elevated) ...[
                      _AdminBanner(onElevate: () => _requestElevation()),
                      const SizedBox(height: 14),
                    ],
                    if (_fatalError != null)
                      _ErrorCard(message: _fatalError!)
                    else ...[
                      _HealthBanner(state: _state, loading: _loading),
                      const SizedBox(height: 18),
                      _StatusCard(rows: _state.rows, loading: _loading),
                      const SizedBox(height: 18),
                      _ActionsCard(
                        busy: _busy,
                        onApply: () => _runCommand('patch-files'),
                        onTune: () => _runCommand('tune'),
                        onRollback: _confirmRollback,
                        onReport: () => _runCommand('report'),
                      ),
                      const SizedBox(height: 18),
                      _FindingsCard(findings: _state.findings),
                    ],
                    const SizedBox(height: 26),
                    const _Footer(),
                  ],
                ),
              ),
            ),
          ),
          if (_busy) _ProgressOverlay(text: _busyText),
        ],
      ),
    );
  }
}

// ─── pieces ──────────────────────────────────────────────────────────────────

class _Backdrop extends StatelessWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0.65, -0.9),
          radius: 1.35,
          colors: [Palette.canvasTop, Palette.canvas],
        ),
      ),
      child: SizedBox.expand(),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.version,
    required this.loading,
    required this.onRefresh,
  });

  final String? version;
  final bool loading;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Palette.border),
            color: Palette.card,
          ),
          padding: const EdgeInsets.all(7),
          child: Image.asset(
            'assets/branding/icon.png',
            filterQuality: FilterQuality.high,
            errorBuilder: (context, error, stack) => const Icon(
              Icons.shield_moon_rounded,
              color: Palette.accent,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(Fa.appName, style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 4),
              Text(
                Fa.appTagline,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        if (version != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: Palette.cardAlt,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: Palette.borderSoft),
            ),
            child: Text(
              'v$version',
              textDirection: TextDirection.ltr,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: Palette.textMuted,
              ),
            ),
          ),
        const SizedBox(width: 10),
        IconButton(
          tooltip: Fa.actionRefresh,
          onPressed: loading ? null : onRefresh,
          icon: loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh_rounded),
          color: Palette.textMuted,
        ),
      ],
    );
  }
}

class _AdminBanner extends StatelessWidget {
  const _AdminBanner({required this.onElevate});

  final VoidCallback onElevate;

  @override
  Widget build(BuildContext context) {
    return _Card(
      accent: Palette.warn,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Row(
        children: [
          const Icon(Icons.admin_panel_settings_outlined,
              color: Palette.warn, size: 22),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              Fa.adminNotice,
              style: TextStyle(color: Palette.text, fontSize: 13.5, height: 1.8),
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Palette.warn,
              foregroundColor: const Color(0xFF241703),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onPressed: onElevate,
            child: const Text(Fa.adminRestart,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return _Card(
      accent: Palette.error,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_rounded, color: Palette.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Palette.text, height: 1.9),
            ),
          ),
        ],
      ),
    );
  }
}

class _HealthBanner extends StatelessWidget {
  const _HealthBanner({required this.state, required this.loading});

  final CoreState state;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final (color, icon, text) = _resolve();
    return _Card(
      accent: color,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Palette.text,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  (Color, IconData, String) _resolve() {
    if (loading) {
      return (Palette.textFaint, Icons.hourglass_empty_rounded, Fa.healthChecking);
    }
    if (!state.bypassEnabled) {
      return (Palette.textMuted, Icons.power_settings_new_rounded, Fa.healthOff);
    }
    final hasWarning =
        state.findings.any((finding) => finding.severity != Severity.info);
    if (hasWarning) {
      return (Palette.warn, Icons.warning_amber_rounded, Fa.healthWarn);
    }
    return (Palette.accent, Icons.verified_rounded, Fa.healthOk);
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.child,
    this.accent,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final Color? accent;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    // The accent is a thicker start-side border: a stretched Row would ask for
    // an infinite height inside the scrolling ListView.
    return Container(
      decoration: BoxDecoration(
        color: Palette.card,
        borderRadius: BorderRadius.circular(18),
        border: BorderDirectional(
          start: BorderSide(
            color: accent ?? Palette.borderSoft,
            width: accent == null ? 1 : 3,
          ),
          top: const BorderSide(color: Palette.borderSoft),
          end: const BorderSide(color: Palette.borderSoft),
          bottom: const BorderSide(color: Palette.borderSoft),
        ),
      ),
      padding: padding,
      child: child,
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.rows, required this.loading});

  final List<StatusRow> rows;
  final bool loading;

  static const _labels = <String, String>{
    'bypass': Fa.statusBypass,
    'service': Fa.statusService,
    'core': Fa.statusCore,
    'ide': Fa.statusIde,
    'cli': Fa.statusCli,
    'model': Fa.statusModel,
  };

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.monitor_heart_outlined,
                  size: 18, color: Palette.info),
              const SizedBox(width: 8),
              Text(Fa.statusTitle,
                  style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: 8),
          if (loading && rows.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: LinearProgressIndicator(minHeight: 2),
            )
          else
            for (final row in rows) _StatusLine(row: row),
        ],
      ),
    );
  }

  static String labelFor(String key) => _labels[key] ?? key;
}

class _StatusLine extends StatefulWidget {
  const _StatusLine({required this.row});

  final StatusRow row;

  @override
  State<_StatusLine> createState() => _StatusLineState();
}

class _StatusLineState extends State<_StatusLine> {
  bool _hover = false;

  Color get _toneColor => switch (widget.row.tone) {
        Tone.ok => Palette.accent,
        Tone.warn => Palette.warn,
        Tone.muted => Palette.textFaint,
      };

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        margin: const EdgeInsets.symmetric(vertical: 1),
        decoration: BoxDecoration(
          color: _hover ? Palette.cardAlt : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 168,
              child: Text(
                _StatusCard.labelFor(widget.row.key),
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.3,
                  color: Palette.textMuted,
                ),
              ),
            ),
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: _toneColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.row.value,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                  color: _toneColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TunNotice extends StatelessWidget {
  const _TunNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Palette.info.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Palette.info.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Palette.info.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.vpn_lock_rounded,
                size: 18, color: Palette.info),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  Fa.tunNoticeTitle,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Palette.text,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  Fa.tunNotice,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.7,
                    color: Palette.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Palette.info,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'TUN',
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF04150F),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionsCard extends StatelessWidget {
  const _ActionsCard({
    required this.busy,
    required this.onApply,
    required this.onTune,
    required this.onRollback,
    required this.onReport,
  });

  final bool busy;
  final VoidCallback onApply;
  final VoidCallback onTune;
  final VoidCallback onRollback;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _TunNotice(),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: busy ? null : onApply,
              icon: const Icon(Icons.bolt_rounded, size: 20),
              label: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(Fa.actionUnlock),
                  const SizedBox(height: 2),
                  Text(
                    Fa.actionUnlockHint,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF04150F).withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _SecondaryAction(
                icon: Icons.speed_rounded,
                label: Fa.actionTune,
                hint: Fa.actionTuneHint,
                onTap: busy ? null : onTune,
              ),
              _SecondaryAction(
                icon: Icons.description_outlined,
                label: Fa.actionReport,
                hint: 'JSON',
                onTap: busy ? null : onReport,
              ),
              _SecondaryAction(
                icon: Icons.restart_alt_rounded,
                label: Fa.actionRollback,
                hint: Fa.actionRollbackHint,
                danger: true,
                onTap: busy ? null : onRollback,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SecondaryAction extends StatefulWidget {
  const _SecondaryAction({
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final String hint;
  final VoidCallback? onTap;
  final bool danger;

  @override
  State<_SecondaryAction> createState() => _SecondaryActionState();
}

class _SecondaryActionState extends State<_SecondaryAction> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final base = widget.danger ? Palette.error : Palette.textMuted;
    final color = enabled ? base : Palette.textFaint;

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            color: _hover && enabled ? Palette.cardAlt : Colors.transparent,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: _hover && enabled
                  ? (widget.danger ? Palette.error : Palette.border)
                  : Palette.borderSoft,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 18, color: color),
              const SizedBox(width: 9),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: enabled ? Palette.text : Palette.textFaint,
                    ),
                  ),
                  Text(
                    widget.hint,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Palette.textFaint,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FindingsCard extends StatelessWidget {
  const _FindingsCard({required this.findings});

  final List<Finding> findings;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.rule_rounded, size: 18, color: Palette.info),
              const SizedBox(width: 8),
              Text(Fa.findingsTitle,
                  style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              Text(
                '${findings.length}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Palette.textFaint,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (findings.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(Fa.findingsEmpty,
                  style: TextStyle(color: Palette.textMuted)),
            )
          else
            for (final finding in findings) _FindingTile(finding: finding),
        ],
      ),
    );
  }
}

class _FindingTile extends StatelessWidget {
  const _FindingTile({required this.finding});

  final Finding finding;

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (finding.severity) {
      Severity.error => (Palette.error, Fa.severityError),
      Severity.warn => (Palette.warn, Fa.severityWarn),
      Severity.info => (Palette.info, Fa.severityInfo),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Palette.cardAlt,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Palette.borderSoft),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          iconColor: Palette.textMuted,
          collapsedIconColor: Palette.textFaint,
          leading: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
          title: Text(
            finding.title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Palette.text,
            ),
          ),
          subtitle: Text(
            finding.zone,
            style: const TextStyle(fontSize: 11, color: Palette.textFaint),
          ),
          children: [
            if (finding.explanation.isNotEmpty) ...[
              Text(finding.explanation),
              const SizedBox(height: 10),
            ],
            if (finding.hint.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Palette.canvas,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Palette.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.tips_and_updates_outlined,
                        size: 16, color: Palette.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        finding.hint,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Palette.text,
                          height: 1.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (finding.rawTitle != null) ...[
              const SizedBox(height: 10),
              Text(
                '${Fa.rawDetails}: ${finding.rawTitle}',
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontSize: 11,
                  color: Palette.textFaint,
                  height: 1.6,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProgressOverlay extends StatelessWidget {
  const _ProgressOverlay({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: Palette.canvas.withValues(alpha: 0.72),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 22),
            decoration: BoxDecoration(
              color: Palette.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Palette.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.6,
                    color: Palette.accent,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: Palette.text,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'کمی صبر کنید…',
                  style: TextStyle(fontSize: 12, color: Palette.textFaint),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.lock_outline_rounded,
            size: 13, color: Palette.textFaint),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            Fa.footer,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11.5, color: Palette.textFaint),
          ),
        ),
      ],
    );
  }
}

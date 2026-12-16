import 'package:flutter/material.dart';

import 'core/app_log.dart';
import 'core/app_paths.dart';
import 'i18n/fa.dart';
import 'ui/home_page.dart';
import 'ui/theme.dart';

void main(List<String> args) {
  WidgetsFlutterBinding.ensureInitialized();

  final parsed = _parseArgs(args);
  if (parsed.dataDir != null) {
    AppPaths.overrideDir = parsed.dataDir;
  }
  AppLog.write('app start (args: ${args.join(' ')})');
  runApp(BypassApp(pendingAction: parsed.runAction));
}

({String? dataDir, String? runAction}) _parseArgs(List<String> args) {
  String? dataDir;
  String? runAction;
  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    if (arg.startsWith('--data-dir=')) {
      dataDir = arg.substring('--data-dir='.length);
    } else if (arg == '--data-dir' && i + 1 < args.length) {
      dataDir = args[++i];
    } else if (arg.startsWith('--run=')) {
      runAction = arg.substring('--run='.length);
    } else if (arg == '--run' && i + 1 < args.length) {
      runAction = args[++i];
    }
  }
  return (dataDir: dataDir, runAction: runAction);
}

class BypassApp extends StatelessWidget {
  const BypassApp({super.key, this.pendingAction});

  /// Command requested before an elevation re-launch (for example `unlock`);
  /// it is executed as soon as the elevated instance has loaded its state.
  final String? pendingAction;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: Fa.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      // The whole product is Persian, so the app is laid out right-to-left even
      // before the first frame (no flash of LTR layout on start-up).
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      // Desktop only: the engine patches installed desktop clients and rewrites
      // system DNS, neither of which exists on mobile.
      home: HomePage(pendingAction: pendingAction),
    );
  }
}

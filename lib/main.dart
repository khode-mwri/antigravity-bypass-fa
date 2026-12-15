import 'dart:io';

import 'package:flutter/material.dart';

import 'core/app_log.dart';
import 'i18n/fa.dart';
import 'ui/android_page.dart';
import 'ui/home_page.dart';
import 'ui/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AppLog.write('app start');
  runApp(const BypassApp());
}

class BypassApp extends StatelessWidget {
  const BypassApp({super.key});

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
      // Mobile cannot patch desktop binaries, so it gets a purpose-built screen
      // instead of a broken desktop control panel.
      home: Platform.isAndroid ? const AndroidPage() : const HomePage(),
    );
  }
}

import 'package:jasosupporter/app/router.dart';
import 'package:jasosupporter/app/session_bootstrap.dart';
import 'package:jasosupporter/app/windows_only_notice.dart';
import 'package:jasosupporter/core/config/local_ollama.dart';
import 'package:jasosupporter/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 최상위 앱 위젯. Riverpod [ProviderScope] + go_router 기반 MaterialApp.router.
class JasoApp extends StatelessWidget {
  const JasoApp({super.key});

  @override
  Widget build(BuildContext context) {
    if (!LocalOllamaConfig.useOnThisDevice) {
      return const WindowsOnlyNotice();
    }
    return ProviderScope(
      child: SessionBootstrap(
        child: MaterialApp.router(
          title: 'JasoSupporter',
          theme: AppTheme.light(),
          routerConfig: appRouter,
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}

import 'package:jasosupporter/core/theme/app_colors.dart';
import 'package:jasosupporter/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Android와 웹에서는 작업 화면을 열지 않는다.
class WindowsOnlyNotice extends StatelessWidget {
  const WindowsOnlyNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JasoSupporter',
      theme: AppTheme.light(),
      debugShowCheckedModeBanner: false,
      home: const Scaffold(
        backgroundColor: AppColors.scaffold,
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: SizedBox(
              width: 420,
              child: Text(
                'JasoSupporter는 Windows 전용 앱입니다. Android에서는 사용할 수 없습니다.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

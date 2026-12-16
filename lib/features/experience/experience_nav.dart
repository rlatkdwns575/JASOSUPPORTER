import 'package:jasosupporter/app/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// 경험 허브 중심 네비게이션.
///
/// 허브에서 subtype 폼으로 바로 들어가므로, 폼 뒤로가기는 카테고리 피커가 아니라
/// 경험 정리 허브로 돌아간다.
abstract final class ExperienceNav {
  static const String backToHubLabel = '경험 정리로 돌아가기';

  static void goHub(BuildContext context) {
    context.go(AppRoutes.experience);
  }
}

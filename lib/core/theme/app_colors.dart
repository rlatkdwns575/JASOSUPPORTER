import 'package:flutter/material.dart';

/// JasoSupporter 디자인 토큰.
///
/// 포인트는 밝은 파랑 하나. 글자와 면은 남색에 가까운 검정과 흰색·회색.
abstract final class AppColors {
  /// 채운 버튼·로고. 선택 글자는 한 단계 진한 [onPrimaryContainer].
  static const Color primary = Color(0xFF1D74F8);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFE8F1FE);
  static const Color onPrimaryContainer = Color(0xFF1D4ED8);
  static const Color secondary = Color(0xFF101828);
  static const Color aiAccent = Color(0xFF667085);

  static const Color success = Color(0xFF101828);
  static const Color successTint = Color(0xFFF3F4F6);
  static const Color warning = Color(0xFF101828);
  static const Color warningTint = Color(0xFFF3F4F6);
  static const Color error = Color(0xFF101828);
  static const Color errorTint = Color(0xFFF3F4F6);

  static const Color experience = onSurface;
  static const Color experienceTint = surfaceContainer;
  static const Color master = onSurface;
  static const Color masterTint = surfaceContainer;
  static const Color application = onSurfaceVariant;
  static const Color applicationTint = surfaceContainer;
  static const Color coaching = onSurface;
  static const Color coachingTint = surfaceContainer;

  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF101828);
  static const Color onSurfaceVariant = Color(0xFF364153);
  static const Color outline = Color(0xFFE5E7EB);
  static const Color outlineVariant = Color(0xFFE5E7EB);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF8F9FB);
  static const Color surfaceContainer = Color(0xFFF3F4F6);
  static const Color surfaceContainerHigh = Color(0xFFF3F4F6);
  static const Color surfaceContainerHighest = Color(0xFFE5E7EB);
  static const Color chipUnselected = Color(0xFFF3F4F6);
  static const Color scaffold = Color(0xFFF7F9FC);

  static ColorScheme get colorScheme =>
      ColorScheme.light(
        primary: primary,
        onPrimary: onPrimary,
        secondary: secondary,
        onSecondary: onPrimary,
        tertiary: aiAccent,
        onTertiary: onPrimary,
        error: error,
        onError: onPrimary,
        surface: surface,
        onSurface: onSurface,
      ).copyWith(
        surfaceTint: Colors.transparent,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondaryContainer: experienceTint,
        onSecondaryContainer: onSurface,
        tertiaryContainer: surfaceContainer,
        onTertiaryContainer: onSurface,
        onSurfaceVariant: onSurfaceVariant,
        outline: outline,
        outlineVariant: outlineVariant,
        surfaceContainerLowest: surfaceContainerLowest,
        surfaceContainerLow: surfaceContainerLow,
        surfaceContainer: surfaceContainer,
        surfaceContainerHigh: surfaceContainerHigh,
        surfaceContainerHighest: surfaceContainerHighest,
        inverseSurface: onSurface,
        onInverseSurface: surface,
        inversePrimary: primary,
      );
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// 작업 본문 ListView / ScrollView 공통 패딩 (헤더와 좌우 정렬).
  static const EdgeInsets pagePadding = EdgeInsets.fromLTRB(xl, lg, xl, xxl);

  /// 탭·에디터처럼 세로만 촘촘한 본문.
  static const EdgeInsets pagePaddingCompact = EdgeInsets.fromLTRB(xl, md, xl, lg);

  /// WorkspaceHeader — 본문과 좌우(xl) 동일.
  static const EdgeInsets headerPadding = EdgeInsets.fromLTRB(xl, lg, xl, lg);

  /// AppCard 기본 내부 패딩.
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);

  /// 섹션 간 / 블록 간 / 항목 간 / 타이트 갭.
  static const double sectionGap = xl;
  static const double blockGap = lg;
  static const double itemGap = md;
  static const double tightGap = sm;
}

abstract final class AppRadii {
  static const double sm = 12;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double pill = 8;
}

/// 채팅 패널·입력창·말풍선 공통 타이포/간격/외곽선.
abstract final class AppChatStyle {
  static const double panelInset = 12;
  static const double composerRadius = AppRadii.xl;
  static const double bubbleRadius = AppRadii.md;
  static const double sendSize = 36;
  static const double iconSize = 18;
  static const double borderWidth = 1;

  static const Color border = AppColors.outlineVariant;
  static const Color sendActive = AppColors.primary;
  static const Color sendIdle = AppColors.surfaceContainerHigh;

  static const EdgeInsets composerOuter = EdgeInsets.fromLTRB(12, 8, 12, 12);
  static const EdgeInsets composerFieldPadding = EdgeInsets.fromLTRB(16, 14, 14, 4);
  static const EdgeInsets composerInner = EdgeInsets.fromLTRB(16, 14, 14, 8);
  static const EdgeInsets toolbarPadding = EdgeInsets.fromLTRB(12, 4, 12, 12);
  static const EdgeInsets bubblePadding = EdgeInsets.symmetric(horizontal: 12, vertical: 10);
  static const EdgeInsets bubbleMargin = EdgeInsets.symmetric(horizontal: 12, vertical: 6);
  static const EdgeInsets listPadding = EdgeInsets.fromLTRB(0, 8, 0, 12);

  static const TextStyle body = TextStyle(
    fontFamily: 'ProductSans',
    fontSize: 13.5,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurface,
  );

  static const TextStyle hint = TextStyle(
    fontFamily: 'ProductSans',
    fontSize: 13.5,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurfaceVariant,
  );

  static const TextStyle meta = TextStyle(
    fontFamily: 'ProductSans',
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurfaceVariant,
  );

  static const TextStyle metaStrong = TextStyle(
    fontFamily: 'ProductSans',
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurfaceVariant,
  );

  static const TextStyle title = TextStyle(
    fontFamily: 'ProductSans',
    fontSize: 14,
    height: 1.25,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.1,
    color: AppColors.onSurface,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: 'ProductSans',
    fontSize: 11.5,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurfaceVariant,
  );

  static const TextStyle chip = TextStyle(
    fontFamily: 'ProductSans',
    fontSize: 12,
    height: 1.2,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static BorderSide get hairline => const BorderSide(color: border, width: borderWidth);

  static BoxDecoration get composerDecoration => BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(composerRadius),
    border: Border.all(color: border, width: borderWidth),
  );
}

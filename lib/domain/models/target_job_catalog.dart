/// 지원 희망 직무. 사람인·잡코리아처럼 대분류 아래 세부 직무를 고른다.
class TargetJobCategory {
  const TargetJobCategory({
    required this.name,
    required this.roles,
  });

  final String name;
  final List<String> roles;
}

class TargetJobSelection {
  const TargetJobSelection({
    required this.category,
    required this.role,
  });

  final String category;
  final String role;

  String get stored => '$category · $role';
}

abstract final class TargetJobCatalog {
  static const List<TargetJobCategory> categories = <TargetJobCategory>[
    TargetJobCategory(
      name: '경영·사무',
      roles: <String>['경영기획', '인사·노무', '총무·사무', '재무·회계', '법무', '비서'],
    ),
    TargetJobCategory(
      name: '마케팅·홍보',
      roles: <String>['마케팅', '브랜드', '홍보', '디지털 마케팅', '콘텐츠 마케팅'],
    ),
    TargetJobCategory(
      name: '영업·고객',
      roles: <String>['국내영업', '해외영업', '기술영업', '고객상담', '매장·리테일'],
    ),
    TargetJobCategory(
      name: 'IT·개발',
      roles: <String>[
        '백엔드',
        '프론트엔드',
        '앱 개발',
        '데이터',
        'AI·머신러닝',
        '정보보안',
        '인프라·클라우드',
        'QA',
        '웹 기획',
      ],
    ),
    TargetJobCategory(
      name: '디자인',
      roles: <String>['UI·UX', '그래픽', '제품·산업', '영상·모션', 'BX'],
    ),
    TargetJobCategory(
      name: '연구·생산',
      roles: <String>['연구개발', '품질관리', '생산관리', '공정·설비'],
    ),
    TargetJobCategory(
      name: '건설·엔지니어링',
      roles: <String>['건축설계', '시공·현장', '토목', '기계·전기'],
    ),
    TargetJobCategory(
      name: '미디어·콘텐츠',
      roles: <String>['콘텐츠 기획', '영상 제작', '에디터', '광고'],
    ),
    TargetJobCategory(
      name: '금융',
      roles: <String>['은행', '증권·투자', '보험', '회계·세무'],
    ),
    TargetJobCategory(
      name: '물류·무역',
      roles: <String>['물류', '유통', '구매', '무역'],
    ),
    TargetJobCategory(
      name: '교육',
      roles: <String>['교육기획', '강사', '교직'],
    ),
    TargetJobCategory(
      name: '의료·바이오',
      roles: <String>['간호', '약무', '임상·연구', '바이오'],
    ),
    TargetJobCategory(
      name: '공공·복지',
      roles: <String>['공공행정', '사회복지'],
    ),
  ];

  static String storedValue(String category, String role) {
    return '$category · $role';
  }

  /// 저장값 `대분류 · 직무` 또는 예전 한 줄 직무명을 목록과 맞춘다.
  static TargetJobSelection? match(String raw) {
    final String text = raw.trim();
    if (text.isEmpty) {
      return null;
    }
    for (final TargetJobCategory category in categories) {
      for (final String role in category.roles) {
        if (text == storedValue(category.name, role)) {
          return TargetJobSelection(category: category.name, role: role);
        }
      }
    }
    TargetJobSelection? roleOnly;
    for (final TargetJobCategory category in categories) {
      for (final String role in category.roles) {
        if (text != role) {
          continue;
        }
        if (roleOnly != null) {
          return null;
        }
        roleOnly = TargetJobSelection(category: category.name, role: role);
      }
    }
    return roleOnly;
  }
}

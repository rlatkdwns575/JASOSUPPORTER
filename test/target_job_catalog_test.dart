import 'package:jasosupporter/domain/models/target_job_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a stored category and role round-trips', () {
    final TargetJobSelection? match = TargetJobCatalog.match('IT·개발 · 백엔드');

    expect(match, isNotNull);
    expect(match!.category, 'IT·개발');
    expect(match.role, '백엔드');
    expect(match.stored, 'IT·개발 · 백엔드');
  });

  test('an older role-only value maps to its category', () {
    final TargetJobSelection? match = TargetJobCatalog.match('백엔드');

    expect(match?.stored, 'IT·개발 · 백엔드');
  });

  test('free text outside the catalog stays unmatched', () {
    expect(TargetJobCatalog.match('물류 영업'), isNull);
    expect(TargetJobCatalog.match(''), isNull);
  });
}

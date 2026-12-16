import 'package:jasosupporter/data/services/api_client.dart';
import 'package:jasosupporter/features/home/career_data_error_banner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('careerDataErrorBannerMessage is null when all sources succeed', () {
    expect(careerDataErrorBannerMessage(), isNull);
  });

  test('careerDataErrorBannerMessage uses the first load error', () {
    expect(
      careerDataErrorBannerMessage(
        experiencesError: ApiException(503, '{"detail":"unavailable"}'),
      ),
      contains('데이터를 불러오지 못했습니다'),
    );
  });

  test('careerDataBannerNeedsLogin is true for an auth failure', () {
    expect(
      careerDataBannerNeedsLogin(
        experiencesError: ApiException(401, '{"detail":"Not authenticated"}'),
      ),
      isTrue,
    );
  });

  test('careerDataBannerNeedsLogin ignores server errors', () {
    expect(
      careerDataBannerNeedsLogin(
        experiencesError: ApiException(503, '{"detail":"unavailable"}'),
      ),
      isFalse,
    );
  });
}

import 'dart:async';
import 'dart:io';

import 'package:jasosupporter/data/services/api_client.dart';

/// 데스크톱에서 브라우저로 Google · Kakao · Naver 로그인을 연다.
class SocialAuthService {
  static const int port = 43821;
  static const String redirectUri = 'http://127.0.0.1:$port/callback';

  Future<Object> signIn({
    required ApiClient client,
    required String provider,
  }) async {
    final Object started = await client.postJson(
      '/auth/oauth/start',
      <String, String>{
        'provider': provider,
        'redirect_uri': redirectUri,
      },
      timeout: const Duration(seconds: 20),
    );
    if (started is! Map) {
      throw StateError('로그인 주소를 받지 못했습니다.');
    }
    final String url = '${started['url'] ?? ''}'.trim();
    final String state = '${started['state'] ?? ''}'.trim();
    if (url.isEmpty || state.isEmpty) {
      throw StateError('로그인 주소를 받지 못했습니다.');
    }
    final String code = await _waitForCode(url: url, expectedState: state);
    return client.postJson(
      '/auth/oauth/complete',
      <String, String>{
        'provider': provider,
        'code': code,
        'redirect_uri': redirectUri,
        'state': state,
      },
      timeout: const Duration(seconds: 30),
    );
  }

  Future<String> _waitForCode({
    required String url,
    required String expectedState,
  }) async {
    final HttpServer server;
    try {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
    } on SocketException {
      throw StateError('로그인 창을 열 포트를 쓰지 못했습니다. 다른 로그인 창을 닫고 다시 시도해 주세요.');
    }
    try {
      await Process.run('rundll32', <String>['url.dll,FileProtocolHandler', url]);
      final Timer timeout = Timer(const Duration(minutes: 3), () {
        server.close(force: true);
      });
      try {
        await for (final HttpRequest request in server) {
          final String code = request.uri.queryParameters['code']?.trim() ?? '';
          final String state = request.uri.queryParameters['state']?.trim() ?? '';
          final String error = request.uri.queryParameters['error']?.trim() ?? '';
          request.response.headers.contentType = ContentType.html;
          request.response.write(
            '<!doctype html><meta charset="utf-8"><title>로그인</title>'
            '<p style="font-family:sans-serif">로그인을 마쳤습니다. 이 창을 닫고 앱으로 돌아가 주세요.</p>',
          );
          await request.response.close();
          if (request.uri.path != '/callback') {
            continue;
          }
          if (error.isNotEmpty) {
            throw StateError('로그인이 취소되었습니다.');
          }
          if (code.isEmpty) {
            continue;
          }
          if (state != expectedState) {
            throw StateError('로그인 응답이 올바르지 않습니다.');
          }
          return code;
        }
      } finally {
        timeout.cancel();
      }
      throw StateError('로그인 대기 시간이 지났습니다.');
    } finally {
      await server.close(force: true);
    }
  }
}

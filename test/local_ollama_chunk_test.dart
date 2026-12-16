import 'package:jasosupporter/data/services/local_ollama_ai_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ollamaResponseChunk reads a streamed token', () {
    expect(
      ollamaResponseChunk('{"response":"안녕","done":false}'),
      '안녕',
    );
  });

  test('ollamaResponseChunk skips empty and done markers', () {
    expect(ollamaResponseChunk(''), isNull);
    expect(ollamaResponseChunk('{"response":"","done":true}'), isNull);
  });
}

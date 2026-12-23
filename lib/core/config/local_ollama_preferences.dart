import 'package:jasosupporter/core/config/local_ollama.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 이 PC에서 코칭에 쓰는 Ollama 모델 id.
class LocalOllamaPreferences {
  LocalOllamaPreferences._();

  static const String modelKey = 'jaso_local_ollama_model';

  static Future<String> readModel() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String saved = prefs.getString(modelKey)?.trim() ?? '';
    return preferredLocalModel(saved);
  }

  static Future<void> writeModel(String modelId) async {
    final String id = preferredLocalModel(modelId);
    if (!LocalOllamaConfig.isCatalogModel(id)) {
      return;
    }
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(modelKey, id);
  }
}

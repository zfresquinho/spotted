import 'package:flutter/foundation.dart';

/// Configuração da app. Os valores vêm do app/.env, com:
///   flutter run --dart-define-from-file=.env
class Config {
  /// Endereço da API definido no .env (vazio se não estiver lá).
  static const String _apiUrl = String.fromEnvironment('API_URL');

  /// Endereço da API.
  /// - Se o .env tiver API_URL (ex.: o servidor no Render), usa esse.
  /// - Senão, servidor local: localhost na Web / iOS / macOS,
  ///   10.0.2.2 no emulador Android (aponta para o localhost do computador).
  static String get apiBaseUrl {
    if (_apiUrl.isNotEmpty) return _apiUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  /// Chave dos mapas da CARTO (CARTO_KEY no .env).
  static const String cartoKey = String.fromEnvironment('CARTO_KEY');
}

import 'package:dio/dio.dart';

import '../core/api_config.dart';

// We build Dio once and share it with the whole app.
Dio createDio() {
  return Dio(
    BaseOptions(
      baseUrl: tmdbBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      queryParameters: <String, dynamic>{
        'api_key': tmdbApiKey,
        'language': 'en-US',
      },
    ),
  );
}

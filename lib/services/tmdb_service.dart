import 'package:dio/dio.dart';

import '../core/api_exception.dart';
import '../models/media_detail.dart';
import '../models/media_item.dart';
import '../models/media_page.dart';

// All the network calls to TMDB live here, never inside the widgets.
class TmdbService {
  TmdbService(this._dio);

  final Dio _dio;

  Future<MediaPage> fetchTrending(int page) {
    return _getList('/trending/all/week', page);
  }

  Future<MediaPage> fetchMovies(int page) {
    return _getList('/movie/popular', page);
  }

  Future<MediaPage> fetchSeries(int page) {
    return _getList('/tv/popular', page);
  }

  Future<MediaPage> search(String query, int page) async {
    return _guard(() async {
      final Response<Map<String, dynamic>> response =
          await _dio.get<Map<String, dynamic>>(
        '/search/multi',
        queryParameters: <String, dynamic>{
          'query': query,
          'page': page,
          'include_adult': false,
        },
      );
      return _parsePage(response.data);
    });
  }

  Future<MediaDetail> fetchDetails(MediaType type, int id) async {
    return _guard(() async {
      final String path = type == MediaType.tv ? '/tv/$id' : '/movie/$id';
      final Response<Map<String, dynamic>> response =
          await _dio.get<Map<String, dynamic>>(path);
      final Map<String, dynamic>? data = response.data;
      if (data == null) {
        throw const ApiException('السيرفر رجع رد فاضي، جرب تاني');
      }
      return MediaDetail.fromJson(data, type);
    });
  }

  Future<MediaPage> _getList(String path, int page) async {
    return _guard(() async {
      final Response<Map<String, dynamic>> response =
          await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: <String, dynamic>{'page': page},
      );
      return _parsePage(response.data);
    });
  }

  MediaPage _parsePage(Map<String, dynamic>? data) {
    if (data == null) {
      throw const ApiException('السيرفر رجع رد فاضي، جرب تاني');
    }
    final List<dynamic> results = data['results'] as List<dynamic>? ?? <dynamic>[];
    final List<MediaItem> items = results
        .cast<Map<String, dynamic>>()
        .where((Map<String, dynamic> json) => json['media_type'] != 'person')
        .map(MediaItem.fromJson)
        .toList();
    final int page = (data['page'] ?? 1) as int;
    final int totalPages = (data['total_pages'] ?? 1) as int;

    return MediaPage(items: items, page: page, hasMore: page < totalPages);
  }

  // Every call goes through here so the widgets only see ApiException.
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (error) {
      throw ApiException(_messageFor(error));
    } on ApiException {
      rethrow;
    }
  }

  String _messageFor(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'الاتصال بطيء، جرب تاني بعد لحظة';
      case DioExceptionType.connectionError:
        return 'مفيش اتصال بالإنترنت، اتأكد من الشبكة وجرب تاني';
      case DioExceptionType.badCertificate:
        return 'شهادة الاتصال بالسيرفر غير آمنة';
      case DioExceptionType.cancel:
        return 'تم إلغاء الطلب';
      case DioExceptionType.badResponse:
        return _messageForStatusCode(error.response?.statusCode);
      case DioExceptionType.unknown:
        return 'حصل خطأ غير متوقع، اتأكد من الإنترنت وجرب تاني';
      default:
        return 'حصل خطأ في الاتصال بالسيرفر، جرب تاني';
    }
  }

  String _messageForStatusCode(int? statusCode) {
    if (statusCode == 401) {
      return 'مفتاح TMDB غير صحيح، راجع المفتاح في lib/core/api_config.dart';
    }
    if (statusCode == 404) {
      return 'المحتوى المطلوب مش موجود';
    }
    if (statusCode != null && statusCode >= 500) {
      return 'سيرفر TMDB فيه مشكلة دلوقتي، جرب تاني بعد شوية';
    }
    return 'الطلب فشل (كود $statusCode)';
  }
}

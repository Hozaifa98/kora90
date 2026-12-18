import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:live_score/src/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/news_feed_model.dart';

abstract class NewsDataSource {
  Future<NewsFeedModel> getNews();
}

/// Reads the `news.json` file that ships with the site.
///
/// On the web the file sits next to the app, so it is fetched same-origin and
/// needs no proxy or key. On mobile it is read from the published site.
class NewsDataSourceImpl implements NewsDataSource {
  final Dio dio;
  final SharedPreferences sharedPreferences;

  static const _cacheKey = 'news_feed_cache_v1';

  NewsDataSourceImpl({required this.dio, required this.sharedPreferences});

  String get _feedUrl {
    if (kIsWeb) {
      return Uri.base.resolve('news.json').toString();
    }
    return '${AppConstants.webAppBaseUrl}/news.json';
  }

  @override
  Future<NewsFeedModel> getNews() async {
    try {
      final response = await dio.get<String>(
        _feedUrl,
        options: Options(
          responseType: ResponseType.plain,
          receiveTimeout: const Duration(seconds: 20),
          sendTimeout: const Duration(seconds: 20),
          headers: const {'Cache-Control': 'no-cache'},
        ),
      );
      final raw = response.data;
      if (raw == null || raw.trim().isEmpty) {
        throw const FormatException('empty news feed');
      }
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final model = NewsFeedModel.fromJson(decoded);
      await sharedPreferences.setString(_cacheKey, raw);
      return model;
    } catch (_) {
      // Offline, or the feed is temporarily unavailable: fall back to the last
      // copy that did load, and let the UI say it is a saved copy.
      final cached = sharedPreferences.getString(_cacheKey);
      if (cached != null && cached.trim().isNotEmpty) {
        return NewsFeedModel.fromJson(
          jsonDecode(cached) as Map<String, dynamic>,
          fromCache: true,
        );
      }
      rethrow;
    }
  }
}

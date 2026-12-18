import 'package:live_score/src/features/news/domain/entities/news_feed.dart';
import 'package:live_score/src/features/news/domain/entities/news_item.dart';

/// Parses the `news.json` file published with the web build.
class NewsFeedModel {
  const NewsFeedModel({required this.feed});

  final NewsFeed feed;

  factory NewsFeedModel.fromJson(
    Map<String, dynamic> json, {
    bool fromCache = false,
  }) {
    final rawItems = (json['items'] as List<dynamic>? ?? const []);
    final items = rawItems
        .whereType<Map>()
        .map((item) => NewsItemModel.fromJson(Map<String, dynamic>.from(item)))
        .map((model) => model.toDomain())
        .toList();

    return NewsFeedModel(
      feed: NewsFeed(
        items: items,
        generatedAt: _parseDate(json['generated_at'] as String?),
        fromCache: fromCache,
      ),
    );
  }

  static DateTime? _parseDate(String? value) {
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value)?.toLocal();
  }
}

class NewsItemModel {
  const NewsItemModel({
    required this.id,
    required this.title,
    required this.summary,
    required this.url,
    required this.sourceName,
    required this.sourceId,
    required this.publishedAt,
    this.content,
    this.imageUrl,
  });

  final String id;
  final String title;
  final String summary;
  final String url;
  final String sourceName;
  final String sourceId;
  final DateTime publishedAt;
  final String? content;
  final String? imageUrl;

  factory NewsItemModel.fromJson(Map<String, dynamic> json) {
    final published =
        DateTime.tryParse((json['published'] as String?) ?? '')?.toLocal() ??
        DateTime.now();
    return NewsItemModel(
      id: (json['id'] as String?) ?? (json['url'] as String? ?? ''),
      title: (json['title'] as String?)?.trim() ?? '',
      summary: (json['summary'] as String?)?.trim() ?? '',
      url: (json['url'] as String?) ?? '',
      sourceName: (json['source'] as String?) ?? '',
      sourceId: (json['source_id'] as String?) ?? '',
      publishedAt: published,
      content: (json['content'] as String?)?.trim(),
      imageUrl: json['image'] as String?,
    );
  }

  NewsItem toDomain() => NewsItem(
    id: id,
    title: title,
    summary: summary,
    content: content,
    url: url,
    imageUrl: imageUrl,
    sourceName: sourceName,
    sourceId: sourceId,
    publishedAt: publishedAt,
  );
}

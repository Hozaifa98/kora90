import 'package:equatable/equatable.dart';

/// A single news article coming from an Arabic sports feed.
class NewsItem extends Equatable {
  final String id;
  final String title;
  final String summary;

  /// Full article text when the feed provides it, otherwise null.
  final String? content;
  final String url;
  final String? imageUrl;
  final String sourceName;
  final String sourceId;
  final DateTime publishedAt;

  const NewsItem({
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

  /// The text the article screen shows: the full body when there is one,
  /// otherwise the summary.
  String get body =>
      (content != null && content!.trim().isNotEmpty) ? content!.trim() : summary;

  @override
  List<Object?> get props => [id, url, publishedAt];
}

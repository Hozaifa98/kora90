import 'package:equatable/equatable.dart';

import 'news_item.dart';

/// One load of the news feed.
class NewsFeed extends Equatable {
  final List<NewsItem> items;

  /// When the feed file was generated on the server.
  final DateTime? generatedAt;

  /// True when this came from the local cache because the network failed.
  final bool fromCache;

  const NewsFeed({
    required this.items,
    this.generatedAt,
    this.fromCache = false,
  });

  static const empty = NewsFeed(items: []);

  @override
  List<Object?> get props => [items, generatedAt, fromCache];
}

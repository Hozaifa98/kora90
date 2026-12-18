import 'package:dartz/dartz.dart';
import 'package:live_score/src/core/error/error_handler.dart';

import '../entities/news_feed.dart';

abstract class NewsRepository {
  Future<Either<Failure, NewsFeed>> getNews();
}

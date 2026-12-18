import 'package:dartz/dartz.dart';
import 'package:live_score/src/core/error/error_handler.dart';
import 'package:live_score/src/core/usecase/usecase.dart';
import 'package:live_score/src/features/news/domain/entities/news_feed.dart';
import 'package:live_score/src/features/news/domain/repositories/news_repository.dart';

class GetNewsUseCase extends UseCase<NewsFeed, NoParams> {
  final NewsRepository newsRepository;

  GetNewsUseCase({required this.newsRepository});

  @override
  Future<Either<Failure, NewsFeed>> call(NoParams params) {
    return newsRepository.getNews();
  }
}

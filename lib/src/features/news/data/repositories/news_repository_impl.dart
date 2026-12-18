import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:live_score/src/core/error/error_handler.dart';
import 'package:live_score/src/core/error/response_status.dart';
import 'package:live_score/src/features/news/data/datasources/news_data_source.dart';
import 'package:live_score/src/features/news/domain/entities/news_feed.dart';
import 'package:live_score/src/features/news/domain/repositories/news_repository.dart';

class NewsRepositoryImpl implements NewsRepository {
  final NewsDataSource newsDataSource;

  NewsRepositoryImpl({required this.newsDataSource});

  @override
  Future<Either<Failure, NewsFeed>> getNews() async {
    try {
      final model = await newsDataSource.getNews();
      return Right(model.feed);
    } on DioException catch (error) {
      return Left(ErrorHandler.handle(error).failure);
    } catch (_) {
      return Left(DataSource.unexpected.getFailure());
    }
  }
}

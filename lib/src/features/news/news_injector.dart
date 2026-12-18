import 'package:dio/dio.dart';
import 'package:live_score/src/container_injector.dart';
import 'package:live_score/src/features/news/data/datasources/news_data_source.dart';
import 'package:live_score/src/features/news/data/repositories/news_repository_impl.dart';
import 'package:live_score/src/features/news/domain/repositories/news_repository.dart';
import 'package:live_score/src/features/news/domain/use_cases/news_usecase.dart';
import 'package:live_score/src/features/news/presentation/cubit/news_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void initNews() {
  sl.registerLazySingleton<NewsDataSource>(
    () => NewsDataSourceImpl(
      dio: sl<Dio>(),
      sharedPreferences: sl<SharedPreferences>(),
    ),
  );
  sl.registerLazySingleton<NewsRepository>(
    () => NewsRepositoryImpl(newsDataSource: sl<NewsDataSource>()),
  );
  sl.registerLazySingleton<GetNewsUseCase>(
    () => GetNewsUseCase(newsRepository: sl<NewsRepository>()),
  );
  sl.registerFactory<NewsCubit>(
    () => NewsCubit(getNewsUseCase: sl<GetNewsUseCase>()),
  );
}

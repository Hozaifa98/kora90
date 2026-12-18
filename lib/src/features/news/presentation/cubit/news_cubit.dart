import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:live_score/src/core/usecase/usecase.dart';
import 'package:live_score/src/features/news/domain/entities/news_feed.dart';
import 'package:live_score/src/features/news/domain/use_cases/news_usecase.dart';

part 'news_state.dart';

/// Loads the Arabic news feed and keeps it for the news tab.
class NewsCubit extends Cubit<NewsState> {
  final GetNewsUseCase getNewsUseCase;

  NewsCubit({required this.getNewsUseCase}) : super(const NewsInitial());

  bool _isLoading = false;

  Future<void> loadNews({bool forceRefresh = false}) async {
    if (_isLoading) return;

    if (!forceRefresh && state is NewsLoaded) return;

    _isLoading = true;
    try {
      if (state is! NewsLoaded) emit(const NewsLoading());
      final result = await getNewsUseCase(NoParams());
      result.fold(
        (failure) => emit(NewsLoadFailure(failure.message)),
        (feed) => emit(NewsLoaded(feed)),
      );
    } finally {
      _isLoading = false;
    }
  }
}

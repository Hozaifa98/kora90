part of 'news_cubit.dart';

sealed class NewsState extends Equatable {
  const NewsState();

  @override
  List<Object?> get props => [];
}

final class NewsInitial extends NewsState {
  const NewsInitial();
}

final class NewsLoading extends NewsState {
  const NewsLoading();
}

final class NewsLoaded extends NewsState {
  final NewsFeed feed;

  const NewsLoaded(this.feed);

  @override
  List<Object?> get props => [feed];
}

final class NewsLoadFailure extends NewsState {
  final String message;

  const NewsLoadFailure(this.message);

  @override
  List<Object?> get props => [message];
}

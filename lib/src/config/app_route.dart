import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:live_score/src/features/fixture/presentation/cubit/fixture/fixture_cubit.dart';
import 'package:live_score/src/features/fixture/presentation/cubit/statistics/statistics_cubit.dart';

import '../container_injector.dart';
import '../core/domain/entities/soccer_fixture.dart';
import '../core/l10n/app_l10n.dart';
import '../features/fixture/presentation/screens/fixture_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/soccer/presentation/cubit/leagues/leagues_cubit.dart';
import '../features/soccer/presentation/cubit/soccer/soccer_cubit.dart';
import '../features/soccer/presentation/screens/fixtures_screen.dart';
import '../features/soccer/presentation/screens/soccer_layout.dart';
import '../features/soccer/presentation/screens/soccer_screen.dart';
import '../features/news/domain/entities/news_item.dart';
import '../features/soccer/presentation/screens/standings_screen.dart';
import '../features/news/presentation/cubit/news_cubit.dart';
import '../features/news/presentation/screens/article_screen.dart';
import '../features/news/presentation/screens/news_screen.dart';

class Routes {
  static const String soccer = '/soccer';
  static const String news = '/news';
  static const String article = '/article';
  static const String fixtures = '/fixtures';
  static const String standings = '/standings';
  static const String fixtureDetails = '/fixture_details';
  static const String settings = '/settings';
}

class AppRouter {
  static final router = GoRouter(
    initialLocation: Routes.soccer,
    routes: [
      ShellRoute(
        builder: (_, _, child) {
          return MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) => sl<LeaguesCubit>()..getLeagues(),
              ),
              BlocProvider(create: (context) => sl<SoccerCubit>()),
              BlocProvider(create: (context) => sl<NewsCubit>()),
            ],
            child: SoccerLayout(child: child),
          );
        },
        routes: [
          GoRoute(
            path: Routes.soccer,
            pageBuilder: (context, _) {
              return const NoTransitionPage(child: SoccerScreen());
            },
          ),
          GoRoute(
            path: Routes.news,
            pageBuilder: (context, _) {
              return const NoTransitionPage(child: NewsScreen());
            },
          ),
          GoRoute(
            path: Routes.fixtures,
            pageBuilder: (context, state) {
              return NoTransitionPage(
                child: FixturesScreen(competitionId: state.extra as int?),
              );
            },
          ),
          GoRoute(
            path: Routes.standings,
            pageBuilder: (context, state) {
              return NoTransitionPage(
                child: StandingsScreen(competitionId: state.extra as int?),
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: '${Routes.article}/:id',
        pageBuilder: (context, state) {
          // The article sits outside the shell, so it carries its own news
          // cubit: that is what lets a link with only an id resolve the story.
          return NoTransitionPage(
            child: BlocProvider(
              create: (_) => sl<NewsCubit>(),
              child: ArticleScreen(
                item: state.extra is NewsItem ? state.extra as NewsItem : null,
                id: state.pathParameters['id'],
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: Routes.fixtureDetails,
        pageBuilder: (context, state) {
          return NoTransitionPage(
            child: MultiBlocProvider(
              providers: [
                BlocProvider(create: (_) => sl<FixtureCubit>()),
                BlocProvider(create: (_) => sl<StatisticsCubit>()),
              ],
              child: FixtureScreen(soccerFixture: state.extra as SoccerFixture),
            ),
          );
        },
      ),
      GoRoute(
        path: Routes.settings,
        pageBuilder: (context, state) {
          return const NoTransitionPage(child: SettingsScreen());
        },
      ),
    ],
  );
}

class NoRouteFound extends StatelessWidget {
  const NoRouteFound({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text(context.l10n.noRouteFound)));
  }
}

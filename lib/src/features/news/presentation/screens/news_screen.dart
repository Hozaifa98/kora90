import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:live_score/src/core/constants/app_spacing.dart';
import 'package:live_score/src/core/extensions/context_ext.dart';
import 'package:live_score/src/core/widgets/app_empty.dart';
import 'package:live_score/src/config/app_route.dart';
import 'package:live_score/src/features/news/domain/entities/news_item.dart';
import 'package:live_score/src/features/news/presentation/cubit/news_cubit.dart';
import 'package:live_score/src/features/news/presentation/widgets/news_card.dart';
import 'package:live_score/src/features/news/presentation/widgets/news_time.dart';

import 'package:go_router/go_router.dart';

/// Arabic football news, read from the feed published with the site.
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<NewsCubit>().loadNews();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      // The feed is Arabic: lay the news feature out right-to-left whatever the
      // rest of the app's language is.
      textDirection: TextDirection.rtl,
      child: BlocBuilder<NewsCubit, NewsState>(
      builder: (context, state) {
        return switch (state) {
          NewsLoaded(feed: final feed) => RefreshIndicator(
            color: context.colors.primary,
            backgroundColor: context.colorsExt.surfaceElevated,
            onRefresh:
                () => context.read<NewsCubit>().loadNews(forceRefresh: true),
            child:
                feed.items.isEmpty
                    ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(height: 120),
                        AppEmptyWidget(
                          icon: Icons.article_outlined,
                          message: context.l10n.noNews,
                        ),
                      ],
                    )
                    : _NewsList(items: feed.items, feed: feed),
          ),
          NewsLoadFailure(message: final message) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(height: 120),
              AppEmptyWidget(
                icon: Icons.cloud_off_rounded,
                message: context.l10n.errorMessage(message),
                onRetry: () => context.read<NewsCubit>().loadNews(
                  forceRefresh: true,
                ),
              ),
            ],
          ),
          _ => const _NewsSkeleton(),
        };
      },
      ),
    );
  }
}

class _NewsList extends StatelessWidget {
  final List<NewsItem> items;
  final dynamic feed;

  const _NewsList({required this.items, required this.feed});

  @override
  Widget build(BuildContext context) {
    final generatedAt = feed.generatedAt as DateTime?;
    final fromCache = feed.fromCache as bool;

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.l,
        end: AppSpacing.l,
        top: AppSpacing.s,
        bottom: 120,
      ),
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsetsDirectional.only(
              bottom: AppSpacing.xs,
              top: AppSpacing.xs,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.bolt_rounded,
                  size: 16,
                  color: context.colors.primary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  context.l10n.news,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: context.colors.onSurface,
                  ),
                ),
                const Spacer(),
                if (generatedAt != null)
                  Text(
                    fromCache
                        ? context.l10n.newsSavedCopy
                        : context.l10n.newsUpdatedAt(
                          relativeTime(context, generatedAt),
                        ),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: context.colorsExt.textSubtle,
                    ),
                  ),
              ],
            ),
          );
        }
        final item = items[index - 1];
        return NewsCard(
          item: item,
          onTap: () => context.push('${Routes.article}/${item.id}', extra: item),
        );
      },
    );
  }
}

class _NewsSkeleton extends StatelessWidget {
  const _NewsSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.l,
        end: AppSpacing.l,
        top: AppSpacing.m,
      ),
      itemCount: 6,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s),
      itemBuilder:
          (_, _) => Container(
            height: 102,
            decoration: BoxDecoration(
              color: context.colors.onSurface.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
    );
  }
}

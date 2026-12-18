import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:live_score/src/core/constants/app_decorations.dart';
import 'package:live_score/src/core/constants/app_spacing.dart';
import 'package:live_score/src/core/extensions/context_ext.dart';
import 'package:live_score/src/features/news/domain/entities/news_item.dart';
import 'package:live_score/src/features/news/presentation/cubit/news_cubit.dart';
import 'package:live_score/src/features/news/presentation/widgets/news_time.dart';
import 'package:url_launcher/url_launcher.dart';

/// The story itself, read inside the app.
///
/// Opens either with the story already in hand (tapped from the list) or from
/// a link that only carries its id.
class ArticleScreen extends StatefulWidget {
  final NewsItem? item;
  final String? id;

  const ArticleScreen({super.key, this.item, this.id});

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.item == null) {
      context.read<NewsCubit>().loadNews();
    }
  }

  NewsItem? _resolve() {
    if (widget.item != null) return widget.item;
    final state = context.read<NewsCubit>().state;
    if (state is! NewsLoaded) return null;
    for (final item in state.feed.items) {
      if (item.id == widget.id) return item;
    }
    return null;
  }

  Future<void> _openSource(NewsItem item) async {
    final uri = Uri.tryParse(item.url);
    if (uri == null) return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.newsLoadFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NewsCubit, NewsState>(
      builder: (context, _) {
        final item = _resolve();
        if (item == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: CircularProgressIndicator(color: context.colors.primary),
            ),
          );
        }
        return Directionality(
          textDirection: TextDirection.rtl,
          child: _ArticleView(
            item: item,
            onOpenSource: () => _openSource(item),
          ),
        );
      },
    );
  }
}

class _ArticleView extends StatelessWidget {
  final NewsItem item;
  final VoidCallback onOpenSource;

  const _ArticleView({required this.item, required this.onOpenSource});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final image = item.imageUrl;

    return Scaffold(
      appBar: AppBar(title: Text(item.sourceName)),
      body: ListView(
        padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xxxl),
        children: [
          if (image != null && image.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: ClipRRect(
                borderRadius: AppBorderRadius.cardAll,
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: CachedNetworkImage(
                    imageUrl: image,
                    fit: BoxFit.cover,
                    errorWidget:
                        (_, _, _) => ColoredBox(
                          color: colors.onSurface.withValues(alpha: 0.04),
                        ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  textAlign: TextAlign.start,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: colors.onSurface,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.s),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.sourceName,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s),
                    Text(
                      relativeTime(context, item.publishedAt),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: context.colorsExt.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.l),
                Container(
                  height: 1,
                  color: colors.onSurface.withValues(alpha: 0.08),
                ),
                const SizedBox(height: AppSpacing.l),
                for (final paragraph in item.body.split('\n'))
                  if (paragraph.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.m),
                      child: Text(
                        paragraph.trim(),
                        textAlign: TextAlign.start,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.onSurface.withValues(alpha: 0.92),
                          height: 1.9,
                        ),
                      ),
                    ),
                const SizedBox(height: AppSpacing.m),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onOpenSource,
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: Text(context.l10n.openSource),
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppBorderRadius.mediumAll,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

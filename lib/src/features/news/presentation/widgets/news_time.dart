import 'package:flutter/material.dart';
import 'package:live_score/src/core/extensions/context_ext.dart';

/// Short relative label for a story's publish time, in the app's language.
String relativeTime(BuildContext context, DateTime time) {
  final l10n = context.l10n;
  final difference = DateTime.now().difference(time);

  if (difference.inMinutes < 1) return l10n.justNow;
  if (difference.inMinutes < 60) return l10n.minutesAgo('${difference.inMinutes}');
  if (difference.inHours < 24) return l10n.hoursAgo('${difference.inHours}');
  if (difference.inDays < 30) return l10n.daysAgo('${difference.inDays}');

  final local = time.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day/$month/${local.year}';
}

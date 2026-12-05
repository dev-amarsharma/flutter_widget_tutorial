import 'package:flutter/material.dart';

import '../services/premium_access.dart';
import '../services/purchase_service.dart';
import '../theme/glow_theme.dart';
import 'glow_widgets.dart';

/// Small gold "PRO" tag for locked lessons and tracks.
class ProBadge extends StatelessWidget {
  const ProBadge({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2 : 3,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const LinearGradient(
          colors: [Color(0xFFFFE7A3), GlowColors.gold],
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.workspace_premium_rounded,
            size: compact ? 11 : 13,
            color: GlowColors.deepNight,
          ),
          const SizedBox(width: 3),
          Text(
            'PRO',
            style: GlowText.label(
              size: compact ? 9 : 10,
              color: GlowColors.deepNight,
            ),
          ),
        ],
      ),
    );
  }
}

/// Home-screen card that invites free users to upgrade.
class GoProCard extends StatelessWidget {
  const GoProCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final access = premiumAccess;
    return GlassCard(
      accent: GlowColors.gold,
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      onTap: onTap,
      child: Row(
        children: [
          const IconTile(
            icon: Icons.workspace_premium_rounded,
            color: GlowColors.gold,
            filled: true,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Go Pro', style: GlowText.title(size: 17)),
                const SizedBox(height: 2),
                Text(
                  'Unlock ${access.proLessonCount} more lessons in '
                  '${access.proTrackCount} advanced tracks. No ads.',
                  style: GlowText.caption(size: 12.5),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: GlowColors.mistMuted),
        ],
      ),
    );
  }
}

/// Shown at the end of a Pro lesson's free preview.
class ProLessonLockCard extends StatelessWidget {
  const ProLessonLockCard({super.key, required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    // The page's bottom bar carries the unlock button; the card is tappable.
    return GlassCard(
      accent: GlowColors.gold,
      glowing: true,
      onTap: onUnlock,
      child: Column(
        children: [
          const IconTile(
            icon: Icons.lock_rounded,
            color: GlowColors.gold,
            size: 56,
            filled: true,
          ),
          const SizedBox(height: 12),
          Text(
            'Keep reading with Pro',
            textAlign: TextAlign.center,
            style: GlowText.title(size: 20),
          ),
          const SizedBox(height: 6),
          Text(
            'The rest of this lesson, its examples, tips and quiz are part '
            'of Pro.',
            textAlign: TextAlign.center,
            style: GlowText.caption(size: 13.5),
          ),
        ],
      ),
    );
  }
}

/// The free part of a Pro lesson: its title (with any tagline under it)
/// and its first section, e.g. "## Description". The preview ends where
/// the second section begins. Headings inside code blocks are ignored.
String lessonPreview(String markdown) {
  final lines = markdown.split('\n');
  final headings = <int>[]; // line indexes
  var inCode = false;
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (line.trimLeft().startsWith('```')) {
      inCode = !inCode;
      continue;
    }
    if (!inCode && RegExp(r'^#{1,6} ').hasMatch(line)) headings.add(i);
  }

  // headings[0] is the title when the lesson starts with one.
  final titleFirst =
      headings.isNotEmpty &&
      lines.take(headings.first).every((l) => l.trim().isEmpty);
  final secondSection = titleFirst ? 2 : 1;
  final cut = headings.length > secondSection ? headings[secondSection] : null;
  if (cut != null) {
    return lines.sublist(0, cut).join('\n').trimRight();
  }

  // No clear sections: keep whole paragraphs up to about 600 characters,
  // never stopping inside a code block.
  final buffer = StringBuffer();
  inCode = false;
  for (final paragraph in markdown.split('\n\n')) {
    if (buffer.length > 600 && !inCode) break;
    buffer.write('$paragraph\n\n');
    inCode ^= '```'.allMatches(paragraph).length.isOdd;
  }
  return buffer.toString().trimRight();
}

/// Home-screen banner while a day pass is running: when it ends, and a
/// way to keep Pro afterwards.
class DayPassBanner extends StatelessWidget {
  const DayPassBanner({super.key, required this.until, required this.onTap});

  final DateTime until;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      accent: GlowColors.gold,
      glowing: true,
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      onTap: onTap,
      child: Row(
        children: [
          const IconTile(
            icon: Icons.timer_rounded,
            color: GlowColors.gold,
            filled: true,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PRO DAY PASS',
                  style: GlowText.label(size: 10, color: GlowColors.gold),
                ),
                const SizedBox(height: 2),
                Text(
                  'Everything unlocked until ${formatPassEnd(until)}',
                  style: GlowText.body(size: 13.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const GlowPill(text: 'Keep Pro', color: GlowColors.gold),
        ],
      ),
    );
  }
}

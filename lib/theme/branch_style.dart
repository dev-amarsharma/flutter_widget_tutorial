import 'package:flutter/material.dart';

import '../models/catalog_section.dart';
import 'glow_theme.dart';

/// Every branch (learning track / category) shares one visual style but has
/// its own base colour and icon.
class BranchStyle {
  final Color color;
  final IconData icon;

  const BranchStyle(this.color, this.icon);

  factory BranchStyle.of(CatalogSection section) =>
      BranchStyle(GlowColors.branch(section.colorIndex), _iconFor(section.title));

  static IconData _iconFor(String title) {
    final t = title.toLowerCase();
    const map = <String, IconData>{
      // Language / platform keywords first so "Advanced HTML" gets the
      // HTML icon rather than the generic "advanced" one.
      'html': Icons.html_rounded,
      'css': Icons.css_rounded,
      'javascript': Icons.javascript_rounded,
      'kotlin': Icons.code_rounded,
      'compose': Icons.view_quilt_rounded,
      // Data structures & algorithms tracks.
      'analysis': Icons.query_stats_rounded,
      'recursion': Icons.replay_rounded,
      'linked': Icons.link_rounded,
      'stack': Icons.layers_rounded,
      'tree': Icons.account_tree_rounded,
      'heap': Icons.filter_list_rounded,
      'graph': Icons.hub_rounded,
      'sort': Icons.sort_rounded,
      'search': Icons.search_rounded,
      'hash': Icons.tag_rounded,
      'string': Icons.text_fields_rounded,
      'design': Icons.lightbulb_rounded,
      'complexity': Icons.psychology_rounded,
      'android': Icons.android_rounded,
      'data': Icons.storage_rounded,
      'architecture': Icons.account_tree_rounded,
      'performance': Icons.speed_rounded,
      'project': Icons.rocket_launch_rounded,
      'dart': Icons.code_rounded,
      'basic': Icons.widgets_rounded,
      'app dev': Icons.rocket_launch_rounded,
      'advanced': Icons.auto_awesome_rounded,
      'container': Icons.crop_square_rounded,
      'layout': Icons.dashboard_rounded,
      'scroll': Icons.swap_vert_rounded,
      'styl': Icons.palette_rounded,
      'theme': Icons.palette_rounded,
      'button': Icons.smart_button_rounded,
      'structure': Icons.account_tree_rounded,
      'input': Icons.edit_note_rounded,
      'form': Icons.edit_note_rounded,
      'dialog': Icons.chat_bubble_rounded,
      'navigation': Icons.alt_route_rounded,
      'async': Icons.hourglass_top_rounded,
      'interaction': Icons.touch_app_rounded,
      'paint': Icons.brush_rounded,
      'indicator': Icons.donut_large_rounded,
      'anim': Icons.animation_rounded,
      'cupertino': Icons.phone_iphone_rounded,
      'custom': Icons.extension_rounded,
      'state': Icons.sync_alt_rounded,
      'firebase': Icons.local_fire_department_rounded,
      'test': Icons.bug_report_rounded,
    };
    for (final entry in map.entries) {
      if (t.contains(entry.key)) return entry.value;
    }
    return Icons.explore_rounded;
  }
}

/// Colour for a difficulty level string.
Color levelColor(String level) {
  switch (level.toLowerCase()) {
    case 'beginner':
      return GlowColors.lime;
    case 'intermediate':
      return GlowColors.gold;
    case 'advanced':
      return GlowColors.pink;
    default:
      return GlowColors.cyan;
  }
}

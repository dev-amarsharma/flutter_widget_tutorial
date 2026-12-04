import 'package:shared_preferences/shared_preferences.dart';
import '../models/catalog_section.dart';

const _prefDate = 'lotd_date';
const _prefAsset = 'lotd_asset';

class LessonOfDayService {
  Future<CatalogItem?> getLessonOfDay(
    List<CatalogSection> sections, {
    required bool Function({
      required String? topicId,
      required String assetPath,
    }) isRead,
    bool Function(CatalogItem item)? isAvailable,
  }) async {
    bool canPick(CatalogItem item) =>
        !item.isLegacy &&
        !isRead(topicId: item.topicId, assetPath: item.assetPath) &&
        (isAvailable?.call(item) ?? true);

    final today = _todayString();
    final prefs = await SharedPreferences.getInstance();

    if (prefs.getString(_prefDate) == today) {
      final savedAsset = prefs.getString(_prefAsset);
      if (savedAsset != null) {
        for (final section in sections) {
          for (final item in section.items) {
            // Today's pick stays, unless it was finished or is now out of
            // reach (for example a Pro lesson after the day pass ended).
            if (item.assetPath == savedAsset &&
                (isAvailable?.call(item) ?? true)) {
              return item;
            }
          }
        }
      }
    }

    final unread = <CatalogItem>[];
    for (final section in sections) {
      for (final item in section.items) {
        if (canPick(item)) unread.add(item);
      }
    }

    if (unread.isEmpty) return null;

    final seed = _dayOfYear();
    final picked = unread[seed % unread.length];

    await prefs.setString(_prefDate, today);
    await prefs.setString(_prefAsset, picked.assetPath);

    return picked;
  }

  String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  int _dayOfYear() {
    final now = DateTime.now();
    return now.difference(DateTime(now.year)).inDays + 1;
  }
}

final lessonOfDayService = LessonOfDayService();

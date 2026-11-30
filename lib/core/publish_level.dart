import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class PublishLevel {
  static const String prefsKey = 'sen_insta_publish_level';

  static const List<String> all = [
    'automatic',
    'semiAutomatic',
    'assistant',
  ];

  static Future<String?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(prefsKey);
    if (value == null || !all.contains(value)) return null;
    return value;
  }

  static Future<void> save(String level) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsKey, level);
  }

  static String _t(String lang, String fa, String en, String ar) {
    if (lang == 'en') return en;
    if (lang == 'ar') return ar;
    return fa;
  }

  static String title(String level, String lang) {
    switch (level) {
      case 'semiAutomatic':
        return _t(lang, 'نیمه‌خودکار', 'Semi-automatic', 'شبه آلي');
      case 'assistant':
        return _t(lang, 'فقط دستیار', 'Assistant only', 'مساعد فقط');
      default:
        return _t(lang, 'کاملاً خودکار', 'Fully automatic', 'آلي بالكامل');
    }
  }

  static String description(String level, String lang) {
    switch (level) {
      case 'semiAutomatic':
        return _t(
          lang,
          'ربات محتوا را آماده می‌کند و در زمان انتشار از شما تأیید می‌گیرد. فقط با تأیید شما منتشر می‌شود.',
          'The robot prepares the content and asks for your approval at publishing time. It publishes only after you approve.',
          'يجهّز الروبوت المحتوى ويطلب موافقتك وقت النشر. ولا ينشر إلا بعد موافقتك.',
        );
      case 'assistant':
        return _t(
          lang,
          'ربات فقط دستیار است و محتوا تولید می‌کند (کپشن، هشتگ، ایده). انتشار و بقیه کارها با مدیر (خودتان) است.',
          'The robot is only an assistant and produces content (captions, hashtags, ideas). Publishing and everything else is up to the manager (you).',
          'الروبوت مساعد فقط وينتج المحتوى (تسميات، وسوم، أفكار). النشر وبقية الأعمال على المدير (أنت).',
        );
      default:
        return _t(
          lang,
          'کاربر فقط برنامه را باز می‌کند. ربات خودش پست‌های آماده‌شده را در زمانشان بدون پرسیدن منتشر می‌کند. مسئولیت محتوا و زمان‌بندی با شماست.',
          'You just open the app. The robot publishes your prepared posts at their scheduled times without asking. You are responsible for the content and timing.',
          'كل ما عليك فتح التطبيق. ينشر الروبوت منشوراتك الجاهزة في أوقاتها دون سؤال. المسؤولية عن المحتوى والتوقيت عليك.',
        );
    }
  }

  static String shortNote(String level, String lang) {
    switch (level) {
      case 'semiAutomatic':
        return _t(
          lang,
          'بعد از اتصال: با تأیید شما منتشر می‌شود',
          'After connection: published after your approval',
          'بعد الربط: يُنشر بعد موافقتك',
        );
      case 'assistant':
        return _t(
          lang,
          'فقط تولید محتوا؛ انتشار با شما',
          'Content creation only; you publish',
          'إنتاج المحتوى فقط؛ أنت تنشر',
        );
      default:
        return _t(
          lang,
          'بعد از اتصال: با باز کردن برنامه، خودکار منتشر می‌شود',
          'After connection: publishes automatically when you open the app',
          'بعد الربط: ينشر تلقائياً عند فتح التطبيق',
        );
    }
  }
}

class Autopilot {
  // تعداد پست‌های صف که زمانشان رسیده است
  static Future<int> dueCount() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.get('sen_insta_posts');
    if (raw is! String || raw.isEmpty) return 0;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return 0;
      final now = DateTime.now();
      var n = 0;
      for (final item in decoded) {
        if (item is Map) {
          final t = DateTime.tryParse((item['scheduledAt'] ?? '').toString());
          if (t != null && !t.isAfter(now)) n++;
        }
      }
      return n;
    } catch (_) {
      return 0;
    }
  }
}

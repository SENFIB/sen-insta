import 'package:shared_preferences/shared_preferences.dart';

class PublishLevel {
  static const String prefsKey = 'sen_insta_publish_level';

  static const List<String> all = [
    'advisor',
    'assistant',
    'semiAutomatic',
    'automatic',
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
      case 'advisor':
        return _t(lang, 'مشاور', 'Advisor', 'مستشار');
      case 'assistant':
        return _t(lang, 'دستیار', 'Assistant', 'مساعد');
      case 'semiAutomatic':
        return _t(lang, 'نیمه‌خودکار', 'Semi-automatic', 'شبه آلي');
      default:
        return _t(lang, 'خودکار', 'Automatic', 'آلي');
    }
  }

  static String description(String level, String lang) {
    switch (level) {
      case 'advisor':
        return _t(
          lang,
          'ربات فقط پیشنهاد می‌دهد (کپشن، هشتگ، زمان). انتشار و هر اقدام دیگر را خودتان انجام می‌دهید.',
          'The robot only suggests (captions, hashtags, timing). You do the publishing and every other action yourself.',
          'يقترح الروبوت فقط (التسميات، الوسوم، التوقيت). تقوم بالنشر وأي إجراء آخر بنفسك.',
        );
      case 'assistant':
        return _t(
          lang,
          'ربات پست را آماده می‌کند و یادآوری می‌دهد، ولی انتشار را خودتان انجام می‌دهید.',
          'The robot prepares posts and reminds you, but you publish them yourself.',
          'يجهّز الروبوت المنشورات ويذكّرك، لكنك تنشرها بنفسك.',
        );
      case 'semiAutomatic':
        return _t(
          lang,
          'ربات همه‌چیز را آماده می‌کند و در زمان مقرر برای تأیید شما می‌فرستد. فقط با تأیید شما منتشر می‌شود.',
          'The robot prepares everything and asks for your approval at the scheduled time. It publishes only after you approve.',
          'يجهّز الروبوت كل شيء ويطلب موافقتك في الوقت المحدد. ولا ينشر إلا بعد موافقتك.',
        );
      default:
        return _t(
          lang,
          'ربات در زمان تعیین‌شده، بدون پرسیدن، با عکس یا ویدئوی شما منتشر می‌کند. مسئولیت محتوا و زمان‌بندی با شماست.',
          'The robot publishes your photo or video at the scheduled time without asking. You are responsible for the content and timing.',
          'ينشر الروبوت صورتك أو الفيديو في الوقت المحدد دون سؤال. المسؤولية عن المحتوى والتوقيت عليك.',
        );
    }
  }

  static String shortNote(String level, String lang) {
    switch (level) {
      case 'advisor':
        return _t(
          lang,
          'بعد از اتصال: فقط پیشنهاد؛ انتشار با شما',
          'After connection: suggestions only; you publish',
          'بعد الربط: اقتراحات فقط؛ أنت تنشر',
        );
      case 'assistant':
        return _t(
          lang,
          'بعد از اتصال: یادآوری؛ انتشار با شما',
          'After connection: reminder; you publish',
          'بعد الربط: تذكير؛ أنت تنشر',
        );
      case 'semiAutomatic':
        return _t(
          lang,
          'بعد از اتصال: با تأیید شما منتشر می‌شود',
          'After connection: published after your approval',
          'بعد الربط: يُنشر بعد موافقتك',
        );
      default:
        return _t(
          lang,
          'بعد از اتصال: خودکار در زمان تعیین‌شده منتشر می‌شود',
          'After connection: published automatically at the set time',
          'بعد الربط: يُنشر تلقائياً في الوقت المحدد',
        );
    }
  }
}

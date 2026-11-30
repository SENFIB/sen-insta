import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// نتیجه‌ی تحقیق: عنوان مقاله‌ها و جمله‌های کوتاه و قابل استفاده
class ResearchResult {
  final List<String> titles;
  final List<String> sentences;

  const ResearchResult({required this.titles, required this.sentences});

  static const ResearchResult empty =
      ResearchResult(titles: <String>[], sentences: <String>[]);

  bool get isEmpty => sentences.isEmpty;
  bool get isNotEmpty => sentences.isNotEmpty;
}

/// تحقیق ساده از ویکی‌پدیا (API رسمی، رایگان و بدون کلید)
/// فقط مقاله‌هایی که عنوانشان به موضوع مربوط است قبول می‌شوند.
class WebResearch {
  static const Duration _timeout = Duration(seconds: 12);

  /// کلمه‌های حساس: هر جمله یا عنوانی که شامل آنها باشد حذف می‌شود
  static const List<String> _blocked = [
    // فارسی
    'سوتین', 'سینه بند', 'سینه‌بند', 'برهنگ', 'عریان', 'سکس', 'جنسی',
    'پورن', 'شهوت', 'تجاوز', 'خودکشی', 'قتل', 'تروریست', 'مواد مخدر',
    // انگليسي
    'porn', 'nude', 'nudity', 'naked', 'sex', 'erotic', 'brassiere',
    'bra ', 'suicide', 'rape', 'terror',
    // عربي
    'عري', 'إباح', 'جنس', 'اغتصاب', 'انتحار', 'إرهاب',
  ];

  static String _wikiLang(String lang) {
    if (lang == 'fa' || lang == 'ar' || lang == 'en') return lang;
    return 'en';
  }

  /// یکسان‌سازی متن برای مقایسه
  static String _norm(String s) {
    return s
        .toLowerCase()
        .replaceAll('ي', 'ی')
        .replaceAll('ك', 'ک')
        .replaceAll('ـ', '')
        .replaceAll('\u200c', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static bool _isBlocked(String text) {
    final n = ' ${_norm(text)} ';
    for (final w in _blocked) {
      if (n.contains(_norm(w))) return true;
    }
    return false;
  }

  /// کلمه‌های اصلی موضوع (بدون پسوند جمع ساده)
  static List<String> _keywords(String topic) {
    final words = _norm(topic)
        .split(' ')
        .map((w) {
          var x = w;
          if (x.length > 4 && x.endsWith('های')) {
            x = x.substring(0, x.length - 3);
          } else if (x.length > 3 && x.endsWith('ها')) {
            x = x.substring(0, x.length - 2);
          }
          return x;
        })
        .where((w) => w.length >= 3)
        .toList();
    if (words.isNotEmpty) return words;
    final fallback = _norm(topic);
    return fallback.isEmpty ? <String>[] : <String>[fallback];
  }

  static bool _titleMatches(String title, List<String> keywords) {
    final t = _norm(title);
    for (final k in keywords) {
      if (t.contains(k)) return true;
    }
    return false;
  }

  static Future<ResearchResult> search(String topic, String lang) async {
    final clean = topic.trim();
    if (clean.isEmpty) return ResearchResult.empty;

    final keywords = _keywords(clean);
    if (keywords.isEmpty) return ResearchResult.empty;

    var result = await _query(clean, lang, keywords);

    if (result.sentences.isEmpty) {
      final words = clean
          .split(RegExp(r'\s+'))
          .where((w) => w.length > 2)
          .toList();
      words.sort((a, b) => b.length.compareTo(a.length));
      for (final w in words.take(2)) {
        result = await _query(w, lang, keywords);
        if (result.sentences.isNotEmpty) break;
      }
    }
    return result;
  }

  static Future<ResearchResult> _query(
    String text,
    String lang,
    List<String> keywords,
  ) async {
    try {
      final host = '${_wikiLang(lang)}.wikipedia.org';
      final uri = Uri.https(host, '/w/api.php', {
        'action': 'query',
        'format': 'json',
        'generator': 'search',
        'gsrsearch': text,
        'gsrlimit': '6',
        'prop': 'extracts',
        'exintro': '1',
        'explaintext': '1',
        'exlimit': '6',
        'redirects': '1',
      });

      final res = await http.get(uri, headers: {
        'User-Agent': 'SENInsta/1.0 (caption research)',
        'Accept': 'application/json',
      }).timeout(_timeout);

      if (res.statusCode != 200) return ResearchResult.empty;

      final data = jsonDecode(utf8.decode(res.bodyBytes));
      if (data is! Map) return ResearchResult.empty;
      final query = data['query'];
      if (query is! Map) return ResearchResult.empty;
      final pages = query['pages'];
      if (pages is! Map) return ResearchResult.empty;

      final list = <Map>[];
      for (final p in pages.values) {
        if (p is Map) list.add(p);
      }
      list.sort((a, b) {
        final ai = a['index'] is int ? a['index'] as int : 999;
        final bi = b['index'] is int ? b['index'] as int : 999;
        return ai.compareTo(bi);
      });

      final titles = <String>[];
      final sentences = <String>[];
      var usedPages = 0;

      for (final page in list) {
        if (usedPages >= 2) break;

        final title = (page['title'] ?? '').toString().trim();
        final extract = (page['extract'] ?? '').toString();
        if (title.isEmpty) continue;

        // فقط مقاله‌ای که عنوانش به موضوع مربوط است
        if (!_titleMatches(title, keywords)) continue;
        // عنوان حساس قبول نیست
        if (_isBlocked(title)) continue;

        final cleaned = extract
            .replaceAll(RegExp(r'\([^)]*\)'), ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();

        final parts = cleaned.split(RegExp(r'[\.!\?؟]\s+'));
        final pageSentences = <String>[];
        for (final part in parts) {
          final s = part.trim();
          if (s.length < 30 || s.length > 150) continue;
          if (_isBlocked(s)) continue;
          if (sentences.contains(s) || pageSentences.contains(s)) continue;
          pageSentences.add(s);
          if (pageSentences.length >= 3) break;
        }

        if (pageSentences.isEmpty) continue;

        titles.add(title);
        sentences.addAll(pageSentences);
        usedPages++;
      }

      return ResearchResult(titles: titles, sentences: sentences);
    } on TimeoutException {
      return ResearchResult.empty;
    } catch (_) {
      return ResearchResult.empty;
    }
  }
}

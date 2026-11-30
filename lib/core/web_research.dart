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
class WebResearch {
  static const Duration _timeout = Duration(seconds: 12);

  static String _wikiLang(String lang) {
    if (lang == 'fa' || lang == 'ar' || lang == 'en') return lang;
    return 'en';
  }

  static Future<ResearchResult> search(String topic, String lang) async {
    final clean = topic.trim();
    if (clean.isEmpty) return ResearchResult.empty;

    var result = await _query(clean, lang);

    if (result.sentences.isEmpty) {
      final words = clean
          .split(RegExp(r'\s+'))
          .where((w) => w.length > 1)
          .toList();
      words.sort((a, b) => b.length.compareTo(a.length));
      for (final w in words.take(2)) {
        result = await _query(w, lang);
        if (result.sentences.isNotEmpty) break;
      }
    }
    return result;
  }

  static Future<ResearchResult> _query(String text, String lang) async {
    try {
      final host = '${_wikiLang(lang)}.wikipedia.org';
      final uri = Uri.https(host, '/w/api.php', {
        'action': 'query',
        'format': 'json',
        'generator': 'search',
        'gsrsearch': text,
        'gsrlimit': '3',
        'prop': 'extracts',
        'exintro': '1',
        'explaintext': '1',
        'exlimit': '3',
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

      for (final page in list) {
        final title = (page['title'] ?? '').toString().trim();
        final extract = (page['extract'] ?? '').toString();
        if (title.isNotEmpty) titles.add(title);

        final cleaned = extract
            .replaceAll(RegExp(r'\([^)]*\)'), ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();

        final parts = cleaned.split(RegExp(r'[\.!\?؟]\s+'));
        var taken = 0;
        for (final part in parts) {
          final s = part.trim();
          if (s.length < 30 || s.length > 150) continue;
          if (sentences.contains(s)) continue;
          sentences.add(s);
          taken++;
          if (taken >= 4) break;
        }
      }

      return ResearchResult(titles: titles, sentences: sentences);
    } on TimeoutException {
      return ResearchResult.empty;
    } catch (_) {
      return ResearchResult.empty;
    }
  }
}

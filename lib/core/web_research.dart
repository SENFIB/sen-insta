import 'package:http/http.dart' as http;

class ResearchResult {
  final List<String> titles;
  final List<String> sentences;

  const ResearchResult({required this.titles, required this.sentences});

  bool get isEmpty => sentences.isEmpty;
}

class WebResearch {
  static const ResearchResult _empty =
      ResearchResult(titles: [], sentences: []);

  static Future<ResearchResult> search(String topic, String lang) async {
    final code = (lang == 'en' || lang == 'ar') ? lang : 'fa';
    var result = await _query(topic, code);
    if (result.isEmpty) {
      final words = topic
          .split(RegExp(r'\s+'))
          .where((w) => w.length >= 3)
          .toList()
        ..sort((a, b) => b.length.compareTo(a.length));
      for (final w in words.take(2)) {
        result = await _query(w, code);
        if (!result.isEmpty) break;
      }
    }
    return result;
  }

  static Future<ResearchResult> _query(String q, String code) async {
    try {
      final uri = Uri.https('$code.wikipedia.org', '/w/api.php', {
        'action': 'query',
        'generator': 'search',
        'gsrsearch': q,
        'gsrlimit': '3',
        'prop': 'extracts',
        'exintro': '1',
        'explaintext': '1',
        'exlimit': '3',
        'format': 'json',
        'formatversion': '2',
      });
      final res = await http.get(
        uri,
        headers: {'User-Agent': 'SENInsta/1.0 (caption research)'},
      ).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return _empty;

      final data = jsonDecode(utf8.decode(res.bodyBytes));
      final pages = data['query']?['pages'];
      if (pages is! List) return _empty;

      final list = pages.whereType<Map>().toList()
        ..sort((a, b) => ((a['index'] ?? 99) as num)
            .compareTo((b['index'] ?? 99) as num));

      final titles = <String>[];
      final sentences = <String>[];
      for (final p in list) {
        final title = (p['title'] ?? '').toString().trim();
        final extract = (p['extract'] ?? '').toString();
        if (title.isEmpty || extract.isEmpty) continue;

        final cleaned = extract
            .replaceAll(RegExp(r'\([^)]*\)'), '')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        final parts = cleaned.split(RegExp(r'(?<=[.!?؟۔])\s+'));
        var taken = 0;
        for (final s in parts) {
          final t = s.trim();
          if (t.length < 30 || t.length > 150) continue;
          if (sentences.contains(t)) continue;
          sentences.add(t);
          taken++;
          if (taken >= 4) break;
        }
        if (taken > 0) titles.add(title);
      }
      return ResearchResult(titles: titles, sentences: sentences);
    } catch (_) {
      return _empty;
    }
  }
}

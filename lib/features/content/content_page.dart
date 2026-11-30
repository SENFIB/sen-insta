import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/web_research.dart';

class ContentPage extends StatefulWidget {
  final String lang;

  const ContentPage({super.key, required this.lang});

  @override
  State<ContentPage> createState() => _ContentPageState();
}

class _ContentPageState extends State<ContentPage> {
  static const String _draftsKey = 'sen_insta_drafts';
  static const int _maxDrafts = 100;

  static const Map<String, Map<String, List<String>>> _hooks = {
    'fa': {
      'engage': [
        'می‌خواهید نظر شما را درباره {t} بدانیم؟',
        'امروز یک سؤال درباره {t} دارم!',
        '{t}؛ شما کدام طرف هستید؟',
      ],
      'sell': [
        'فرصت ویژه برای {t} شروع شد!',
        'اگر دنبال {t} هستید، این پست مال شماست.',
        'جدیدترین {t} حالا در دسترس است!',
      ],
      'inform': [
        'درباره {t} چه می‌دانید؟',
        'چند نکته کوتاه و مفید درباره {t}',
        'قبل از هر کاری درباره {t} این را بدانید.',
      ],
    },
    'en': {
      'engage': [
        'We would love to hear what you think about {t}!',
        'Quick question about {t} today!',
        '{t}: which side are you on?',
      ],
      'sell': [
        'A special offer on {t} just started!',
        'Looking for {t}? This post is for you.',
        'The latest {t} is now available!',
      ],
      'inform': [
        'What do you know about {t}?',
        'A few short and useful facts about {t}',
        'Before anything else, know this about {t}.',
      ],
    },
    'ar': {
      'engage': [
        'هل تحبون أن نعرف رأيكم في {t}؟',
        'عندي سؤال اليوم عن {t}!',
        '{t}؛ مع أي فريق أنتم؟',
      ],
      'sell': [
        'بدأ العرض الخاص على {t}!',
        'إذا كنتم تبحثون عن {t} فهذا المنشور لكم.',
        'أحدث {t} متوفر الآن!',
      ],
      'inform': [
        'ماذا تعرفون عن {t}؟',
        'معلومات قصيرة ومفيدة عن {t}',
        'قبل أي خطوة، اعرفوا هذا عن {t}.',
      ],
    },
  };

  static const Map<String, List<String>> _body = {
    'fa': [
      'کیفیت و جزئیات برای ما در {t} از همه چیز مهم‌تر است.',
      'هر روز تلاش می‌کنیم {t} را برای شما بهتر کنیم.',
      'ساده، کاربردی و متناسب با نیاز شما.',
      'ما به نظر و تجربه شما اهمیت می‌دهیم.',
      'کنار ما بمانید تا بیشتر از {t} بگوییم.',
    ],
    'en': [
      'Quality and details matter most to us in {t}.',
      'Every day we work to make {t} better for you.',
      'Simple, practical and made for your needs.',
      'Your feedback and experience matter to us.',
      'Stay with us for more about {t}.',
    ],
    'ar': [
      'الجودة والتفاصيل في {t} أهم شيء عندنا.',
      'نعمل كل يوم لنجعل {t} أفضل لكم.',
      'بسيط وعملي ومناسب لاحتياجاتكم.',
      'رأيكم وتجربتكم يهمّاننا.',
      'ابقوا معنا لنحدثكم أكثر عن {t}.',
    ],
  };

  static const Map<String, Map<String, List<String>>> _cta = {
    'fa': {
      'engage': [
        'نظرتان را در کامنت‌ها بنویسید.',
        'این پست را با یک دوستتان به اشتراک بگذارید.',
        'اگر موافقید، ذخیره‌اش کنید.',
      ],
      'sell': [
        'برای سفارش به دایرکت پیام بدهید.',
        'همین حالا سفارش خود را ثبت کنید.',
        'برای اطلاع از قیمت، «قیمت» را کامنت کنید.',
      ],
      'inform': [
        'اگر مفید بود، ذخیره‌اش کنید.',
        'برای نکات بیشتر، پیج را دنبال کنید.',
        'سؤالی دارید؟ در کامنت‌ها بپرسید.',
      ],
    },
    'en': {
      'engage': [
        'Tell us your opinion in the comments.',
        'Share this post with a friend.',
        'If you agree, save it.',
      ],
      'sell': [
        'Send us a DM to order.',
        'Place your order now.',
        'Comment "price" to get the price.',
      ],
      'inform': [
        'Save this post if it helped.',
        'Follow the page for more tips.',
        'Have a question? Ask in the comments.',
      ],
    },
    'ar': {
      'engage': [
        'اكتبوا رأيكم في التعليقات.',
        'شاركوا المنشور مع صديق.',
        'إذا وافقتم، احفظوه.',
      ],
      'sell': [
        'للطلب راسلونا على الخاص.',
        'سجّلوا طلبكم الآن.',
        'لمعرفة السعر اكتبوا «السعر» في التعليقات.',
      ],
      'inform': [
        'إذا أفادكم احفظوه.',
        'لمزيد من النصائح تابعوا الصفحة.',
        'عندكم سؤال؟ اسألوا في التعليقات.',
      ],
    },
  };

  static const Map<String, List<String>> _tags = {
    'fa': [
      'اینستاگرام',
      'بازاریابی',
      'کسب_و_کار',
      'محتوا',
      'خلاقیت',
      'برند',
      'ایده',
      'کیفیت',
      'تبلیغات',
    ],
    'en': [
      'instagram',
      'marketing',
      'business',
      'content',
      'creative',
      'brand',
      'ideas',
      'quality',
      'socialmedia',
    ],
    'ar': [
      'انستغرام',
      'تسويق',
      'أعمال',
      'محتوى',
      'إبداع',
      'علامة_تجارية',
      'أفكار',
      'جودة',
    ],
  };

  static const List<String> _emojis = [
    '✨',
    '🔥',
    '💜',
    '🌟',
    '💫',
    '📌',
    '😍',
    '👌',
    '🎯',
    '💡',
  ];

  final TextEditingController _topic = TextEditingController();

  String _goal = 'engage';
  double _lines = 5;
  double _hashCount = 10;
  bool _emoji = true;
  bool _ctaOn = true;
  bool _spaced = true;
  bool _researchOn = true;
  bool _busy = false;

  String _caption = '';
  String _hashtags = '';
  String? _error;
  String _researchNote = '';
  ResearchResult? _lastResearch;
  String _lastKey = '';
  List<String> _usedTitles = [];

  List<Map<String, String>> _drafts = [];

  String tr(String fa, String en, String ar) {
    if (widget.lang == 'en') return en;
    if (widget.lang == 'ar') return ar;
    return fa;
  }

  String get _langKey {
    if (widget.lang == 'en' || widget.lang == 'ar') return widget.lang;
    return 'fa';
  }

  @override
  void initState() {
    super.initState();
    _loadDrafts();
  }

  @override
  void dispose() {
    _topic.dispose();
    super.dispose();
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _loadDrafts() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.get(_draftsKey);
    dynamic decoded;
    try {
      if (stored is String && stored.isNotEmpty) {
        decoded = jsonDecode(stored);
      } else if (stored is List) {
        decoded = stored;
      }
    } catch (_) {
      decoded = null;
    }

    final list = <Map<String, String>>[];
    if (decoded is List) {
      var i = 0;
      for (final item in decoded) {
        i++;
        if (item is String) {
          if (item.trim().isNotEmpty) {
            list.add({'id': 'old$i', 'text': item});
          }
        } else if (item is Map) {
          final text =
              (item['text'] ?? item['caption'] ?? item['content'] ?? '')
                  .toString();
          if (text.trim().isEmpty) continue;
          list.add({'id': (item['id'] ?? 'old$i').toString(), 'text': text});
        }
      }
    }

    if (!mounted) return;
    setState(() => _drafts = list);
  }

  Future<void> _saveDrafts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_draftsKey, jsonEncode(_drafts));
  }

  Future<void> _generate() async {
    if (_busy) return;
    final topic = _topic.text.trim();
    if (topic.isEmpty) {
      setState(() {
        _error = tr(
          'اول موضوع پست را بنویسید.',
          'Write the post topic first.',
          'اكتب موضوع المنشور أولاً.',
        );
      });
      return;
    }

    setState(() {
      _error = null;
      _busy = true;
    });

    ResearchResult? info;
    var note = '';
    if (_researchOn) {
      final key = '$topic|$_langKey';
      if (_lastResearch != null && _lastKey == key) {
        info = _lastResearch;
      } else {
        info = await WebResearch.search(topic, _langKey);
        if (!info.isEmpty) {
          _lastResearch = info;
          _lastKey = key;
        }
      }
      if (info == null || info.isEmpty) {
        note = tr(
          'چیزی درباره این موضوع پیدا نشد (یا اینترنت قطع است). کپشن با قالب‌های آماده ساخته شد. موضوع را کلی‌تر یا دقیق‌تر بنویسید.',
          'Nothing was found for this topic (or you are offline). The caption was made from ready templates. Try a broader or more precise topic.',
          'لم يتم العثور على شيء عن هذا الموضوع (أو لا يوجد إنترنت). تم إنشاء التسمية بقوالب جاهزة. جرّب موضوعاً أعم أو أدق.',
        );
      }
    }

    if (!mounted) return;
    _build(topic, info);
    setState(() {
      _busy = false;
      _researchNote = note;
    });
  }

  void _build(String topic, ResearchResult? info) {
    final rnd = Random();
    final lang = _langKey;
    final n = _lines.round();

    String fill(String s) => s.replaceAll('{t}', topic);

    final hooks = List<String>.of(_hooks[lang]![_goal]!)..shuffle(rnd);
    final ctas = List<String>.of(_cta[lang]![_goal]!)..shuffle(rnd);

    final lines = <String>[fill(hooks.first)];
    final withCta = _ctaOn && n >= 2;
    final middle = n - 1 - (withCta ? 1 : 0);

    final facts = info == null
        ? <String>[]
        : (List<String>.of(info.sentences)..shuffle(rnd));
    var pool = <String>[];
    for (var i = 0; i < middle; i++) {
      if (i < facts.length) {
        lines.add(facts[i]);
      } else {
        if (pool.isEmpty) {
          pool = List<String>.of(_body[lang]!)..shuffle(rnd);
        }
        lines.add(fill(pool.removeLast()));
      }
    }
    if (withCta) lines.add(ctas.first);

    if (_emoji) {
      final emojis = List<String>.of(_emojis)..shuffle(rnd);
      for (var i = 0; i < lines.length; i++) {
        lines[i] = '${lines[i]} ${emojis[i % emojis.length]}';
      }
    }

    final tags = <String>[];
    String clean(String w) =>
        w.replaceAll(RegExp(r'[^\p{L}\p{N}_\u200c]', unicode: true), '');

    if (info != null) {
      for (final title in info.titles) {
        final parts = title
            .split(RegExp(r'\s+'))
            .map(clean)
            .where((w) => w.isNotEmpty)
            .toList();
        final joined = parts.join('_');
        if (joined.length >= 2 && joined.length <= 30) tags.add(joined);
      }
    }

    final words = topic
        .split(RegExp(r'\s+'))
        .map(clean)
        .where((w) => w.length >= 2)
        .toList();
    if (words.length > 1) tags.add(words.join('_'));
    tags.addAll(words);
    final generic = List<String>.of(_tags[lang]!)..shuffle(rnd);
    tags.addAll(generic);

    final count = _hashCount.round();
    final unique = <String>[];
    for (final t in tags) {
      if (!unique.contains(t)) unique.add(t);
    }
    final chosen = unique.take(count).map((t) => '#$t').join(' ');

    setState(() {
      _usedTitles = info?.titles ?? [];
      _caption = lines.join(_spaced ? '\n\n' : '\n');
      _hashtags = chosen;
    });
  }

  String get _fullText {
    if (_hashtags.isEmpty) return _caption;
    return '$_caption\n\n$_hashtags';
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    _snack(tr('کپی شد.', 'Copied.', 'تم النسخ.'));
  }

  Future<void> _saveDraft() async {
    if (_caption.isEmpty) return;
    setState(() {
      _drafts.insert(0, {
        'id': DateTime.now().microsecondsSinceEpoch.toString(),
        'text': _fullText,
      });
      if (_drafts.length > _maxDrafts) {
        _drafts = _drafts.sublist(0, _maxDrafts);
      }
    });
    await _saveDrafts();
    if (!mounted) return;
    _snack(tr('در پیش‌نویس‌ها ذخیره شد.', 'Saved to drafts.',
        'تم الحفظ في المسودات.'));
  }

  Future<void> _deleteDraft(String id) async {
    setState(() => _drafts.removeWhere((d) => d['id'] == id));
    await _saveDrafts();
  }

  String _goalLabel(String goal) {
    switch (goal) {
      case 'sell':
        return tr('فروش', 'Selling', 'البيع');
      case 'inform':
        return tr('اطلاع‌رسانی', 'Informing', 'الإعلام');
      default:
        return tr('تعامل', 'Engagement', 'التفاعل');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              tr('کپشن و هشتگ', 'Captions & hashtags', 'التسميات والوسوم'),
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              tr(
                'ربات اول درباره موضوع در ویکی‌پدیا تحقیق می‌کند و بعد کپشن را می‌سازد. این هنوز هوش مصنوعی کامل نیست؛ قبل از انتشار متن را بخوانید و ویرایش کنید.',
                'The robot first researches the topic on Wikipedia, then builds the caption. This is not a full AI yet; read and edit the text before publishing.',
                'يبحث الروبوت أولاً عن الموضوع في ويكيبيديا ثم يكتب التسمية. هذا ليس ذكاءً اصطناعياً كاملاً بعد؛ اقرأ النص وعدّله قبل النشر.',
              ),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _topic,
                      decoration: InputDecoration(
                        labelText: tr(
                          'موضوع پست (مثلاً: چرم)',
                          'Post topic (e.g. leather)',
                          'موضوع المنشور (مثلاً: جلد)',
                        ),
                        border: const OutlineInputBorder(),
                        errorText: _error,
                      ),
                      onSubmitted: (_) => _generate(),
                    ),
                    const SizedBox(height: 16),
                    Text(tr('هدف پست', 'Post goal', 'هدف المنشور'),
                        style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['engage', 'sell', 'inform']
                          .map(
                            (g) => ChoiceChip(
                              label: Text(_goalLabel(g)),
                              selected: _goal == g,
                              onSelected: (_) => setState(() => _goal = g),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      tr(
                        'تعداد خط‌های کپشن: ${_lines.round()}',
                        'Caption lines: ${_lines.round()}',
                        'عدد أسطر التسمية: ${_lines.round()}',
                      ),
                      style: theme.textTheme.titleSmall,
                    ),
                    Slider(
                      min: 1,
                      max: 12,
                      divisions: 11,
                      value: _lines,
                      label: _lines.round().toString(),
                      onChanged: (v) => setState(() => _lines = v),
                    ),
                    Text(
                      tr(
                        'تعداد هشتگ: ${_hashCount.round()}',
                        'Number of hashtags: ${_hashCount.round()}',
                        'عدد الوسوم: ${_hashCount.round()}',
                      ),
                      style: theme.textTheme.titleSmall,
                    ),
                    Slider(
                      min: 0,
                      max: 30,
                      divisions: 30,
                      value: _hashCount,
                      label: _hashCount.round().toString(),
                      onChanged: (v) => setState(() => _hashCount = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(tr(
                        'اول درباره موضوع تحقیق کن (نیاز به اینترنت)',
                        'Research the topic first (needs internet)',
                        'ابحث عن الموضوع أولاً (يحتاج إنترنت)',
                      )),
                      value: _researchOn,
                      onChanged: (v) => setState(() => _researchOn = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(tr('ایموجی', 'Emojis', 'الرموز التعبيرية')),
                      value: _emoji,
                      onChanged: (v) => setState(() => _emoji = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(tr(
                        'دعوت به اقدام در خط آخر',
                        'Call to action on the last line',
                        'دعوة لاتخاذ إجراء في السطر الأخير',
                      )),
                      value: _ctaOn,
                      onChanged: (v) => setState(() => _ctaOn = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(tr(
                        'فاصله خالی بین خط‌ها',
                        'Blank line between lines',
                        'سطر فارغ بين الأسطر',
                      )),
                      value: _spaced,
                      onChanged: (v) => setState(() => _spaced = v),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _busy ? null : _generate,
                        icon: _busy
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.auto_awesome),
                        label: Text(
                          _busy
                              ? tr('در حال تحقیق و نوشتن...',
                                  'Researching and writing...',
                                  'جارٍ البحث والكتابة...')
                              : tr('تحقیق و ساخت کپشن', 'Research & generate',
                                  'بحث وإنشاء التسمية'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_researchNote.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                color: Colors.orange.withValues(alpha: 0.15),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(_researchNote),
                ),
              ),
            ],
            if (_usedTitles.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('منبع تحقیق: ویکی‌پدیا',
                            'Research source: Wikipedia',
                            'مصدر البحث: ويكيبيديا'),
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(_usedTitles.join(' • ')),
                      const SizedBox(height: 6),
                      Text(
                        tr(
                          'جمله‌های ویکی‌پدیا با مجوز CC BY-SA منتشر شده‌اند. بهتر است آن‌ها را با زبان خودتان بازنویسی کنید.',
                          'Wikipedia sentences are published under CC BY-SA. It is better to rewrite them in your own words.',
                          'جمل ويكيبيديا منشورة برخصة CC BY-SA. من الأفضل إعادة صياغتها بكلماتك.',
                        ),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (_caption.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr('کپشن', 'Caption', 'التسمية'),
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      SelectableText(_caption),
                      if (_hashtags.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(tr('هشتگ‌ها', 'Hashtags', 'الوسوم'),
                            style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        SelectableText(_hashtags),
                      ],
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: () => _copy(_fullText),
                            icon: const Icon(Icons.copy),
                            label: Text(tr('کپی همه', 'Copy all', 'نسخ الكل')),
                          ),
                          OutlinedButton.icon(
                            onPressed: _saveDraft,
                            icon: const Icon(Icons.bookmark_add_outlined),
                            label: Text(tr('ذخیره در پیش‌نویس', 'Save draft',
                                'حفظ كمسودة')),
                          ),
                          OutlinedButton.icon(
                            onPressed: _busy ? null : _generate,
                            icon: const Icon(Icons.refresh),
                            label: Text(
                                tr('یک نسخه دیگر', 'Another one', 'نسخة أخرى')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Text(
              tr('پیش‌نویس‌ها (${_drafts.length})',
                  'Drafts (${_drafts.length})',
                  'المسودات (${_drafts.length})'),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (_drafts.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Text(tr(
                    'هنوز پیش‌نویسی ذخیره نکرده‌اید.',
                    'No drafts saved yet.',
                    'لا توجد مسودات محفوظة بعد.',
                  )),
                ),
              )
            else
              ..._drafts.map(
                (d) => Card(
                  child: ListTile(
                    title: Text(
                      d['text'] ?? '',
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.copy),
                          tooltip: tr('کپی', 'Copy', 'نسخ'),
                          onPressed: () => _copy(d['text'] ?? ''),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: tr('حذف', 'Delete', 'حذف'),
                          onPressed: () => _deleteDraft(d['id'] ?? ''),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

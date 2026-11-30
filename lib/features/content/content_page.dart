import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
        'A few short and useful tips about {t}',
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
        'نصائح قصيرة ومفيدة عن {t}',
        'قبل أي خطوة، اعرفوا هذا عن {t}.',
      ],
    },
  };

  static const Map<String, List<String>> _body = {
    'fa': [
      '{t} فقط یک انتخاب نیست، یک تجربه است.',
      'کیفیت و جزئیات برای ما در {t} از همه چیز مهم‌تر است.',
      'هر روز تلاش می‌کنیم {t} را برای شما بهتر کنیم.',
      'تفاوت را از همان اولین استفاده حس می‌کنید.',
      'ساده، کاربردی و متناسب با نیاز شما.',
      'ما به نظر و تجربه شما اهمیت می‌دهیم.',
      'اگر برایتان مفید بود، با دوستانتان هم به اشتراک بگذارید.',
      'کنار ما بمانید تا بیشتر از {t} بگوییم.',
    ],
    'en': [
      '{t} is not just a choice, it is an experience.',
      'Quality and details matter most to us in {t}.',
      'Every day we work to make {t} better for you.',
      'You will feel the difference from the very first use.',
      'Simple, practical and made for your needs.',
      'Your feedback and experience matter to us.',
      'If you liked it, share it with your friends.',
      'Stay with us for more about {t}.',
    ],
    'ar': [
      '{t} ليس مجرد خيار، بل تجربة.',
      'الجودة والتفاصيل في {t} أهم شيء عندنا.',
      'نعمل كل يوم لنجعل {t} أفضل لكم.',
      'ستشعرون بالفرق من أول استخدام.',
      'بسيط وعملي ومناسب لاحتياجاتكم.',
      'رأيكم وتجربتكم يهمّاننا.',
      'إذا أعجبكم، شاركوه مع أصدقائكم.',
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
      'موفقیت',
      'برند',
      'فروشگاه_اینترنتی',
      'ایده',
      'تخفیف',
      'کیفیت',
      'تبلیغات',
    ],
    'en': [
      'instagram',
      'marketing',
      'business',
      'content',
      'creative',
      'success',
      'brand',
      'onlineshop',
      'ideas',
      'sale',
      'quality',
      'socialmedia',
    ],
    'ar': [
      'انستغرام',
      'تسويق',
      'أعمال',
      'محتوى',
      'إبداع',
      'نجاح',
      'علامة_تجارية',
      'تجارة_إلكترونية',
      'أفكار',
      'عروض',
      'جودة',
      'تطوير_الذات',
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

  String _caption = '';
  String _hashtags = '';
  String? _error;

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

  void _generate() {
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

    final rnd = Random();
    final lang = _langKey;
    final n = _lines.round();

    String fill(String s) => s.replaceAll('{t}', topic);

    final hooks = List<String>.of(_hooks[lang]![_goal]!)..shuffle(rnd);
    final ctas = List<String>.of(_cta[lang]![_goal]!)..shuffle(rnd);

    final lines = <String>[fill(hooks.first)];
    final withCta = _ctaOn && n >= 2;
    final middle = n - 1 - (withCta ? 1 : 0);

    var pool = <String>[];
    for (var i = 0; i < middle; i++) {
      if (pool.isEmpty) {
        pool = List<String>.of(_body[lang]!)..shuffle(rnd);
      }
      lines.add(fill(pool.removeLast()));
    }
    if (withCta) lines.add(ctas.first);

    if (_emoji) {
      final emojis = List<String>.of(_emojis)..shuffle(rnd);
      for (var i = 0; i < lines.length; i++) {
        lines[i] = '${lines[i]} ${emojis[i % emojis.length]}';
      }
    }

    final tags = <String>[];
    final words = topic
        .split(RegExp(r'\s+'))
        .map((w) =>
            w.replaceAll(RegExp(r'[^\p{L}\p{N}_\u200c]', unicode: true), ''))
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
      _error = null;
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
                'این بخش با قالب‌های آماده کار می‌کند و هوش مصنوعی نیست. می‌توانید خروجی را ویرایش کنید.',
                'This section uses ready-made templates and is not AI. You can edit the output.',
                'يعمل هذا القسم بقوالب جاهزة وليس ذكاءً اصطناعياً. يمكنك تعديل الناتج.',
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
                          'موضوع پست (مثلاً: کیف چرمی دست‌دوز)',
                          'Post topic (e.g. handmade leather bag)',
                          'موضوع المنشور (مثلاً: حقيبة جلدية)',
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
                        onPressed: _generate,
                        icon: const Icon(Icons.auto_awesome),
                        label: Text(tr('ساخت کپشن', 'Generate caption',
                            'إنشاء التسمية')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
                            onPressed: _generate,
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

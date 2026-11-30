import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_theme.dart';

class _Draft {
  final String id;
  final String text;

  const _Draft({required this.id, required this.text});

  Map<String, dynamic> toJson() => {'id': id, 'text': text};

  static _Draft? fromJson(dynamic data) {
    if (data is Map && data['id'] is String && data['text'] is String) {
      return _Draft(
        id: data['id'] as String,
        text: data['text'] as String,
      );
    }
    return null;
  }
}

class ContentPage extends StatefulWidget {
  final String lang;

  const ContentPage({super.key, required this.lang});

  @override
  State<ContentPage> createState() => _ContentPageState();
}

class _ContentPageState extends State<ContentPage> {
  static const String _draftsKey = 'sen_insta_drafts';
  static const int _maxDrafts = 100;

  static const Map<String, String> _emojis = {
    'engage': '💬',
    'sell': '🛍️',
    'inform': '💡',
  };

  static const Map<String, List<String>> _baseTags = {
    'fa': ['#اینستاگرام', '#محتوا', '#کسب_و_کار', '#ایده'],
    'en': ['#instagram', '#content', '#business', '#ideas'],
    'ar': ['#انستغرام', '#محتوى', '#أعمال', '#أفكار'],
  };

  static const Map<String, Map<String, List<String>>> _templates = {
    'fa': {
      'engage': [
        'درباره «{t}» نظر شما چیست؟ تجربه‌تان را در کامنت‌ها برای ما بنویسید.',
        'اگر بتوانید یک چیز را درباره «{t}» تغییر دهید، آن چیست؟ منتظر نظر شما هستیم.',
        '«{t}» را برای دوستی بفرستید که حتماً به آن علاقه دارد و نظرتان را بنویسید.',
      ],
      'sell': [
        'معرفی «{t}»؛ برای اطلاعات بیشتر و سفارش، همین حالا پیام بدهید.',
        'به دنبال «{t}» هستید؟ ما کمکتان می‌کنیم بهترین انتخاب را داشته باشید. در دایرکت پیام بدهید.',
        'درباره «{t}» سؤال دارید؟ در دایرکت پیام بدهید تا راهنمایی‌تان کنیم.',
      ],
      'inform': [
        'چند نکته مهم درباره «{t}» که باید بدانید. پست را ذخیره کنید تا بعداً به آن برگردید.',
        'همه چیز درباره «{t}» در یک نگاه. اگر مفید بود برای دیگران بفرستید.',
        'آیا این نکته را درباره «{t}» می‌دانستید؟ در ادامه بخوانید.',
      ],
    },
    'en': {
      'engage': [
        'What do you think about {t}? Share your experience in the comments.',
        'If you could change one thing about {t}, what would it be? We would love to hear from you.',
        'Send {t} to a friend who needs to see this and tell us what you think.',
      ],
      'sell': [
        'Introducing {t}. Send us a message for details and orders.',
        'Looking for {t}? We can help you pick the right option. Message us in DM.',
        'Have a question about {t}? Send us a DM and we will guide you.',
      ],
      'inform': [
        'Key things you should know about {t}. Save this post to come back to it later.',
        'Everything about {t} at a glance. Share it if you found it useful.',
        'Did you know this about {t}? Keep reading.',
      ],
    },
    'ar': {
      'engage': [
        'ما رأيك في «{t}»؟ شاركنا تجربتك في التعليقات.',
        'لو استطعت تغيير شيء واحد في «{t}»، فماذا سيكون؟ ننتظر رأيك.',
        'أرسل «{t}» إلى صديق يهمه الأمر واكتب لنا رأيك.',
      ],
      'sell': [
        'نقدم لكم «{t}». لمزيد من المعلومات والطلب راسلونا الآن.',
        'هل تبحث عن «{t}»؟ سنساعدك على اختيار الأنسب. راسلنا على الخاص.',
        'لديك سؤال عن «{t}»؟ راسلنا على الخاص وسنرشدك.',
      ],
      'inform': [
        'أهم النقاط التي يجب أن تعرفها عن «{t}». احفظ المنشور لتعود إليه لاحقاً.',
        'كل ما تريد معرفته عن «{t}» في لمحة. إذا أفادك شاركه مع الآخرين.',
        'هل كنت تعرف هذه المعلومة عن «{t}»؟ تابع القراءة.',
      ],
    },
  };

  final TextEditingController _topicController = TextEditingController();

  String _goal = 'engage';
  bool _useEmoji = true;
  bool _loading = true;
  List<String> _suggestions = [];
  List<_Draft> _drafts = [];

  String tr(String fa, String en, String ar) {
    if (widget.lang == 'en') return en;
    if (widget.lang == 'ar') return ar;
    return fa;
  }

  @override
  void initState() {
    super.initState();
    _loadDrafts();
  }

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _loadDrafts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_draftsKey) ?? <String>[];
      final loaded = <_Draft>[];
      for (final item in raw) {
        try {
          final draft = _Draft.fromJson(jsonDecode(item));
          if (draft != null) loaded.add(draft);
        } catch (_) {
          // آیتم خراب نادیده گرفته می‌شود.
        }
      }
      _drafts = loaded;
    } catch (_) {
      // در صورت خطا، لیست خالی می‌ماند.
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<bool> _persistDrafts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _draftsKey,
        _drafts.map((d) => jsonEncode(d.toJson())).toList(),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  List<String> _buildHashtags(String topic) {
    final cleaned = topic.replaceAll(
      RegExp(r'[^\p{L}\p{N}\s]', unicode: true),
      ' ',
    );
    final words = cleaned
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 2)
        .toList();

    final tags = <String>[];
    for (final word in words) {
      final tag = '#$word';
      if (!tags.contains(tag)) tags.add(tag);
      if (tags.length >= 5) break;
    }

    final base = _baseTags[widget.lang] ?? _baseTags['en']!;
    for (final tag in base) {
      if (tags.length >= 10) break;
      if (!tags.contains(tag)) tags.add(tag);
    }
    return tags;
  }

  void _generate() {
    final topic = _topicController.text.trim();
    if (topic.isEmpty) {
      _snack(
        tr(
          'ابتدا موضوع پست را بنویسید.',
          'Please enter the post topic first.',
          'اكتب موضوع المنشور أولاً.',
        ),
      );
      return;
    }

    final byLang = _templates[widget.lang] ?? _templates['en']!;
    final templates = byLang[_goal] ?? byLang['engage']!;
    final hashtags = _buildHashtags(topic).join(' ');

    setState(() {
      _suggestions = templates.map((template) {
        var body = template.replaceAll('{t}', topic);
        if (_useEmoji) {
          body = '${_emojis[_goal]} $body';
        }
        return '$body\n\n$hashtags';
      }).toList();
    });
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    _snack(tr('کپی شد.', 'Copied.', 'تم النسخ.'));
  }

  Future<void> _saveDraft(String text) async {
    final draft = _Draft(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: text,
    );
    setState(() {
      _drafts.insert(0, draft);
      if (_drafts.length > _maxDrafts) {
        _drafts = _drafts.sublist(0, _maxDrafts);
      }
    });
    final ok = await _persistDrafts();
    if (!mounted) return;
    _snack(
      ok
          ? tr(
              'در پیش‌نویس‌ها ذخیره شد.',
              'Saved to drafts.',
              'تم الحفظ في المسودات.',
            )
          : tr(
              'ذخیره انجام نشد. دوباره تلاش کنید.',
              'Could not save. Please try again.',
              'تعذر الحفظ. حاول مرة أخرى.',
            ),
    );
  }

  Future<void> _deleteDraft(String id) async {
    setState(() {
      _drafts.removeWhere((d) => d.id == id);
    });
    final ok = await _persistDrafts();
    if (!mounted) return;
    _snack(
      ok
          ? tr('پیش‌نویس حذف شد.', 'Draft deleted.', 'تم حذف المسودة.')
          : tr(
              'حذف ذخیره نشد. دوباره تلاش کنید.',
              'Could not save the deletion. Please try again.',
              'تعذر حفظ الحذف. حاول مرة أخرى.',
            ),
    );
  }

  Widget _suggestionCard(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                text,
                style: const TextStyle(height: 1.7, fontSize: 14),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: () => _copy(text),
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: Text(tr('کپی', 'Copy', 'نسخ')),
                  ),
                  TextButton.icon(
                    onPressed: () => _saveDraft(text),
                    icon: const Icon(Icons.bookmark_add_rounded, size: 18),
                    label: Text(
                      tr('ذخیره پیش‌نویس', 'Save draft', 'حفظ كمسودة'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _draftCard(_Draft draft) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                draft.text,
                style: const TextStyle(height: 1.7, fontSize: 14),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: () => _copy(draft.text),
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: Text(tr('کپی', 'Copy', 'نسخ')),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                    onPressed: () => _deleteDraft(draft.id),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text(tr('حذف', 'Delete', 'حذف')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Text(
          tr(
            'مدیریت محتوا',
            'Content management',
            'إدارة المحتوى',
          ),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          tr(
            'موضوع پست را بنویس تا کپشن و هشتگ پیشنهاد بدهم.',
            'Enter a post topic to get caption and hashtag suggestions.',
            'اكتب موضوع المنشور لاقتراح تعليق وهاشتاغات.',
          ),
          style: TextStyle(color: theme.hintColor, height: 1.6),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _topicController,
                  maxLength: 80,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _generate(),
                  decoration: InputDecoration(
                    labelText: tr(
                      'موضوع پست',
                      'Post topic',
                      'موضوع المنشور',
                    ),
                    hintText: tr(
                      'مثلاً: قهوه تازه دم‌شده',
                      'Example: freshly brewed coffee',
                      'مثال: قهوة طازجة',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  tr('هدف پست', 'Post goal', 'هدف المنشور'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment<String>(
                      value: 'engage',
                      label: Text(tr('تعامل', 'Engage', 'تفاعل')),
                    ),
                    ButtonSegment<String>(
                      value: 'sell',
                      label: Text(tr('فروش', 'Sell', 'بيع')),
                    ),
                    ButtonSegment<String>(
                      value: 'inform',
                      label: Text(
                        tr('اطلاع‌رسانی', 'Inform', 'معلومات'),
                      ),
                    ),
                  ],
                  selected: {_goal},
                  onSelectionChanged: (selection) {
                    setState(() => _goal = selection.first);
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    tr(
                      'افزودن ایموجی',
                      'Add emoji',
                      'إضافة رموز تعبيرية',
                    ),
                  ),
                  value: _useEmoji,
                  onChanged: (value) {
                    setState(() => _useEmoji = value);
                  },
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _generate,
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: Text(
                    tr(
                      'تولید کپشن و هشتگ',
                      'Generate captions and hashtags',
                      'إنشاء تعليقات وهاشتاغات',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: Colors.orange,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    tr(
                      'این بخش با قالب‌های آماده و بدون اینترنت کار می‌کند و هوش مصنوعی نیست. پیش از انتشار، متن را بخوان و ویرایش کن. انتشار خودکار هنوز وجود ندارد؛ متن را کپی کن و در اینستاگرام بگذار.',
                      'This section uses ready-made templates offline and is not AI. Review and edit the text before publishing. Automatic publishing is not available yet; copy the text and paste it into Instagram.',
                      'يعمل هذا القسم بقوالب جاهزة دون إنترنت وليس ذكاءً اصطناعياً. راجع النص وعدّله قبل النشر. النشر التلقائي غير متوفر بعد؛ انسخ النص والصقه في إنستغرام.',
                    ),
                    style: const TextStyle(fontSize: 12, height: 1.6),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_suggestions.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text(
            tr('پیشنهادها', 'Suggestions', 'الاقتراحات'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          for (final suggestion in _suggestions) _suggestionCard(suggestion),
        ],
        const SizedBox(height: 22),
        Row(
          children: [
            const Icon(
              Icons.bookmarks_rounded,
              color: AppTheme.purple,
            ),
            const SizedBox(width: 8),
            Text(
              '${tr('پیش‌نویس‌ها', 'Drafts', 'المسودات')} (${_drafts.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          )
        else if (_drafts.isEmpty)
          Text(
            tr(
              'هنوز پیش‌نویسی ذخیره نشده است.',
              'No drafts saved yet.',
              'لا توجد مسودات محفوظة بعد.',
            ),
            style: TextStyle(color: theme.hintColor),
          )
        else
          for (final draft in _drafts) _draftCard(draft),
        const SizedBox(height: 12),
      ],
    );
  }
}

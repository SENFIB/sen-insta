import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:shared_preferences/shared_preferences.dart';

class AutomationPage extends StatefulWidget {

  final String lang;

  const AutomationPage({super.key, required this.lang});

  @override

  State<AutomationPage> createState() => _AutomationPageState();

}

class _Rule {

  final String id;

  final String keywords;

  final String reply;

  final String channel; // comment, dm, both

  final bool enabled;

  const _Rule({

    required this.id,

    required this.keywords,

    required this.reply,

    required this.channel,

    required this.enabled,

  });

  _Rule copyWith({bool? enabled}) {

    return _Rule(

      id: id,

      keywords: keywords,

      reply: reply,

      channel: channel,

      enabled: enabled ?? this.enabled,

    );

  }

  Map<String, dynamic> toJson() => {

        'id': id,

        'keywords': keywords,

        'reply': reply,

        'channel': channel,

        'enabled': enabled,

      };

  factory _Rule.fromJson(Map<String, dynamic> json) {

    return _Rule(

      id: (json['id'] ?? '').toString(),

      keywords: (json['keywords'] ?? '').toString(),

      reply: (json['reply'] ?? '').toString(),

      channel: (json['channel'] ?? 'both').toString(),

      enabled: json['enabled'] != false,

    );

  }

}

class _AutomationPageState extends State<AutomationPage> {

  static const String _enabledKey = 'sen_insta_automation_enabled';

  static const String _rulesKey = 'sen_insta_automation_rules';

  static const String _limitKey = 'sen_insta_automation_hourly_limit';

  static const int _maxRules = 100;

  bool _loading = true;

  bool _enabled = false;

  double _limit = 20;

  List<_Rule> _rules = [];

  final TextEditingController _testController = TextEditingController();

  String? _testResult;

  bool _testMatched = false;

  String tr(String fa, String en, String ar) {

    if (widget.lang == 'en') return en;

    if (widget.lang == 'ar') return ar;

    return fa;

  }

  @override

  void initState() {

    super.initState();

    _load();

  }

  @override

  void dispose() {

    _testController.dispose();

    super.dispose();

  }

  Future<void> _load() async {

    final prefs = await SharedPreferences.getInstance();

    final raw = prefs.getString(_rulesKey);

    List<_Rule> rules = [];

    if (raw != null && raw.isNotEmpty) {

      try {

        final decoded = jsonDecode(raw);

        if (decoded is List) {

          rules = decoded

              .whereType<Map>()

              .map((e) => _Rule.fromJson(Map<String, dynamic>.from(e)))

              .toList();

        }

      } catch (_) {

        rules = [];

      }

    }

    if (!mounted) return;

    setState(() {

      _enabled = prefs.getBool(_enabledKey) ?? false;

      _limit = (prefs.getInt(_limitKey) ?? 20).toDouble();

      _rules = rules;

      _loading = false;

    });

  }

  Future<void> _saveRules() async {

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(

      _rulesKey,

      jsonEncode(_rules.map((e) => e.toJson()).toList()),

    );

  }

  Future<void> _saveEnabled(bool value) async {

    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_enabledKey, value);

  }

  Future<void> _saveLimit(int value) async {

    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_limitKey, value);

  }

  String _normalize(String input) {

    return input

        .toLowerCase()

        .replaceAll('ي', 'ی')

        .replaceAll('ك', 'ک')

        .trim();

  }

  void _runTest() {

    final text = _normalize(_testController.text);

    if (text.isEmpty) {

      setState(() {

        _testResult = tr(

          'اول یک کامنت یا پیام نمونه بنویسید.',

          'Write a sample comment or message first.',

          'اكتب تعليقاً أو رسالة تجريبية أولاً.',

        );

        _testMatched = false;

      });

      return;

    }

    for (final rule in _rules) {

      if (!rule.enabled) continue;

      final words = rule.keywords

          .split(RegExp(r'[,،]'))

          .map(_normalize)

          .where((w) => w.isNotEmpty);

      for (final w in words) {

        if (text.contains(w)) {

          setState(() {

            _testResult = rule.reply;

            _testMatched = true;

          });

          return;

        }

      }

    }

    setState(() {

      _testResult = tr(

        'هیچ قانونی با این متن جور نشد. ربات پاسخی نمی‌دهد.',

        'No rule matches this text. The robot will not reply.',

        'لا توجد قاعدة تطابق هذا النص. لن يرد الروبوت.',

      );

      _testMatched = false;

    });

  }

  Future<void> _addRule() async {

    if (_rules.length >= _maxRules) {

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(

          content: Text(tr(

            'حداکثر ۱۰۰ قانون مجاز است.',

            'Maximum 100 rules allowed.',

            'الحد الأقصى 100 قاعدة.',

          )),

        ),

      );

      return;

    }

    final result = await showDialog<_Rule>(

      context: context,

      builder: (_) => _RuleDialog(lang: widget.lang),

    );

    if (result == null) return;

    setState(() => _rules.insert(0, result));

    await _saveRules();

  }

  Future<void> _deleteRule(_Rule rule) async {

    setState(() => _rules.removeWhere((e) => e.id == rule.id));

    await _saveRules();

  }

  Future<void> _toggleRule(_Rule rule, bool value) async {

    setState(() {

      final i = _rules.indexWhere((e) => e.id == rule.id);

      if (i != -1) _rules[i] = rule.copyWith(enabled: value);

    });

    await _saveRules();

  }

  String _channelLabel(String channel) {

    switch (channel) {

      case 'comment':

        return tr('کامنت', 'Comments', 'التعليقات');

      case 'dm':

        return tr('دایرکت', 'Direct messages', 'الرسائل الخاصة');

      default:

        return tr('کامنت و دایرکت', 'Comments & DMs', 'التعليقات والرسائل');

    }

  }

  @override

  Widget build(BuildContext context) {

    final scheme = Theme.of(context).colorScheme;

    if (_loading) {

      return const Center(child: CircularProgressIndicator());

    }

    return Align(

      alignment: Alignment.topCenter,

      child: ConstrainedBox(

        constraints: const BoxConstraints(maxWidth: 900),

        child: ListView(

          padding: const EdgeInsets.all(20),

          children: [

            Text(

              tr('ربات خودکار', 'Automation robot', 'الروبوت الآلي'),

              style: Theme.of(context).textTheme.headlineSmall,

            ),

            const SizedBox(height: 12),

            Card(

              color: Colors.orange.withValues(alpha: 0.15),

              child: Padding(

                padding: const EdgeInsets.all(16),

                child: Row(

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    const Icon(Icons.info_outline, color: Colors.orange),

                    const SizedBox(width: 12),

                    Expanded(

                      child: Text(tr(

                        'وضعیت: اینستاگرام هنوز وصل نیست. قانون‌هایی که اینجا می‌سازید ذخیره می‌شوند و بعد از اتصال رسمی به اینستاگرام (Meta API) به‌صورت خودکار اجرا خواهند شد. تا آن موقع ربات هیچ کاری روی اینستاگرام شما انجام نمی‌دهد. می‌توانید قانون‌ها را با بخش «تست ربات» امتحان کنید.',

                        'Status: Instagram is not connected yet. Rules you create here are saved and will run automatically after the official Instagram (Meta API) connection. Until then the robot does nothing on your Instagram. You can try the rules with the "Test robot" section.',

                        'الحالة: إنستغرام غير متصل بعد. القواعد التي تنشئها هنا تُحفظ وستعمل تلقائياً بعد الربط الرسمي مع إنستغرام (Meta API). حتى ذلك الحين لا يقوم الروبوت بأي إجراء على حسابك. يمكنك تجربة القواعد من قسم «اختبار الروبوت».',

                      )),

                    ),

                  ],

                ),

              ),

            ),

            const SizedBox(height: 12),

            Card(

              child: SwitchListTile(

                title: Text(tr('ربات روشن باشد', 'Robot enabled',

                    'تشغيل الروبوت')),

                subtitle: Text(tr(

                  'بعد از اتصال به اینستاگرام، فقط وقتی روشن باشد کار می‌کند.',

                  'After connecting to Instagram, it works only when enabled.',

                  'بعد الربط مع إنستغرام يعمل فقط عند تفعيله.',

                )),

                value: _enabled,

                onChanged: (v) async {

                  setState(() => _enabled = v);

                  await _saveEnabled(v);

                },

              ),

            ),

            const SizedBox(height: 12),

            Card(

              child: Padding(

                padding: const EdgeInsets.all(16),

                child: Column(

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    Text(

                      tr(

                        'سقف پاسخ در ساعت: ${_limit.round()}',

                        'Reply limit per hour: ${_limit.round()}',

                        'حد الردود في الساعة: ${_limit.round()}',

                      ),

                      style: Theme.of(context).textTheme.titleMedium,

                    ),

                    Slider(

                      min: 1,

                      max: 60,

                      divisions: 59,

                      value: _limit,

                      label: _limit.round().toString(),

                      onChanged: (v) => setState(() => _limit = v),

                      onChangeEnd: (v) => _saveLimit(v.round()),

                    ),

                    Text(

                      tr(

                        'عدد کم‌تر یعنی امن‌تر. ارسال پیام زیاد و پشت‌سرهم ممکن است باعث محدود شدن حساب شود.',

                        'Lower is safer. Sending many messages in a row can get your account restricted.',

                        'الرقم الأقل أكثر أماناً. إرسال رسائل كثيرة متتالية قد يؤدي إلى تقييد الحساب.',

                      ),

                      style: Theme.of(context).textTheme.bodySmall,

                    ),

                  ],

                ),

              ),

            ),

            const SizedBox(height: 12),

            Card(

              child: Padding(

                padding: const EdgeInsets.all(16),

                child: Column(

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    Text(

                      tr('تست ربات', 'Test robot', 'اختبار الروبوت'),

                      style: Theme.of(context).textTheme.titleMedium,

                    ),

                    const SizedBox(height: 8),

                    TextField(

                      controller: _testController,

                      decoration: InputDecoration(

                        labelText: tr(

                          'یک کامنت یا پیام نمونه بنویسید',

                          'Write a sample comment or message',

                          'اكتب تعليقاً أو رسالة تجريبية',

                        ),

                        border: const OutlineInputBorder(),

                      ),

                      onSubmitted: (_) => _runTest(),

                    ),

                    const SizedBox(height: 8),

                    FilledButton.icon(

                      onPressed: _runTest,

                      icon: const Icon(Icons.smart_toy_outlined),

                      label: Text(tr('ربات چه جوابی می‌دهد؟',

                          'What would the robot reply?',

                          'ماذا سيرد الروبوت؟')),

                    ),

                    if (_testResult != null) ...[

                      const SizedBox(height: 12),

                      Container(

                        width: double.infinity,

                        padding: const EdgeInsets.all(12),

                        decoration: BoxDecoration(

                          color: (_testMatched ? Colors.green : scheme.outline)

                              .withValues(alpha: 0.15),

                          borderRadius: BorderRadius.circular(12),

                        ),

                        child: SelectableText(_testResult!),

                      ),

                    ],

                  ],

                ),

              ),

            ),

            const SizedBox(height: 20),

            Row(

              children: [

                Expanded(

                  child: Text(

                    tr('قانون‌های پاسخ خودکار', 'Auto-reply rules',

                        'قواعد الرد التلقائي'),

                    style: Theme.of(context).textTheme.titleLarge,

                  ),

                ),

                FilledButton.icon(

                  onPressed: _addRule,

                  icon: const Icon(Icons.add),

                  label: Text(tr('قانون جدید', 'New rule', 'قاعدة جديدة')),

                ),

              ],

            ),

            const SizedBox(height: 8),

            if (_rules.isEmpty)

              Padding(

                padding: const EdgeInsets.all(24),

                child: Center(

                  child: Text(

                    tr(

                      'هنوز قانونی نساخته‌اید. مثال: کلمه «قیمت» ← «سلام! قیمت‌ها را در دایرکت می‌فرستم.»',

                      'No rules yet. Example: word "price" → "Hi! I will send prices in DM."',

                      'لا توجد قواعد بعد. مثال: كلمة «السعر» ← «مرحباً! سأرسل الأسعار في الخاص.»',

                    ),

                    textAlign: TextAlign.center,

                  ),

                ),

              )

            else

              ..._rules.map(

                (rule) => Card(

                  child: ListTile(

                    title: Text(rule.keywords),

                    subtitle: Padding(

                      padding: const EdgeInsets.only(top: 4),

                      child: Text(

                        '${_channelLabel(rule.channel)}\n${rule.reply}',

                      ),

                    ),

                    isThreeLine: true,

                    leading: Switch(

                      value: rule.enabled,

                      onChanged: (v) => _toggleRule(rule, v),

                    ),

                    trailing: IconButton(

                      icon: const Icon(Icons.delete_outline),

                      tooltip: tr('حذف', 'Delete', 'حذف'),

                      onPressed: () => _deleteRule(rule),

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

class _RuleDialog extends StatefulWidget {

  final String lang;

  const _RuleDialog({required this.lang});

  @override

  State<_RuleDialog> createState() => _RuleDialogState();

}

class _RuleDialogState extends State<_RuleDialog> {

  final TextEditingController _keywords = TextEditingController();

  final TextEditingController _reply = TextEditingController();

  String _channel = 'both';

  String? _error;

  String tr(String fa, String en, String ar) {

    if (widget.lang == 'en') return en;

    if (widget.lang == 'ar') return ar;

    return fa;

  }

  @override

  void dispose() {

    _keywords.dispose();

    _reply.dispose();

    super.dispose();

  }

  void _submit() {

    final k = _keywords.text.trim();

    final r = _reply.text.trim();

    if (k.isEmpty || r.isEmpty) {

      setState(() {

        _error = tr(

          'کلمه کلیدی و متن پاسخ را بنویسید.',

          'Enter keywords and the reply text.',

          'اكتب الكلمات المفتاحية ونص الرد.',

        );

      });

      return;

    }

    Navigator.of(context).pop(

      _Rule(

        id: DateTime.now().microsecondsSinceEpoch.toString(),

        keywords: k,

        reply: r,

        channel: _channel,

        enabled: true,

      ),

    );

  }

  @override

  Widget build(BuildContext context) {

    return AlertDialog(

      title: Text(tr('قانون جدید', 'New rule', 'قاعدة جديدة')),

      content: SizedBox(

        width: 420,

        child: SingleChildScrollView(

          child: Column(

            mainAxisSize: MainAxisSize.min,

            children: [

              TextField(

                controller: _keywords,

                decoration: InputDecoration(

                  labelText: tr(

                    'کلمه‌های کلیدی (با ویرگول جدا کنید)',

                    'Keywords (separate with commas)',

                    'الكلمات المفتاحية (افصل بينها بفاصلة)',

                  ),

                  border: const OutlineInputBorder(),

                ),

              ),

              const SizedBox(height: 12),

              TextField(

                controller: _reply,

                maxLines: 4,

                decoration: InputDecoration(

                  labelText: tr('متن پاسخ', 'Reply text', 'نص الرد'),

                  border: const OutlineInputBorder(),

                ),

              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<String>(

                initialValue: _channel,

                decoration: InputDecoration(

                  labelText: tr('کجا اجرا شود؟', 'Where to apply?',

                      'أين يُطبق؟'),

                  border: const OutlineInputBorder(),

                ),

                items: [

                  DropdownMenuItem(

                    value: 'both',

                    child: Text(tr('کامنت و دایرکت', 'Comments & DMs',

                        'التعليقات والرسائل')),

                  ),

                  DropdownMenuItem(

                    value: 'comment',

                    child: Text(tr('فقط کامنت', 'Comments only',

                        'التعليقات فقط')),

                  ),

                  DropdownMenuItem(

                    value: 'dm',

                    child: Text(tr('فقط دایرکت', 'DMs only',

                        'الرسائل الخاصة فقط')),

                  ),

                ],

                onChanged: (v) {

                  if (v != null) setState(() => _channel = v);

                },

              ),

              if (_error != null) ...[

                const SizedBox(height: 8),

                Text(

                  _error!,

                  style: TextStyle(color: Theme.of(context).colorScheme.error),

                ),

              ],

            ],

          ),

        ),

      ),

      actions: [

        TextButton(

          onPressed: () => Navigator.of(context).pop(),

          child: Text(tr('انصراف', 'Cancel', 'إلغاء')),

        ),

        FilledButton(

          onPressed: _submit,

          child: Text(tr('ذخیره', 'Save', 'حفظ')),

        ),

      ],

    );

  }

}

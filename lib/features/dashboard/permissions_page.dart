import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Activity {
  final String key;
  final String fa;
  final String en;
  final String ar;
  final IconData icon;
  final bool connected;

  const _Activity({
    required this.key,
    required this.fa,
    required this.en,
    required this.ar,
    required this.icon,
    required this.connected,
  });
}

class PermissionsPage extends StatefulWidget {
  final String lang;

  const PermissionsPage({
    super.key,
    required this.lang,
  });

  @override
  State<PermissionsPage> createState() => _PermissionsPageState();
}

class _PermissionsPageState extends State<PermissionsPage> {
  static const String _modeKey = 'sen_insta_publish_level';
  static const List<String> _modes = [
    'automatic',
    'semiAutomatic',
    'assistant',
  ];

  static const List<_Activity> _items = [
    _Activity(
      key: 'content',
      fa: 'تولید محتوا و کپشن',
      en: 'Content and captions',
      ar: 'إنشاء المحتوى والتسميات',
      icon: Icons.edit_note_rounded,
      connected: true,
    ),
    _Activity(
      key: 'publishing',
      fa: 'انتشار پست و استوری',
      en: 'Posts and stories publishing',
      ar: 'نشر المنشورات والقصص',
      icon: Icons.publish_rounded,
      connected: false,
    ),
    _Activity(
      key: 'messages',
      fa: 'پاسخ‌گویی به دایرکت',
      en: 'Direct message replies',
      ar: 'الرد على الرسائل',
      icon: Icons.message_rounded,
      connected: false,
    ),
    _Activity(
      key: 'comments',
      fa: 'پاسخ‌گویی به کامنت‌ها',
      en: 'Comment replies',
      ar: 'الرد على التعليقات',
      icon: Icons.comment_rounded,
      connected: false,
    ),
    _Activity(
      key: 'analytics',
      fa: 'تحلیل و گزارش‌گیری',
      en: 'Analytics and reports',
      ar: 'التحليلات والتقارير',
      icon: Icons.analytics_rounded,
      connected: false,
    ),
    _Activity(
      key: 'automation',
      fa: 'اتوماسیون فعالیت‌ها',
      en: 'Activity automation',
      ar: 'أتمتة الأنشطة',
      icon: Icons.auto_mode_rounded,
      connected: false,
    ),
    _Activity(
      key: 'products',
      fa: 'مدیریت محصولات و اطلاعات',
      en: 'Products and business information',
      ar: 'إدارة المنتجات ومعلومات النشاط',
      icon: Icons.inventory_2_rounded,
      connected: true,
    ),
  ];

  String _globalMode = 'assistant';
  final Map<String, String> _overrides = {};
  bool _loading = true;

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

  String? _normalize(String? value) {
    if (value == null) return null;
    if (_modes.contains(value)) return value;
    if (value == 'advisor') return 'assistant';
    return null;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _globalMode = _normalize(prefs.getString(_modeKey)) ?? 'assistant';
      for (final item in _items) {
        final saved = _normalize(
          prefs.getString('sen_insta_permission_${item.key}'),
        );
        if (saved != null) _overrides[item.key] = saved;
      }
    } catch (_) {
      // در صورت خطا، امن‌ترین حالت (فقط دستیار) می‌ماند.
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  String _effective(String key) => _overrides[key] ?? _globalMode;

  Future<void> _setGlobal(String mode) async {
    if (mode == _globalMode) return;
    final previous = _globalMode;
    setState(() => _globalMode = mode);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_modeKey, mode);
      if (!mounted) return;
      _snack(tr('حالت ربات ذخیره شد.', 'Robot mode saved.',
          'تم حفظ وضع الروبوت.'));
    } catch (_) {
      if (!mounted) return;
      setState(() => _globalMode = previous);
      _snack(tr('ذخیره انجام نشد. دوباره تلاش کنید.',
          'Could not save. Please try again.', 'تعذر الحفظ. حاول مرة أخرى.'));
    }
  }

  Future<void> _setOverride(String key, String mode) async {
    final hadOverride = _overrides.containsKey(key);
    final previous = _overrides[key];
    setState(() => _overrides[key] = mode);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('sen_insta_permission_$key', mode);
      if (!mounted) return;
      _snack(tr('سطح اختیار ذخیره شد.', 'Permission level saved.',
          'تم حفظ مستوى الصلاحية.'));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (hadOverride && previous != null) {
          _overrides[key] = previous;
        } else {
          _overrides.remove(key);
        }
      });
      _snack(tr('ذخیره انجام نشد. دوباره تلاش کنید.',
          'Could not save. Please try again.', 'تعذر الحفظ. حاول مرة أخرى.'));
    }
  }

  Future<void> _clearOverride(String key) async {
    final previous = _overrides[key];
    setState(() => _overrides.remove(key));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('sen_insta_permission_$key');
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (previous != null) _overrides[key] = previous;
      });
      _snack(tr('ذخیره انجام نشد. دوباره تلاش کنید.',
          'Could not save. Please try again.', 'تعذر الحفظ. حاول مرة أخرى.'));
    }
  }

  String _modeName(String mode) {
    switch (mode) {
      case 'automatic':
        return tr('کاملاً خودکار', 'Fully automatic', 'تلقائي بالكامل');
      case 'semiAutomatic':
        return tr('نیمه‌خودکار', 'Semi-automatic', 'شبه تلقائي');
      default:
        return tr('فقط دستیار', 'Assistant only', 'مساعد فقط');
    }
  }

  String _modeDescription(String mode) {
    switch (mode) {
      case 'automatic':
        return tr(
          'ربات طبق قوانین شما خودش کار می‌کند و برای هر کار از شما نمی‌پرسد.',
          'The robot works by itself under your rules without asking for each task.',
          'يعمل الروبوت بنفسه وفق قواعدك دون أن يسألك عن كل مهمة.',
        );
      case 'semiAutomatic':
        return tr(
          'ربات آماده می‌کند و قبل از هر انتشار یا اقدام حساس از شما تأیید می‌گیرد.',
          'The robot prepares work and asks for your approval before each publish or sensitive action.',
          'يجهز الروبوت العمل ويطلب موافقتك قبل كل نشر أو إجراء حساس.',
        );
      default:
        return tr(
          'فقط محتوا می‌سازد؛ انتشار و بقیه کارها با خود شماست.',
          'Only creates content; publishing and everything else is done by you.',
          'ينشئ المحتوى فقط؛ النشر وبقية المهام عليك.',
        );
    }
  }

  Widget _globalCard() {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('حالت کلی ربات', 'General robot mode', 'وضع الروبوت العام'),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),
            for (final mode in _modes)
              ListTile(
                contentPadding: EdgeInsets.zero,
                selected: _globalMode == mode,
                leading: Icon(
                  _globalMode == mode
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                title: Text(_modeName(mode)),
                subtitle: Text(
                  _modeDescription(mode),
                  style: TextStyle(color: theme.hintColor),
                ),
                onTap: _loading ? null : () => _setGlobal(mode),
              ),
          ],
        ),
      ),
    );
  }

  Widget _activityCard(_Activity item) {
    final theme = Theme.of(context);
    final current = _effective(item.key);
    final hasOverride = _overrides.containsKey(item.key);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(item.icon, color: theme.colorScheme.primary, size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    tr(item.fa, item.en, item.ar),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
            if (!item.connected) ...[
              const SizedBox(height: 6),
              Text(
                tr(
                  'هنوز متصل نیست؛ بعد از اتصال رسمی اینستاگرام کار می‌کند.',
                  'Not connected yet; works after the official Instagram connection.',
                  'غير متصل بعد؛ يعمل بعد الاتصال الرسمي بإنستغرام.',
                ),
                style: const TextStyle(color: Colors.orange, fontSize: 12),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final mode in _modes)
                  ChoiceChip(
                    label: Text(_modeName(mode)),
                    selected: current == mode,
                    onSelected: _loading
                        ? null
                        : (_) => _setOverride(item.key, mode),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    hasOverride
                        ? tr('تنظیم اختصاصی این فعالیت',
                            'Custom setting for this activity',
                            'إعداد خاص لهذا النشاط')
                        : tr('طبق حالت کلی ربات', 'Follows the general mode',
                            'وفق الوضع العام'),
                    style: TextStyle(color: theme.hintColor, fontSize: 12),
                  ),
                ),
                if (hasOverride)
                  TextButton(
                    onPressed: () => _clearOverride(item.key),
                    child: Text(tr('برگشت به حالت کلی', 'Use general mode',
                        'العودة للوضع العام')),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          tr('حالت ربات و سطح اختیار', 'Robot mode and permissions',
              'وضع الروبوت والصلاحيات'),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          tr(
            'حالت کلی ربات را انتخاب کنید. اگر خواستید برای یک فعالیت خاص سطح دیگری بگذارید، پایین‌تر می‌توانید. هر زمان می‌توانید تغییرش دهید.',
            'Choose the general robot mode. If you want a different level for one activity, you can set it below. You can change it at any time.',
            'اختر وضع الروبوت العام. وإذا أردت مستوى مختلفاً لنشاط معين فيمكنك ضبطه أدناه. يمكنك تغييره في أي وقت.',
          ),
          style: TextStyle(color: theme.hintColor),
        ),
        const SizedBox(height: 16),
        if (_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: CircularProgressIndicator(),
            ),
          )
        else ...[
          _globalCard(),
          const SizedBox(height: 16),
          Text(
            tr('سطح اختیار هر فعالیت', 'Permission per activity',
                'الصلاحية لكل نشاط'),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          ..._items.map(_activityCard),
        ],
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.security_rounded, color: Colors.orange),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    tr(
                      'نکته مهم: تا وقتی اتصال رسمی Meta اضافه نشده، این تنظیمات فقط ذخیره می‌شوند و هیچ پست، پاسخ یا اقدامی در اینستاگرام انجام نمی‌شود. حتی در حالت خودکار، اقدامات حساس و خارج از مجوز باید به تأیید شما برسند.',
                      'Important: until the official Meta connection is added, these settings are only saved and nothing is posted or replied to on Instagram. Even in automatic mode, sensitive actions outside your permissions must be referred to you.',
                      'مهم: إلى أن يُضاف الاتصال الرسمي مع Meta، تُحفظ هذه الإعدادات فقط ولا يُنشر أو يُرد على شيء في إنستغرام. حتى في الوضع التلقائي، يجب إحالة الإجراءات الحساسة وخارج الصلاحيات إليك.',
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

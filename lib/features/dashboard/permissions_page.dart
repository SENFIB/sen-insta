
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PermissionLevel {
  advisor,
  assistant,
  semiAutomatic,
  automatic,
}

class _PermissionItem {
  final String key;
  final String fa;
  final String en;
  final String ar;
  final IconData icon;

  const _PermissionItem({
    required this.key,
    required this.fa,
    required this.en,
    required this.ar,
    required this.icon,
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
  static const List<_PermissionItem> _items = [
    _PermissionItem(
      key: 'content',
      fa: 'تولید محتوا و کپشن',
      en: 'Content and captions',
      ar: 'إنشاء المحتوى والتعليقات',
      icon: Icons.edit_note_rounded,
    ),
    _PermissionItem(
      key: 'publishing',
      fa: 'انتشار پست و استوری',
      en: 'Posts and stories publishing',
      ar: 'نشر المنشورات والقصص',
      icon: Icons.publish_rounded,
    ),
    _PermissionItem(
      key: 'messages',
      fa: 'پاسخ‌گویی به دایرکت',
      en: 'Direct message replies',
      ar: 'الرد على الرسائل',
      icon: Icons.message_rounded,
    ),
    _PermissionItem(
      key: 'comments',
      fa: 'پاسخ‌گویی به کامنت‌ها',
      en: 'Comment replies',
      ar: 'الرد على التعليقات',
      icon: Icons.comment_rounded,
    ),
    _PermissionItem(
      key: 'analytics',
      fa: 'تحلیل و گزارش‌گیری',
      en: 'Analytics and reports',
      ar: 'التحليلات والتقارير',
      icon: Icons.analytics_rounded,
    ),
    _PermissionItem(
      key: 'automation',
      fa: 'اتوماسیون فعالیت‌ها',
      en: 'Activity automation',
      ar: 'أتمتة الأنشطة',
      icon: Icons.auto_mode_rounded,
    ),
    _PermissionItem(
      key: 'products',
      fa: 'مدیریت محصولات و اطلاعات',
      en: 'Products and business information',
      ar: 'إدارة المنتجات ومعلومات النشاط',
      icon: Icons.inventory_2_rounded,
    ),
  ];

  final Map<String, PermissionLevel> _levels = {
    for (final item in _items) item.key: PermissionLevel.advisor,
  };

  bool _loading = true;

  String tr(String fa, String en, String ar) {
    if (widget.lang == 'en') return en;
    if (widget.lang == 'ar') return ar;
    return fa;
  }

  @override
  void initState() {
    super.initState();
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      for (final item in _items) {
        final saved = prefs.getString('sen_insta_permission_${item.key}');

        final level = PermissionLevel.values.firstWhere(
          (value) => value.name == saved,
          orElse: () => PermissionLevel.advisor,
        );

        _levels[item.key] = level;
      }
    } catch (_) {
      // در صورت خطا، سطح امن مشاور حفظ می‌شود.
    }

    if (mounted) {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _changePermission(
    String key,
    PermissionLevel level,
  ) async {
    final previous = _levels[key] ?? PermissionLevel.advisor;

    setState(() {
      _levels[key] = level;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'sen_insta_permission_$key',
        level.name,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'سطح اختیار ذخیره شد.',
              'Permission level saved.',
              'تم حفظ مستوى الصلاحية.',
            ),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _levels[key] = previous;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'ذخیره تنظیمات انجام نشد. دوباره تلاش کن.',
              'Could not save settings. Please try again.',
              'تعذر حفظ الإعدادات. حاول مرة أخرى.',
            ),
          ),
        ),
      );
    }
  }

  String _levelName(PermissionLevel level) {
    switch (level) {
      case PermissionLevel.advisor:
        return tr('مشاور', 'Advisor', 'مستشار');
      case PermissionLevel.assistant:
        return tr('دستیار', 'Assistant', 'مساعد');
      case PermissionLevel.semiAutomatic:
        return tr('نیمه‌خودکار', 'Semi-automatic', 'شبه تلقائي');
      case PermissionLevel.automatic:
        return tr('خودکار', 'Automatic', 'تلقائي');
    }
  }

  String _levelDescription(PermissionLevel level) {
    switch (level) {
      case PermissionLevel.advisor:
        return tr(
          'فقط تحلیل و پیشنهاد؛ بدون انجام اقدام.',
          'Suggestions and analysis only. No actions.',
          'تحليل واقتراحات فقط، دون تنفيذ إجراءات.',
        );
      case PermissionLevel.assistant:
        return tr(
          'آماده‌سازی محتوا و پاسخ؛ اجرا با تأیید شما.',
          'Prepares content and replies. You approve actions.',
          'يجهز المحتوى والردود، والتنفيذ بعد موافقتك.',
        );
      case PermissionLevel.semiAutomatic:
        return tr(
          'انجام برخی کارهای مجاز؛ درخواست تأیید برای موارد حساس.',
          'Performs permitted tasks and asks before sensitive actions.',
          'ينفذ المهام المسموحة ويطلب الموافقة للإجراءات الحساسة.',
        );
      case PermissionLevel.automatic:
        return tr(
          'اجرای خودکار کارهای مجاز طبق قوانین شما.',
          'Automatically performs permitted tasks under your rules.',
          'ينفذ المهام المسموحة تلقائياً وفق قواعدك.',
        );
    }
  }

  Widget _permissionCard(_PermissionItem item) {
    final selected = _levels[item.key] ?? PermissionLevel.advisor;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  item.icon,
                  color: Theme.of(context).colorScheme.primary,
                  size: 26,
                ),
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
            const SizedBox(height: 14),
            DropdownButtonFormField<PermissionLevel>(
              value: selected,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: tr(
                  'سطح اختیار',
                  'Permission level',
                  'مستوى الصلاحية',
                ),
                border: const OutlineInputBorder(),
              ),
              items: PermissionLevel.values.map((level) {
                return DropdownMenuItem<PermissionLevel>(
                  value: level,
                  child: Text(_levelName(level)),
                );
              }).toList(),
              onChanged: _loading
                  ? null
                  : (level) {
                      if (level != null) {
                        _changePermission(item.key, level);
                      }
                    },
            ),
            const SizedBox(height: 10),
            Text(
              _levelDescription(selected),
              style: TextStyle(
                color: Theme.of(context).hintColor,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _levelGuide() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(
                'راهنمای سطح اختیار',
                'Permission guide',
                'دليل مستويات الصلاحية',
              ),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            for (final level in PermissionLevel.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${_levelName(level)}: ${_levelDescription(level)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          tr(
            'سطح اختیار مدیر هوشمند',
            'AI manager permissions',
            'صلاحيات المدير الذكي',
          ),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 10),
        Text(
          tr(
            'برای هر فعالیت مشخص کن مدیر هوشمند تا چه اندازه اجازه اقدام دارد. می‌توانی هر زمان این تنظیمات را تغییر بدهی.',
            'Choose how much authority the AI manager has for each activity. You can change these settings at any time.',
            'حدد مقدار الصلاحية الممنوحة للمدير الذكي لكل نشاط. يمكنك تغيير هذه الإعدادات في أي وقت.',
          ),
          style: TextStyle(
            color: Theme.of(context).hintColor,
          ),
        ),
        const SizedBox(height: 20),
        if (_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: CircularProgressIndicator(),
            ),
          )
        else
          ..._items.map(_permissionCard),
        const SizedBox(height: 8),
        _levelGuide(),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.security_rounded,
                  color: Colors.orange,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    tr(
                      'نکته امنیتی: انتخاب سطح خودکار به معنی اجازه انجام هر کاری نیست. اقدامات حساس، شکایت‌ها و فعالیت‌های خارج از مجوز باید برای تأیید به شما ارجاع شوند.',
                      'Security: Automatic mode does not authorize every action. Sensitive actions, complaints and tasks outside granted permissions must be referred to you.',
                      'الأمان: الوضع التلقائي لا يعني السماح بكل الإجراءات. يجب إحالة الإجراءات الحساسة والشكاوى والمهام خارج الصلاحيات إليك للموافقة.',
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

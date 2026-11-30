
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'permissions_page.dart';
import '../../core/app_controller.dart';
import '../../core/app_strings.dart';
import '../../core/app_theme.dart';
import '../legal/legal_page.dart';
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;

  final List<IconData> menuIcons = [
    Icons.dashboard_rounded,
    Icons.photo_library_rounded,
    Icons.calendar_month_rounded,
    Icons.forum_rounded,
    Icons.comment_rounded,
    Icons.analytics_rounded,
    Icons.groups_rounded,
    Icons.inventory_2_rounded,
    Icons.psychology_rounded,
    Icons.auto_mode_rounded,
    Icons.settings_rounded,
    Icons.admin_panel_settings_rounded,
  ];

  final List<String> menuKeys = [
    'dashboard',
    'content',
    'calendar',
    'messages',
    'comments',
    'analytics',
    'audience',
    'products',
    'ai',
    'automation',
    'settings',
    'permissions',
  ];

  String tr(String key, String lang) {
    return AppStrings.get(lang, key);
  }

  String label(String fa, String en, String ar, String lang) {
    if (lang == 'en') return en;
    if (lang == 'ar') return ar;
    return fa;
  }

  void navigateTo(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  void showUnavailableMessage(BuildContext context, String lang) {
    final message = label(
      'این قابلیت هنوز به سرویس اصلی متصل نشده است.',
      'This feature is not connected to its service yet.',
      'هذه الميزة غير متصلة بالخدمة بعد.',
      lang,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final lang = app.locale.languageCode;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 850;

        return Scaffold(
          appBar: isDesktop
              ? null
              : AppBar(
                  title: const Text(
                    'SEN Insta',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  actions: [
                    _languageButton(app, lang),
                    IconButton(
                      tooltip: label(
                        'تغییر تم',
                        'Change theme',
                        'تغيير المظهر',
                        lang,
                      ),
                      onPressed: app.toggleTheme,
                      icon: Icon(
                        app.isDark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                      ),
                    ),
                  ],
                ),
          drawer: isDesktop
              ? null
              : Drawer(
                  child: _sidebar(context, lang),
                ),
          body: SafeArea(
            child: Row(
              children: [
                if (isDesktop) _sidebar(context, lang),
                Expanded(
                  child: Column(
                    children: [
                      if (isDesktop) _desktopTopBar(app, lang),
                      Expanded(
                        child: _selectedPage(context, lang),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _languageButton(AppController app, String lang) {
    return DropdownButton<String>(
      value: ['fa', 'en', 'ar'].contains(lang) ? lang : 'fa',
      underline: const SizedBox(),
      items: const [
        DropdownMenuItem(
          value: 'fa',
          child: Text('🇮🇷 فارسی'),
        ),
        DropdownMenuItem(
          value: 'en',
          child: Text('🇬🇧 English'),
        ),
        DropdownMenuItem(
          value: 'ar',
          child: Text('🇸🇦 العربية'),
        ),
      ],
      onChanged: (value) {
        if (value != null) {
          app.setLanguage(value);
        }
      },
    );
  }

  Widget _desktopTopBar(AppController app, String lang) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor.withOpacity(.15),
          ),
        ),
      ),
      child: Row(
        children: [
          const Spacer(),
          _languageButton(app, lang),
          const SizedBox(width: 12),
          IconButton(
            tooltip: label(
              'تغییر تم',
              'Change theme',
              'تغيير المظهر',
              lang,
            ),
            onPressed: app.toggleTheme,
            icon: Icon(
              app.isDark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
          const SizedBox(width: 8),
          const CircleAvatar(
            backgroundColor: AppTheme.purple,
            child: Icon(Icons.person, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _sidebar(BuildContext context, String lang) {
    final theme = Theme.of(context);

    return Container(
      width: 230,
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        border: Border(
          right: BorderSide(
            color: theme.dividerColor.withOpacity(.15),
          ),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [AppTheme.pink, AppTheme.purple],
              ),
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size: 34,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'SEN Insta',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 28),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: menuKeys.length,
              itemBuilder: (context, index) {
                final selected = selectedIndex == index;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: ListTile(
                    dense: true,
                    selected: selected,
                    selectedTileColor:
                        AppTheme.purple.withOpacity(.15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    leading: Icon(
                      menuIcons[index],
                      color: selected
                          ? AppTheme.pink
                          : theme.iconTheme.color,
                    ),
                    title: Text(
                      tr(menuKeys[index], lang),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    onTap: () {
                      navigateTo(index);

                      if (Scaffold.of(context).isDrawerOpen) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                );
              },
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'SEN INSTA • v1.0.0',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _selectedPage(BuildContext context, String lang) {
    switch (selectedIndex) {
      case 0:
        return _dashboard(context, lang);
      case 1:
        return _featurePage(
          context,
          lang,
          Icons.photo_library_rounded,
          'مدیریت محتوا',
          'Content management',
          'إدارة المحتوى',
          'ایجاد و مدیریت پیش‌نویس‌ها و محتوای پیج.',
          'Create and manage content drafts.',
          'إنشاء وإدارة مسودات المحتوى.',
        );
      case 2:
        return _featurePage(
          context,
          lang,
          Icons.calendar_month_rounded,
          'تقویم محتوا',
          'Content calendar',
          'تقويم المحتوى',
          'برنامه‌ریزی و مشاهده زمان‌بندی انتشار محتوا.',
          'Plan and review scheduled content.',
          'خطط لمواعيد نشر المحتوى.',
        );
      case 3:
        return _featurePage(
          context,
          lang,
          Icons.forum_rounded,
          'مدیریت دایرکت',
          'Direct messages',
          'الرسائل المباشرة',
          'مدیریت پیام‌های دریافتی و پاسخ به مشتریان.',
          'Manage incoming messages and customer replies.',
          'إدارة الرسائل الواردة والرد على العملاء.',
        );
      case 4:
        return _featurePage(
          context,
          lang,
          Icons.comment_rounded,
          'مدیریت کامنت‌ها',
          'Comments',
          'التعليقات',
          'مشاهده و مدیریت نظرات کاربران.',
          'View and manage user comments.',
          'عرض تعليقات المستخدمين وإدارتها.',
        );
      case 5:
        return _featurePage(
          context,
          lang,
          Icons.analytics_rounded,
          'تحلیل آمار',
          'Analytics',
          'التحليلات',
          'بررسی آمار و عملکرد واقعی پیج پس از اتصال.',
          'Review account analytics after connection.',
          'مراجعة إحصائيات الحساب بعد الاتصال.',
        );
      case 6:
        return _featurePage(
          context,
          lang,
          Icons.groups_rounded,
          'مخاطبان',
          'Audience',
          'الجمهور',
          'بررسی اطلاعات و تعامل مخاطبان.',
          'Review audience information and engagement.',
          'مراجعة معلومات الجمهور والتفاعل.',
        );
      case 7:
        return _featurePage(
          context,
          lang,
          Icons.inventory_2_rounded,
          'مدیریت محصولات',
          'Products',
          'المنتجات',
          'ثبت و مدیریت محصولات و اطلاعات کسب‌وکار.',
          'Manage products and business information.',
          'إدارة المنتجات ومعلومات النشاط التجاري.',
        );
      case 8:
        return _featurePage(
          context,
          lang,
          Icons.psychology_rounded,
          'مدیر هوشمند',
          'AI Manager',
          'المدير الذكي',
          'تنظیم و استفاده از دستیار هوشمند محلی.',
          'Configure and use the local AI assistant.',
          'إعداد واستخدام المساعد الذكي المحلي.',
        );
      case 9:
        return _featurePage(
          context,
          lang,
          Icons.auto_mode_rounded,
          'اتوماسیون',
          'Automation',
          'الأتمتة',
          'مدیریت قوانین و فعالیت‌های خودکار مجاز.',
          'Manage permitted automation rules.',
          'إدارة قواعد التشغيل الآلي المسموح بها.',
        );
      case 10:
        return _settingsPage(context, lang);
      case 11:
        return PermissionsPage(lang: lang);
      default:
        return _dashboard(context, lang);
    }
  }

  Widget _dashboard(BuildContext context, String lang) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label(
              'خوش آمدید به SEN Insta',
              'Welcome to SEN Insta',
              'مرحباً بك في SEN Insta',
              lang,
            ),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'SEN Insta • Smart Instagram Management',
            style: TextStyle(color: theme.hintColor),
          ),
          const SizedBox(height: 24),
          _stats(context, lang),
          const SizedBox(height: 20),
          _connectionPanel(context, lang),
          const SizedBox(height: 24),
          _quickActions(context, lang),
        ],
      ),
    );
  }

  Widget _stats(BuildContext context, String lang) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 850
            ? 4
            : constraints.maxWidth >= 500
                ? 2
                : 1;

        final width = (constraints.maxWidth -
                (columns - 1) * 12) /
            columns;

        final items = [
          (
            label('دنبال‌کنندگان', 'Followers', 'المتابعون', lang),
            '—',
            Icons.people_alt_rounded
          ),
          (
            label('تعامل', 'Engagement', 'التفاعل', lang),
            '—',
            Icons.favorite_rounded
          ),
          (
            label('بازدیدها', 'Visits', 'الزيارات', lang),
            '—',
            Icons.visibility_rounded
          ),
          (
            label('پیام‌های جدید', 'New messages', 'رسائل جديدة', lang),
            '—',
            Icons.mark_unread_chat_alt_rounded
          ),
        ];

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: items.map((item) {
            return SizedBox(
              width: width,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        item.$3,
                        color: AppTheme.pink,
                        size: 25,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        item.$2,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.$1,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _connectionPanel(BuildContext context, String lang) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: Colors.orange,
              size: 35,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label(
                      'حساب اینستاگرام متصل نیست',
                      'Instagram not connected',
                      'حساب إنستغرام غير متصل',
                      lang,
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label(
                      'برای نمایش آمار واقعی، ابتدا حساب حرفه‌ای خود را متصل کنید.',
                      'Connect your professional account to load real data.',
                      'اربط حسابك الاحترافي لعرض البيانات الحقيقية.',
                      lang,
                    ),
                    style: TextStyle(
                      color: Theme.of(context).hintColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.circle,
              color: Colors.orange,
              size: 10,
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickActions(BuildContext context, String lang) {
    final actions = [
      (1, Icons.add_photo_alternate_rounded, 'محتوا', 'Content', 'المحتوى'),
      (3, Icons.chat_bubble_rounded, 'دایرکت', 'Messages', 'الرسائل'),
      (5, Icons.insights_rounded, 'آمار', 'Analytics', 'التحليلات'),
      (10, Icons.settings_rounded, 'تنظیمات', 'Settings', 'الإعدادات'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label('دسترسی سریع', 'Quick access', 'الوصول السريع', lang),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount:
                MediaQuery.of(context).size.width >= 850 ? 4 : 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.7,
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final action = actions[index];

            return Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => navigateTo(action.$1),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      action.$2,
                      color: AppTheme.purple,
                      size: 27,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label(
                        action.$3,
                        action.$4,
                        action.$5,
                        lang,
                      ),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _featurePage(
    BuildContext context,
    String lang,
    IconData icon,
    String faTitle,
    String enTitle,
    String arTitle,
    String faDescription,
    String enDescription,
    String arDescription,
  ) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 550),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 54,
                    color: AppTheme.purple,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    label(faTitle, enTitle, arTitle, lang),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    label(
                      faDescription,
                      enDescription,
                      arDescription,
                      lang,
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Icon(
                    Icons.info_outline_rounded,
                    color: Colors.orange,
                    size: 25,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label(
                      'این بخش هنوز به سرویس اجرایی متصل نشده است.',
                      'This section is not connected to its service yet.',
                      'هذا القسم غير متصل بالخدمة بعد.',
                      lang,
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: () {
                      showUnavailableMessage(context, lang);
                    },
                    icon: const Icon(Icons.info_outline),
                    label: Text(
                      label(
                        'وضعیت قابلیت',
                        'Feature status',
                        'حالة الميزة',
                        lang,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  
  Widget _settingsPage(BuildContext context, String lang) {
    final app = context.watch<AppController>();

    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Text(
          label('تنظیمات برنامه', 'App settings', 'إعدادات التطبيق', lang),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 20),

        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.language_rounded),
                title: Text(
                  label('زبان برنامه', 'App language', 'لغة التطبيق', lang),
                ),
                subtitle: Text(
                  label(
                    'انتخاب زبان نمایش برنامه',
                    'Choose display language',
                    'اختر لغة العرض',
                    lang,
                  ),
                ),
                trailing: _languageButton(app, lang),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_rounded),
                title: Text(
                  label('حالت تاریک', 'Dark mode', 'الوضع الداكن', lang),
                ),
                value: app.isDark,
                onChanged: (_) => app.toggleTheme(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(
                  label(
                    'سیاست حریم خصوصی',
                    'Privacy policy',
                    'سياسة الخصوصية',
                    lang,
                  ),
                ),
                subtitle: Text(
                  label(
                    'اطلاعات و نحوه نگهداری داده‌ها',
                    'Information and data storage',
                    'المعلومات وتخزين البيانات',
                    lang,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LegalPage(
                        lang: lang,
                        document: LegalDocument.privacy,
                      ),
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(
                  label(
                    'شرایط استفاده',
                    'Terms of use',
                    'شروط الاستخدام',
                    lang,
                  ),
                ),
                subtitle: Text(
                  label(
                    'قوانین و مسئولیت استفاده از برنامه',
                    'Rules and responsibilities',
                    'قواعد ومسؤوليات استخدام التطبيق',
                    lang,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LegalPage(
                        lang: lang,
                        document: LegalDocument.terms,
                      ),
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.orange,
                ),
                title: Text(
                  label(
                    'هشدار و مسئولیت استفاده',
                    'Usage responsibility',
                    'مسؤولية الاستخدام',
                    lang,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  _showInformationDialog(
                    context,
                    label(
                      'هشدار مهم',
                      'Important notice',
                      'تنبيه مهم',
                      lang,
                    ),
                    label(
                      'استفاده نادرست یا فعالیت‌های مغایر با سیاست‌های Meta ممکن است باعث محدودیت یا مسدود شدن حساب شود. کاربر مسئول تنظیمات و اقدامات تأییدشده خود است.',
                      'Improper use or activity against Meta policies may lead to account restrictions or suspension. Users are responsible for their settings and approved actions.',
                      'قد يؤدي الاستخدام غير السليم أو مخالفة سياسات Meta إلى تقييد الحساب أو تعطيله. المستخدم مسؤول عن إعداداته وإجراءاته المعتمدة.',
                      lang,
                    ),
                    lang,
                  );
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label(
                    'مدیریت اطلاعات دستگاه',
                    'Device data management',
                    'إدارة بيانات الجهاز',
                    lang,
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  label(
                    'با این گزینه تنظیمات و اطلاعات محلی ذخیره‌شده توسط برنامه، از جمله زبان، پوسته و سطح دسترسی‌ها پاک می‌شوند. اطلاعات حساب اینستاگرام یا سرورهای خارجی حذف نمی‌شوند.',
                    'This removes local app preferences, including language, theme and permission levels. It does not delete Instagram account data or external server records.',
                    'يزيل هذا الخيار تفضيلات التطبيق المحلية، بما فيها اللغة والمظهر ومستويات الصلاحيات. ولا يحذف بيانات حساب إنستغرام أو سجلات الخوادم الخارجية.',
                    lang,
                  ),
                  style: TextStyle(
                    color: Theme.of(context).hintColor,
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => _confirmDeleteLocalData(context, lang),
                    icon: const Icon(Icons.delete_forever_rounded),
                    label: Text(
                      label(
                        'حذف کامل اطلاعات محلی برنامه',
                        'Delete all local app data',
                        'حذف جميع بيانات التطبيق المحلية',
                        lang,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        Center(
          child: Text(
            label(
              'قدرت گرفته از اسماعیل',
              'Powered by Esmaeil',
              'بدعم من إسماعيل',
              lang,
            ),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppTheme.purple,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDeleteLocalData(
    BuildContext context,
    String lang,
  ) async {
    final app = context.read<AppController>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.warning_amber_rounded,
            color: Colors.red,
            size: 36,
          ),
          title: Text(
            label(
              'حذف کامل اطلاعات؟',
              'Delete all local data?',
              'حذف جميع البيانات المحلية؟',
              lang,
            ),
          ),
          content: Text(
            label(
              'این کار تمام تنظیمات محلی برنامه، از جمله زبان، تم و سطح دسترسی‌ها را پاک می‌کند و قابل بازگشت نیست. برنامه پس از حذف به صفحه انتخاب زبان برمی‌گردد. اطلاعات حساب اینستاگرام و سرورهای خارجی حذف نمی‌شوند.',
              'This permanently removes local app settings, including language, theme and permission levels. The app will return to language selection. Instagram account data and external server records will not be deleted.',
              'سيؤدي هذا إلى حذف إعدادات التطبيق المحلية نهائياً، بما فيها اللغة والمظهر ومستويات الصلاحيات. سيعود التطبيق إلى شاشة اختيار اللغة. لن يتم حذف بيانات إنستغرام أو سجلات الخوادم الخارجية.',
              lang,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                label('انصراف', 'Cancel', 'إلغاء', lang),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                label(
                  'بله، حذف کن',
                  'Yes, delete',
                  'نعم، احذف',
                  lang,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await app.clearLocalData();
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            label(
              'حذف اطلاعات انجام نشد. دوباره تلاش کنید.',
              'Could not delete local data. Please try again.',
              'تعذر حذف البيانات المحلية. حاول مرة أخرى.',
              lang,
            ),
          ),
        ),
      );
    }
  }


  Widget _permissionsPage(BuildContext context, String lang) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.admin_panel_settings_rounded,
                  color: AppTheme.purple,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  label(
                    'سطح اختیار مدیر هوشمند',
                    'AI manager permissions',
                    'صلاحيات المدير الذكي',
                    lang,
                  ),
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  label(
                    'سطوح اختیار شامل مشاور، دستیار، نیمه‌خودکار و خودکار است. تنظیم و ذخیره این مجوزها پس از پیاده‌سازی لایه مدیریت دسترسی فعال خواهد شد.',
                    'Permission levels include advisor, assistant, semi-automatic and automatic. Saving these permissions will be enabled after the access-control layer is implemented.',
                    'تشمل مستويات الصلاحية المستشار والمساعد وشبه التلقائي والتلقائي. سيتم تفعيل حفظ هذه الصلاحيات بعد تنفيذ طبقة التحكم بالوصول.',
                    lang,
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).hintColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showInformationDialog(
    BuildContext context,
    String title,
    String message,
    String lang,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(
            child: Text(message),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                label('بستن', 'Close', 'إغلاق', lang),
              ),
            ),
          ],
        );
      },
    );
  }
}


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_controller.dart';
import '../../core/app_strings.dart';
import '../../core/app_theme.dart';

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

  String tr(String key, String lang) =>
      AppStrings.get(lang, key);

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final lang = app.locale.languageCode;
    final theme = Theme.of(context);
    final isDark = app.isDark;

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            _sidebar(context, lang, theme),
            Expanded(
              child: Column(
                children: [
                  _topBar(context, app, lang),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('welcome', lang),
                            style: theme.textTheme.headlineSmall
                                ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'SEN Insta • Smart Instagram Management',
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(
                              color: theme.hintColor,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _stats(context, lang),
                          const SizedBox(height: 20),
                          _aiPanel(context, lang, isDark),
                          const SizedBox(height: 20),
                          _quickActions(context, lang),
                        ],
                      ),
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

  Widget _sidebar(
    BuildContext context,
    String lang,
    ThemeData theme,
  ) {
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        border: Border(
          left: BorderSide(
            color: theme.dividerColor.withOpacity(.15),
          ),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 22),
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [AppTheme.pink, AppTheme.purple],
              ),
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size: 36,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'SEN Insta',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: .5,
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
                        AppTheme.purple.withOpacity(.18),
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
                      setState(() => selectedIndex = index);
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

  Widget _topBar(
    BuildContext context,
    AppController app,
    String lang,
  ) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context)
                .dividerColor
                .withOpacity(.15),
          ),
        ),
      ),
      child: Row(
        children: [
          const Spacer(),
          DropdownButton<String>(
            value: lang,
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
          ),
          const SizedBox(width: 12),
          IconButton(
            tooltip: 'Change theme',
            onPressed: app.toggleTheme,
            icon: Icon(
              app.isDark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
          const SizedBox(width: 8),
          const CircleAvatar(
            radius: 17,
            backgroundColor: AppTheme.purple,
            child: Icon(
              Icons.person,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _stats(BuildContext context, String lang) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth < 600
            ? constraints.maxWidth
            : (constraints.maxWidth - 36) / 4;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _statCard(context, tr('followers', lang), '0',
                Icons.people_alt_rounded, width),
            _statCard(context, tr('engagement', lang), '0%',
                Icons.favorite_rounded, width),
            _statCard(context, tr('visits', lang), '0',
                Icons.visibility_rounded, width),
            _statCard(context, tr('newMessages', lang), '0',
                Icons.mark_unread_chat_alt_rounded, width),
          ],
        );
      },
    );
  }

  Widget _statCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    double width,
  ) {
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppTheme.pink, size: 25),
              const SizedBox(height: 15),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                title,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _aiPanel(
    BuildContext context,
    String lang,
    bool isDark,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppTheme.purple, AppTheme.pink],
                ),
              ),
              child: const Icon(
                Icons.psychology_alt_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('ai', lang),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lang == 'fa'
                        ? 'مدیر هوشمند هنوز به پیجی متصل نشده است.'
                        : lang == 'ar'
                            ? 'لم يتم ربط حساب إنستغرام بعد.'
                            : 'No Instagram account connected yet.',
                    style: TextStyle(
                      color: Theme.of(context).hintColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.circle,
              color: Colors.orange,
              size: 10,
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickActions(
    BuildContext context,
    String lang,
  ) {
    final actions = [
      ('content', Icons.add_photo_alternate_rounded),
      ('messages', Icons.chat_bubble_rounded),
      ('analytics', Icons.insights_rounded),
      ('settings', Icons.settings_rounded),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          lang == 'fa'
              ? 'دسترسی سریع'
              : lang == 'ar'
                  ? 'الوصول السريع'
                  : 'Quick Access',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.7,
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            return Card(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    actions[index].$2,
                    color: AppTheme.purple,
                    size: 27,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr(actions[index].$1, lang),
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

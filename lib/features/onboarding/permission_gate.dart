import 'package:flutter/material.dart';

import '../../core/publish_level.dart';

class PublishLevelScreen extends StatefulWidget {
  final String lang;
  final VoidCallback onDone;

  const PublishLevelScreen({
    super.key,
    required this.lang,
    required this.onDone,
  });

  @override
  State<PublishLevelScreen> createState() => _PublishLevelScreenState();
}

class _PublishLevelScreenState extends State<PublishLevelScreen> {
  String? _selected;
  bool _saving = false;

  String tr(String fa, String en, String ar) {
    if (widget.lang == 'en') return en;
    if (widget.lang == 'ar') return ar;
    return fa;
  }

  Future<void> _continue() async {
    final level = _selected;
    if (level == null) return;
    setState(() => _saving = true);
    await PublishLevel.save(level);
    if (!mounted) return;
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Icon(Icons.admin_panel_settings_rounded,
                    size: 56, color: theme.colorScheme.primary),
                const SizedBox(height: 16),
                Text(
                  tr('ربات شما با چه اختیاری کار کند؟',
                      'How much authority should your robot have?',
                      'ما مقدار الصلاحية التي يملكها الروبوت؟'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  tr(
                    'یکی از سه حالت را انتخاب کنید. هر زمان از بخش «تقویم» می‌توانید تغییرش دهید.',
                    'Choose one of the three modes. You can change it any time in the "Calendar" section.',
                    'اختر أحد الأوضاع الثلاثة. يمكنك تغييره في أي وقت من قسم «التقويم».',
                  ),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 20),
                ...PublishLevel.all.map((level) {
                  final selected = _selected == level;
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: selected
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => setState(() => _selected = level),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              selected
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: selected
                                  ? theme.colorScheme.primary
                                  : theme.hintColor,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    PublishLevel.title(level, widget.lang),
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    PublishLevel.description(
                                        level, widget.lang),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                Card(
                  color: Colors.orange.withValues(alpha: 0.15),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      tr(
                        'توجه: اتصال رسمی به اینستاگرام هنوز انجام نشده و این انتخاب فعلاً فقط ذخیره می‌شود. بعد از اتصال، فعالیت خودکار باید با قوانین Meta سازگار باشد و مسئولیت آن با شماست.',
                        'Note: the official Instagram connection is not done yet and this choice is only saved for now. After connection, automated activity must comply with Meta rules and you are responsible for it.',
                        'ملاحظة: لم يتم الربط الرسمي مع إنستغرام بعد وهذا الاختيار يُحفظ فقط حالياً. بعد الربط يجب أن يتوافق النشاط الآلي مع قواعد Meta وأنت المسؤول عنه.',
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: (_selected == null || _saving) ? null : _continue,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(tr('ادامه', 'Continue', 'متابعة')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/app_controller.dart';
import '../../core/app_theme.dart';
import 'legal_page.dart';

class LegalConsentScreen extends StatefulWidget {
  const LegalConsentScreen({super.key});

  @override
  State<LegalConsentScreen> createState() =>
      _LegalConsentScreenState();
}

class _LegalConsentScreenState extends State<LegalConsentScreen> {
  bool acceptedTerms = false;
  bool acceptedResponsibility = false;
  bool isSaving = false;

  String text(String fa, String en, String ar, String lang) {
    if (lang == 'en') return en;
    if (lang == 'ar') return ar;
    return fa;
  }

  // بستن برنامه: اندروید و iOS با SystemNavigator، ویندوز با exit
  void _exitApp() {
    if (Platform.isAndroid || Platform.isIOS) {
      SystemNavigator.pop();
    } else {
      exit(0);
    }
  }

  Future<void> _accept() async {
    if (!acceptedTerms || !acceptedResponsibility || isSaving) {
      return;
    }

    setState(() => isSaving = true);

    try {
      await context.read<AppController>().acceptLegalTerms();
    } catch (_) {
      if (!mounted) return;
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            text(
              'ذخیره موافقت انجام نشد. دوباره تلاش کنید.',
              'Could not save your agreement. Please try again.',
              'تعذر حفظ الموافقة. حاول مرة أخرى.',
              context.read<AppController>().locale.languageCode,
            ),
          ),
        ),
      );
    }
  }

  void _openDocument(
    BuildContext context,
    String lang,
    LegalDocument document,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LegalPage(
          lang: lang,
          document: document,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final lang = app.locale.languageCode;
    final theme = Theme.of(context);

    final canContinue =
        acceptedTerms && acceptedResponsibility && !isSaving;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 650),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(
                          Icons.gavel_rounded,
                          size: 52,
                          color: AppTheme.purple,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          text(
                            'قوانین و مسئولیت استفاده',
                            'Terms and User Responsibility',
                            'الشروط ومسؤولية المستخدم',
                            lang,
                          ),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          text(
                            'پیش از ورود به SEN Insta، لطفاً موارد زیر را با دقت مطالعه کنید.',
                            'Before entering SEN Insta, please carefully review the following.',
                            'قبل الدخول إلى SEN Insta، يرجى مراجعة ما يلي بعناية.',
                            lang,
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: theme.hintColor),
                        ),
                        const SizedBox(height: 22),
                        _notice(
                          context,
                          Icons.shield_outlined,
                          text(
                            'مسئولیت استفاده',
                            'User responsibility',
                            'مسؤولية المستخدم',
                            lang,
                          ),
                          text(
                            'کاربر مسئول فعالیت‌ها، تنظیمات و اقداماتی است که در برنامه انجام می‌دهد یا تأیید می‌کند.',
                            'You are responsible for the activities, settings and actions you perform or approve in the app.',
                            'أنت مسؤول عن الأنشطة والإعدادات والإجراءات التي تنفذها أو توافق عليها داخل التطبيق.',
                            lang,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _notice(
                          context,
                          Icons.warning_amber_rounded,
                          text(
                            'سیاست‌های Meta و Instagram',
                            'Meta and Instagram policies',
                            'سياسات Meta وInstagram',
                            lang,
                          ),
                          text(
                            'فعالیت مغایر با قوانین و سیاست‌های Meta یا Instagram ممکن است باعث محدودیت، تعلیق یا مسدودشدن حساب شود. استفاده از قابلیت‌ها باید مطابق قوانین رسمی این سرویس‌ها باشد.',
                            'Activities that violate Meta or Instagram policies may result in account restrictions, suspension or disablement. Features must be used in accordance with their official policies.',
                            'قد تؤدي الأنشطة المخالفة لسياسات Meta أو Instagram إلى تقييد الحساب أو تعليقه أو تعطيله. يجب استخدام الميزات وفقاً للسياسات الرسمية لهذه الخدمات.',
                            lang,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _notice(
                          context,
                          Icons.smart_toy_outlined,
                          text(
                            'هوش مصنوعی و اتوماسیون',
                            'AI and automation',
                            'الذكاء الاصطناعي والأتمتة',
                            lang,
                          ),
                          text(
                            'پیشنهادها و خروجی‌های هوش مصنوعی ممکن است خطا داشته باشند. اقدامات حساس و انتشار محتوا باید با سطح اختیار و تأییدهای تعیین‌شده انجام شوند.',
                            'AI suggestions and outputs may contain errors. Sensitive actions and publishing must follow the configured permission levels and approval requirements.',
                            'قد تحتوي اقتراحات ومخرجات الذكاء الاصطناعي على أخطاء. يجب تنفيذ الإجراءات الحساسة والنشر وفق مستويات الصلاحية ومتطلبات الموافقة المحددة.',
                            lang,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Divider(),
                        CheckboxListTile(
                          value: acceptedTerms,
                          onChanged: (value) {
                            setState(() {
                              acceptedTerms = value ?? false;
                            });
                          },
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            text(
                              'شرایط استفاده و سیاست حریم خصوصی را خوانده‌ام و می‌پذیرم.',
                              'I have read and accept the Terms of Use and Privacy Policy.',
                              'قرأت شروط الاستخدام وسياسة الخصوصية وأوافق عليهما.',
                              lang,
                            ),
                          ),
                        ),
                        CheckboxListTile(
                          value: acceptedResponsibility,
                          onChanged: (value) {
                            setState(() {
                              acceptedResponsibility = value ?? false;
                            });
                          },
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            text(
                              'مسئولیت استفاده از برنامه و اقداماتی را که تأیید می‌کنم می‌پذیرم.',
                              'I accept responsibility for my use of the app and the actions I approve.',
                              'أتحمل مسؤولية استخدام التطبيق والإجراءات التي أوافق عليها.',
                              lang,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 16,
                          runSpacing: 8,
                          children: [
                            TextButton(
                              onPressed: () => _openDocument(
                                context,
                                lang,
                                LegalDocument.privacy,
                              ),
                              child: Text(
                                text(
                                  'مطالعه حریم خصوصی',
                                  'Read Privacy Policy',
                                  'قراءة سياسة الخصوصية',
                                  lang,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => _openDocument(
                                context,
                                lang,
                                LegalDocument.terms,
                              ),
                              child: Text(
                                text(
                                  'مطالعه شرایط استفاده',
                                  'Read Terms of Use',
                                  'قراءة شروط الاستخدام',
                                  lang,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: canContinue ? _accept : null,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            child: isSaving
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    text(
                                      'می‌پذیرم و وارد برنامه می‌شوم',
                                      'I Agree and Continue',
                                      'أوافق وأتابع',
                                      lang,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: _exitApp,
                          icon: const Icon(Icons.exit_to_app_rounded),
                          label: Text(
                            text(
                              'عدم موافقت و خروج از برنامه',
                              'Decline and Exit',
                              'عدم الموافقة والخروج',
                              lang,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Center(
                          child: Text(
                            text(
                              'قدرت گرفته از اسماعیل',
                              'Powered by Esmaeil',
                              'بدعم من إسماعيل',
                              lang,
                            ),
                            style: const TextStyle(
                              color: AppTheme.purple,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _notice(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withValues(alpha: .45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.purple),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(height: 1.6, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

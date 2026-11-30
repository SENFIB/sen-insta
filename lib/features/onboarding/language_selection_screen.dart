
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_controller.dart';
import '../../core/app_theme.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final lang = app.locale.languageCode;

    String tr(String fa, String en, String ar) {
      if (lang == 'en') return en;
      if (lang == 'ar') return ar;
      return fa;
    }

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppTheme.pink, AppTheme.purple],
                        ),
                        borderRadius: BorderRadius.all(
                          Radius.circular(22),
                        ),
                      ),
                      child: const Icon(
                        Icons.auto_awesome,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'SEN Insta',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tr(
                        'به SEN Insta خوش آمدید',
                        'Welcome to SEN Insta',
                        'مرحباً بك في SEN Insta',
                      ),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      tr(
                        'برای شروع، زبان برنامه را انتخاب کنید.',
                        'Choose your preferred language to get started.',
                        'اختر لغة التطبيق للبدء.',
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                    const SizedBox(height: 26),
                    _languageButton(
                      context,
                      'fa',
                      '🇮🇷',
                      'فارسی',
                      app,
                    ),
                    const SizedBox(height: 10),
                    _languageButton(
                      context,
                      'en',
                      '🇬🇧',
                      'English',
                      app,
                    ),
                    const SizedBox(height: 10),
                    _languageButton(
                      context,
                      'ar',
                      '🇸🇦',
                      'العربية',
                      app,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _languageButton(
    BuildContext context,
    String code,
    String flag,
    String name,
    AppController app,
  ) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () async {
          await app.completeOnboarding(code);
        },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: Text(
          '$flag  $name',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

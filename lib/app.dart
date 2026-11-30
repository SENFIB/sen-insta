import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/app_controller.dart';
import 'core/app_theme.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/onboarding/language_selection_screen.dart';
import 'features/legal/legal_consent_screen.dart';

class SenInstaApp extends StatelessWidget {
  const SenInstaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SEN Insta',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: app.themeMode,
      locale: app.locale,
      supportedLocales: const [
        Locale('fa'),
        Locale('en'),
        Locale('ar'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: app.isRtl
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: !app.isReady
          ? const _LoadingScreen()
          : !app.hasCompletedOnboarding
              ? const LanguageSelectionScreen()
              : !app.hasAcceptedLegal
                  ? const LegalConsentScreen()
                  : const DashboardScreen(),
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

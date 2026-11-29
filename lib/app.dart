
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_controller.dart';
import 'core/app_theme.dart';
import 'features/dashboard/dashboard_screen.dart';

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
      builder: (context, child) {
        return Directionality(
          textDirection: app.isRtl
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: child!,
        );
      },
      home: const DashboardScreen(),
    );
  }
}

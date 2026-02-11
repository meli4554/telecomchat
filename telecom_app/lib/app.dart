import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:telecom_app/core/constants/app_strings.dart';
import 'package:telecom_app/core/routing/app_router.dart';
import 'package:telecom_app/core/theme/app_theme.dart';

class TelecomChatApp extends ConsumerWidget {
  const TelecomChatApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}

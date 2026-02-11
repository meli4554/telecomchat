import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:telecom_app/core/providers/providers.dart';
import 'package:telecom_app/core/utils/date_formatter.dart';

Future<ProviderContainer> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize date formatting
  DateFormatter.init();

  // Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  // Create container with overrides
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
  );

  return container;
}

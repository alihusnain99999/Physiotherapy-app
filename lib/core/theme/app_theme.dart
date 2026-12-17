import 'package:material_ui/material_ui.dart';

import '../localization/app_language.dart';

/// Accessible Material 3 theme (SRDS Section 8.4 & 14.2) with crisp Urdu
/// typography support using Android's system Noto Naskh/Sans Arabic fallbacks.
class AppTheme {
  const AppTheme._();

  static ThemeData lightFor(AppLanguage language) {
    const seedColor = Color(0xFF0B6E6E);
    final isUrdu = language == AppLanguage.urdu;
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: Brightness.light,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(88, 48),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(88, 48),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );

    if (!isUrdu) return base;

    const urduFallbacks = <String>[
      'Noto Nastaliq Urdu',
      'Noto Naskh Arabic',
      'Noto Sans Arabic',
      'Roboto',
    ];

    TextStyle? enhanceUrdu(TextStyle? style) {
      if (style == null) return null;
      return style.copyWith(
        fontFamilyFallback: urduFallbacks,
        height: 1.55,
      );
    }

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        headlineSmall: enhanceUrdu(base.textTheme.headlineSmall),
        titleLarge: enhanceUrdu(base.textTheme.titleLarge),
        titleMedium: enhanceUrdu(base.textTheme.titleMedium),
        titleSmall: enhanceUrdu(base.textTheme.titleSmall),
        bodyLarge: enhanceUrdu(base.textTheme.bodyLarge),
        bodyMedium: enhanceUrdu(base.textTheme.bodyMedium),
        bodySmall: enhanceUrdu(base.textTheme.bodySmall),
        labelLarge: enhanceUrdu(base.textTheme.labelLarge),
      ),
    );
  }

  static ThemeData get light => lightFor(AppLanguage.english);
}

import 'package:flutter/widgets.dart';

/// Parses a stored language setting such as `de` or `pt_PT` (also `pt-PT`).
///
/// Most app languages are a bare language code; regional variants carry a
/// country code, which `Locale(tag)` alone would not split out.
Locale localeFromTag(String tag) {
  final parts = tag.split(RegExp('[_-]'));
  if (parts.length > 1 && parts[1].isNotEmpty) {
    return Locale(parts[0], parts[1].toUpperCase());
  }
  return Locale(parts[0]);
}

/// The stored form of [locale]: `de`, or `pt_PT` for a regional variant.
String localeTag(Locale locale) {
  final country = locale.countryCode;
  if (country == null || country.isEmpty) return locale.languageCode;
  return '${locale.languageCode}_$country';
}

/// The language used when none of the device languages is translated.
const Locale fallbackLocale = Locale('en');

/// Picks the app language from the device's preferred languages.
///
/// Flutter's default resolution falls back to the first supported locale
/// (Bulgarian) when no device language is translated, for example on a
/// Norwegian phone. This returns English in that case and otherwise defers
/// to [basicLocaleListResolution].
Locale resolveAppLocale(
  List<Locale>? preferredLocales,
  Iterable<Locale> supportedLocales,
) {
  final preferred = preferredLocales ?? const <Locale>[];
  final hasLanguageMatch = preferred.any(
    (p) => supportedLocales.any((s) => s.languageCode == p.languageCode),
  );
  if (!hasLanguageMatch) return fallbackLocale;
  return basicLocaleListResolution(preferred, supportedLocales);
}

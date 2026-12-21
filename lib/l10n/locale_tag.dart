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

/// Picks the app language from the system's preferred languages.
///
/// Flutter's own fallback is the first supported locale (bg), so English is
/// put first for system languages the app does not support.
Locale resolveAppLocale(List<Locale>? preferred, Iterable<Locale> supported) =>
    basicLocaleListResolution(preferred?.map(_bokmalForNorwegian).toList(), [
      const Locale('en'),
      ...supported,
    ]);

/// LA8DKA fork: some systems report Norwegian as the macrolanguage `no`
/// instead of `nb` (Bokmål); the app's Norwegian is Bokmål.
Locale _bokmalForNorwegian(Locale locale) => locale.languageCode == 'no'
    ? Locale('nb', locale.countryCode)
    : locale;

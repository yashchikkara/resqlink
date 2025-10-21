import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';

class LocalizationService {
  final Locale locale;
  Map<String, String> _localizedStrings = {};

  LocalizationService(this.locale);

  static LocalizationService of(BuildContext context) {
    final service = Localizations.of<LocalizationService>(context, LocalizationService);
    if (service == null) {
      throw FlutterError(
        'LocalizationService not found. '
            'Please ensure your MaterialApp includes:\n\n'
            'localizationsDelegates: [\n'
            '  LocalizationService.delegate,\n'
            '  GlobalMaterialLocalizations.delegate,\n'
            '  GlobalWidgetsLocalizations.delegate,\n'
            '],\n'
            'supportedLocales: LocalizationService.supportedLocales,\n',
      );
    }
    return service;
  }

  static const LocalizationsDelegate<LocalizationService> delegate = _AppLocalizationsDelegate();

  Future<bool> load() async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/localization/${locale.languageCode}.json',
      );
      final jsonMap = json.decode(jsonString) as Map<String, dynamic>;
      _localizedStrings = jsonMap.map((key, value) =>
          MapEntry(key, value.toString()),
      );
      return true;
    } catch (e) {
      _localizedStrings = {};
      debugPrint('Failed to load localization: $e');
      return false;
    }
  }

  String translate(String key) => _localizedStrings[key] ?? key;

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
  ];
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<LocalizationService> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      LocalizationService.supportedLocales.any((l) => l.languageCode == locale.languageCode);

  @override
  Future<LocalizationService> load(Locale locale) async {
    final localization = LocalizationService(locale);
    await localization.load();
    return localization;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;


}
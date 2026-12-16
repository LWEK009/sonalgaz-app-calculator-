import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class LocaleNotifier extends ChangeNotifier {
  static const String _localeKey = 'locale_code';
  final bool persistToHive;
  Locale _locale = const Locale('en');

  LocaleNotifier({this.persistToHive = true});

  Locale get locale => _locale;

  void loadSavedLocale({String boxName = 'taqa_session'}) {
    if (!persistToHive || !Hive.isBoxOpen(boxName)) return;
    final saved = Hive.box<dynamic>(boxName).get(_localeKey)?.toString();
    if (saved != null && ['en', 'fr', 'ar'].contains(saved)) {
      _locale = Locale(saved);
      notifyListeners();
    }
  }

  void setLocale(Locale locale) {
    if (_locale.languageCode != locale.languageCode) {
      _locale = locale;
      if (persistToHive && Hive.isBoxOpen('taqa_session')) {
        Hive.box<dynamic>('taqa_session').put(_localeKey, locale.languageCode);
      }
      notifyListeners();
    }
  }

  void cycle() {
    const langs = ['en', 'fr', 'ar'];
    final currentIndex = langs.indexOf(_locale.languageCode);
    final nextIndex = (currentIndex + 1) % langs.length;
    setLocale(Locale(langs[nextIndex]));
  }

  String get langLabel {
    switch (_locale.languageCode) {
      case 'fr':
        return 'FR';
      case 'ar':
        return 'ع';
      default:
        return 'EN';
    }
  }

  bool get isRtl => _locale.languageCode == 'ar';
}

class LocaleProvider extends InheritedNotifier<LocaleNotifier> {
  const LocaleProvider({
    super.key,
    required LocaleNotifier notifier,
    required super.child,
  }) : super(notifier: notifier);

  static LocaleNotifier of(BuildContext context) {
    final provider =
        context.dependOnInheritedWidgetOfExactType<LocaleProvider>();
    assert(provider != null, 'No LocaleProvider found in context');
    return provider!.notifier!;
  }
}

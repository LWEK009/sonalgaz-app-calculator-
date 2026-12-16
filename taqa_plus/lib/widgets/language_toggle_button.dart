import 'package:flutter/material.dart';
import '../locale_notifier.dart';

class LanguageToggleButton extends StatelessWidget {
  final bool compact;
  const LanguageToggleButton({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final localeNotifier = LocaleProvider.of(context);
    final langCode = localeNotifier.locale.languageCode;

    String displayLabel;
    switch (langCode) {
      case 'ar':
        displayLabel = 'عربي';
        break;
      case 'fr':
        displayLabel = 'FR';
        break;
      default:
        displayLabel = 'EN';
    }

    return GestureDetector(
      onTap: localeNotifier.cycle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.35),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language, color: Colors.white, size: 16),
            const SizedBox(width: 5),
            Text(
              displayLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

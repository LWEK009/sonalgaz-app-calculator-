import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app_colors.dart';
import 'l10n/app_localizations.dart';
import 'locale_notifier.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final authService = AuthService();
  await authService.init();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(TaqaPlusApp(authService: authService));
}

class TaqaPlusApp extends StatefulWidget {
  final AuthService? authService;

  const TaqaPlusApp({super.key, this.authService});

  @override
  State<TaqaPlusApp> createState() => _TaqaPlusAppState();
}

class _TaqaPlusAppState extends State<TaqaPlusApp> {
  final LocaleNotifier _localeNotifier = LocaleNotifier();
  late final AuthService _authService;
  late final bool _ownsAuthService;

  @override
  void initState() {
    super.initState();
    _ownsAuthService = widget.authService == null;
    _authService = widget.authService ?? AuthService();
    _localeNotifier.loadSavedLocale();
  }

  @override
  void dispose() {
    _localeNotifier.dispose();
    if (_ownsAuthService) {
      _authService.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthProvider(
      notifier: _authService,
      child: LocaleProvider(
        notifier: _localeNotifier,
        child: ListenableBuilder(
          listenable: _localeNotifier,
          builder: (context, _) {
            final isArabic = _localeNotifier.locale.languageCode == 'ar';
            final activeFont = isArabic ? 'NotoKufiArabic' : 'Ubuntu';
            final fallbackFonts =
                isArabic ? const ['Ubuntu'] : const ['NotoKufiArabic'];

            return MaterialApp(
              title: 'Taqa Plus',
              debugShowCheckedModeBanner: false,
              locale: _localeNotifier.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              builder: (context, child) {
                return Directionality(
                  textDirection: _localeNotifier.isRtl
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: child!,
                );
              },
              theme: ThemeData(
                colorScheme: ColorScheme.fromSeed(
                  seedColor: AppColors.cleanBlue,
                  primary: AppColors.cleanBlue,
                  secondary: AppColors.energyGreen,
                  surface: AppColors.surface,
                ),
                scaffoldBackgroundColor: AppColors.background,
                fontFamily: activeFont,
                fontFamilyFallback: fallbackFonts,
                useMaterial3: true,
                textTheme: const TextTheme(
                  headlineSmall: TextStyle(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: AppColors.textPrimary,
                  ),
                  titleLarge: TextStyle(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                    color: AppColors.textPrimary,
                  ),
                  titleMedium: TextStyle(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.1,
                    color: AppColors.textPrimary,
                  ),
                  bodyMedium: TextStyle(
                    height: 1.35,
                    color: AppColors.textPrimary,
                  ),
                  bodySmall: TextStyle(
                    height: 1.3,
                    color: AppColors.textSecondary,
                  ),
                ),
                appBarTheme: const AppBarTheme(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  iconTheme: IconThemeData(color: Colors.white),
                  titleTextStyle: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                snackBarTheme: SnackBarThemeData(
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: AppColors.techDarkBlue,
                  contentTextStyle: const TextStyle(color: Colors.white),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              home: const SplashScreen(),
            );
          },
        ),
      ),
    );
  }
}

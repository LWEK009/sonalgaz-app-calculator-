import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:taqa_plus/l10n/app_localizations.dart';
import 'package:taqa_plus/locale_notifier.dart';
import 'package:taqa_plus/screens/auth_screen.dart';
import 'package:taqa_plus/screens/main_nav_screen.dart';
import 'package:taqa_plus/screens/sijil_screen.dart';
import 'package:taqa_plus/services/auth_service.dart';
import 'package:taqa_plus/widgets/contact_us_dialog.dart';
import 'package:taqa_plus/widgets/profile_sheet.dart';

Widget _wrapWithProviders({
  required AuthService authService,
  required Widget child,
}) {
  final localeNotifier = LocaleNotifier(persistToHive: false);
  return AuthProvider(
    notifier: authService,
    child: LocaleProvider(
      notifier: localeNotifier,
      child: ListenableBuilder(
        listenable: localeNotifier,
        builder: (context, _) => MaterialApp(
          locale: localeNotifier.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: child,
        ),
      ),
    ),
  );
}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('taqa_hive_test_');
    Hive.init(tempDir.path);
  });

  tearDown(() async {
    await Hive.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('AuthService Hive persistence', () {
    test('register persists user and restores session after restart', () async {
      final auth1 = AuthService();
      await auth1.init();
      expect(auth1.isLoggedIn, isFalse);

      final res = await auth1.register(
        fullName: 'Amine Benali',
        email: 'amine@example.com',
        phone: '0550112233',
        password: 'secret123',
        address: 'Rue Didouche Mourad 14',
        city: 'Alger Centre',
        wilaya: 'Algiers',
        apartmentOrHouse: 'Bloc B, Apt 5',
        residenceType: 'apartment',
        meterNumber: 'PDL-1600-99',
        householdSize: 3,
      );

      expect(res.success, isTrue);
      expect(auth1.isLoggedIn, isTrue);
      expect(auth1.currentUser?.fullName, 'Amine Benali');
      expect(auth1.currentUser?.wilaya, 'Algiers');

      // Simulate closing & reopening the app with a fresh AuthService instance
      final auth2 = AuthService();
      await auth2.init();

      expect(auth2.isLoggedIn, isTrue);
      expect(auth2.currentUser?.email, 'amine@example.com');
      expect(auth2.currentUser?.address, 'Rue Didouche Mourad 14');
      expect(auth2.currentUser?.apartmentOrHouse, 'Bloc B, Apt 5');
      expect(auth2.currentUser?.meterNumber, 'PDL-1600-99');
    });

    test('login works with email or phone, and logout clears session', () async {
      final auth = AuthService();
      await auth.init();

      await auth.register(
        fullName: 'Sara Khelifi',
        email: 'sara@example.com',
        phone: '0661223344',
        password: 'mypassword',
        address: 'Cite 200 Logts',
        city: 'Es Senia',
        wilaya: 'Oran',
      );

      await auth.logout();
      expect(auth.isLoggedIn, isFalse);

      // Re-init after logout stays logged out
      final authAfterRestart = AuthService();
      await authAfterRestart.init();
      expect(authAfterRestart.isLoggedIn, isFalse);

      // Wrong password fails
      final badLogin = await authAfterRestart.login(
        identifier: 'sara@example.com',
        password: 'wrong',
      );
      expect(badLogin.success, isFalse);
      expect(badLogin.errorKey, 'authInvalidCredentials');

      // Login using phone number succeeds
      final phoneLogin = await authAfterRestart.login(
        identifier: '0661223344',
        password: 'mypassword',
      );
      expect(phoneLogin.success, isTrue);
      expect(authAfterRestart.currentUser?.email, 'sara@example.com');
    });

    test('updateProfile saves updated address and persists in Hive', () async {
      final auth = AuthService();
      await auth.init();

      await auth.register(
        fullName: 'Yacine Brahimi',
        email: 'yacine@example.com',
        phone: '0770123456',
        password: 'password1',
        address: 'Old Street',
        city: 'Setif',
        wilaya: 'Setif',
      );

      final updated = await auth.updateProfile(
        fullName: 'Yacine Brahimi',
        phone: '0770998877',
        address: 'New Boulevard 22',
        city: 'Hydra',
        wilaya: 'Algiers',
        apartmentOrHouse: 'Villa 8',
        residenceType: 'house',
        meterNumber: 'PDL-777',
        householdSize: 5,
      );

      expect(updated.success, isTrue);

      final authReloaded = AuthService();
      await authReloaded.init();
      expect(authReloaded.currentUser?.address, 'New Boulevard 22');
      expect(authReloaded.currentUser?.wilaya, 'Algiers');
      expect(authReloaded.currentUser?.residenceType, 'house');
      expect(authReloaded.currentUser?.householdSize, 5);
    });
  });

  group('AuthScreen & UserProfileScreen widgets', () {
    testWidgets('AuthScreen allows switching to Sign Up and registering',
        (tester) async {
      late AuthService auth;
      await tester.runAsync(() async {
        auth = AuthService();
        await auth.init();
      });

      await tester.pumpWidget(
        _wrapWithProviders(authService: auth, child: const AuthScreen()),
      );
      await tester.pump();

      expect(find.text('Log In'), findsWidgets);
      expect(find.text('Sign Up'), findsWidgets);

      // Switch to Sign Up mode
      await tester.tap(find.text('Sign Up').first);
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Home & Address Details'), findsOneWidget);
      expect(find.text('Create Account & Continue'), findsOneWidget);
    });

    testWidgets('MainNavScreen shows Account tab with user address info',
        (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      late AuthService auth;
      await tester.runAsync(() async {
        auth = AuthService();
        await auth.init();
        await auth.register(
          fullName: 'Karim Mansouri',
          email: 'karim@example.com',
          phone: '0555998877',
          password: 'password123',
          address: '12 Rue des Freres',
          city: 'Bab Ezzouar',
          wilaya: 'Algiers',
          apartmentOrHouse: 'Tower C, Apt 14',
          meterNumber: 'PDL-2026-42',
        );
      });

      await tester.pumpWidget(
        _wrapWithProviders(authService: auth, child: const MainNavScreen()),
      );
      await tester.pump();

      // HomeScreen should not display the Contact Us banner
      expect(find.text('Contact Us & Project Info'), findsNothing);

      // Verify navigation bar includes the Account tab
      expect(find.text('Account'), findsOneWidget);

      // Tap Account tab
      await tester.tap(find.text('Account'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('My Account'), findsOneWidget);
      expect(find.text('Karim Mansouri'), findsWidgets);
      expect(find.text('12 Rue des Freres'), findsOneWidget);
      expect(find.text('Bab Ezzouar • Algiers'), findsOneWidget);
      expect(find.text('Tower C, Apt 14'), findsOneWidget);
      expect(find.text('PDL-2026-42'), findsOneWidget);

      // Language selector & Contact Us banner are inside Account page
      await tester.drag(
          find.byType(SingleChildScrollView).last, const Offset(0, -650));
      await tester.pump();
      expect(find.text('Contact Us & Project Info'), findsOneWidget);
      await tester.tap(find.text('Français'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Mon Compte'), findsOneWidget);
    });

    testWidgets('SijilScreen renders without overflow on narrow phone',
        (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      late AuthService auth;
      await tester.runAsync(() async {
        auth = AuthService();
        await auth.init();
      });

      await tester.pumpWidget(
        _wrapWithProviders(authService: auth, child: const SijilScreen()),
      );
      await tester.pump();

      expect(find.byType(SijilScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ProfileSheet and ContactUsDialog show Owner & Developer toggle',
        (tester) async {
      late AuthService auth;
      await tester.runAsync(() async {
        auth = AuthService();
        await auth.init();
      });

      await tester.pumpWidget(
        _wrapWithProviders(
          authService: auth,
          child: const Scaffold(body: ProfileSheet()),
        ),
      );
      await tester.pump();

      expect(find.text('Souayeb Ouanassa Salssabile'), findsOneWidget);
      expect(find.text('Project Owner'), findsOneWidget);
      expect(find.text('hazemabdelouakil@gmail.com'), findsNothing);
      expect(find.text('Open Full Contact Card'), findsNothing);

      await tester.tap(find.text('Developer & Direct Contact'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Hazem Abdelouakil'), findsOneWidget);
      expect(find.text('hazemabdelouakil@gmail.com'), findsOneWidget);

      await tester.pumpWidget(
        _wrapWithProviders(
          authService: auth,
          child: const Scaffold(body: ContactUsDialog()),
        ),
      );
      await tester.pump();

      expect(find.text('Souayeb Ouanassa Salssabile'), findsOneWidget);
      expect(find.text('Project Owner'), findsOneWidget);
    });
  });
}

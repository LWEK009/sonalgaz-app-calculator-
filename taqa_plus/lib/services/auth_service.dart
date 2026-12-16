import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_model.dart';

/// Result object returned by [AuthService] operations.
class AuthResult {
  final bool success;
  final String? errorKey;
  final UserModel? user;

  const AuthResult({
    required this.success,
    this.errorKey,
    this.user,
  });

  factory AuthResult.ok(UserModel user) =>
      AuthResult(success: true, user: user);

  factory AuthResult.fail(String errorKey) =>
      AuthResult(success: false, errorKey: errorKey);
}

/// Manages user registration, login, persistent session, and profile updates
/// backed by local Hive storage.
class AuthService extends ChangeNotifier {
  static const String usersBoxName = 'taqa_users';
  static const String sessionBoxName = 'taqa_session';
  static const String _currentEmailKey = 'current_user_email';
  static const String _passwordSalt = 'taqa_plus_algeria_2026_salt';

  Box<dynamic>? _usersBox;
  Box<dynamic>? _sessionBox;
  UserModel? _currentUser;
  bool _initialized = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isInitialized => _initialized;

  /// Opens Hive boxes and restores any previously active user session.
  Future<void> init({
    String usersBox = usersBoxName,
    String sessionBox = sessionBoxName,
  }) async {
    _usersBox = await Hive.openBox<dynamic>(usersBox);
    _sessionBox = await Hive.openBox<dynamic>(sessionBox);
    _restoreSession();
    _initialized = true;
    notifyListeners();
  }

  void _restoreSession() {
    final savedEmail = _sessionBox?.get(_currentEmailKey)?.toString();
    if (savedEmail == null || savedEmail.isEmpty) {
      _currentUser = null;
      return;
    }
    final raw = _usersBox?.get(savedEmail.toLowerCase());
    if (raw is Map) {
      _currentUser = UserModel.fromMap(raw);
    } else {
      _currentUser = null;
      _sessionBox?.delete(_currentEmailKey);
    }
  }

  static String _hashPassword(String password) {
    final bytes = utf8.encode('$_passwordSalt::$password');
    return sha256.convert(bytes).toString();
  }

  /// Registers a new user in Hive and persists their logged-in session.
  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String address,
    required String city,
    required String wilaya,
    String apartmentOrHouse = '',
    String residenceType = 'apartment',
    String meterNumber = '',
    int householdSize = 4,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedPhone = phone.trim();

    if (fullName.trim().isEmpty ||
        normalizedEmail.isEmpty ||
        password.length < 6) {
      return AuthResult.fail('authInvalidInput');
    }

    if (_usersBox!.containsKey(normalizedEmail)) {
      return AuthResult.fail('authEmailExists');
    }

    // Prevent duplicate phone numbers across accounts when phone is provided.
    if (normalizedPhone.isNotEmpty && _findByPhone(normalizedPhone) != null) {
      return AuthResult.fail('authPhoneExists');
    }

    final user = UserModel(
      id: 'TQ-${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName.trim(),
      email: normalizedEmail,
      phone: normalizedPhone,
      passwordHash: _hashPassword(password),
      address: address.trim(),
      city: city.trim(),
      wilaya: wilaya.trim(),
      apartmentOrHouse: apartmentOrHouse.trim(),
      residenceType: residenceType,
      meterNumber: meterNumber.trim().isEmpty
          ? 'PDL-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}'
          : meterNumber.trim(),
      householdSize: householdSize.clamp(1, 20),
      createdAt: DateTime.now(),
    );

    await _usersBox!.put(normalizedEmail, user.toMap());
    await _sessionBox!.put(_currentEmailKey, normalizedEmail);
    _currentUser = user;
    notifyListeners();
    return AuthResult.ok(user);
  }

  /// Logs in using either email or phone number, persisting the session in Hive.
  Future<AuthResult> login({
    required String identifier,
    required String password,
  }) async {
    final cleanId = identifier.trim();
    if (cleanId.isEmpty || password.isEmpty) {
      return AuthResult.fail('authInvalidInput');
    }

    final normalizedEmail = cleanId.toLowerCase();
    UserModel? matched;

    final rawByEmail = _usersBox!.get(normalizedEmail);
    if (rawByEmail is Map) {
      matched = UserModel.fromMap(rawByEmail);
    } else {
      matched = _findByPhone(cleanId);
    }

    if (matched == null) {
      return AuthResult.fail('authInvalidCredentials');
    }

    if (matched.passwordHash != _hashPassword(password)) {
      return AuthResult.fail('authInvalidCredentials');
    }

    await _sessionBox!.put(_currentEmailKey, matched.email.toLowerCase());
    _currentUser = matched;
    notifyListeners();
    return AuthResult.ok(matched);
  }

  UserModel? _findByPhone(String phone) {
    final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '');
    for (final value in _usersBox!.values) {
      if (value is Map) {
        final candidate = UserModel.fromMap(value);
        if (candidate.phone.replaceAll(RegExp(r'\s+'), '') == cleanPhone &&
            cleanPhone.isNotEmpty) {
          return candidate;
        }
      }
    }
    return null;
  }

  /// Updates the logged-in user's personal, address, and meter information.
  Future<AuthResult> updateProfile({
    required String fullName,
    required String phone,
    required String address,
    required String city,
    required String wilaya,
    required String apartmentOrHouse,
    required String residenceType,
    required String meterNumber,
    required int householdSize,
  }) async {
    if (_currentUser == null) {
      return AuthResult.fail('authNotLoggedIn');
    }
    if (fullName.trim().isEmpty) {
      return AuthResult.fail('authInvalidInput');
    }

    final updated = _currentUser!.copyWith(
      fullName: fullName.trim(),
      phone: phone.trim(),
      address: address.trim(),
      city: city.trim(),
      wilaya: wilaya.trim(),
      apartmentOrHouse: apartmentOrHouse.trim(),
      residenceType: residenceType,
      meterNumber: meterNumber.trim().isEmpty
          ? _currentUser!.meterNumber
          : meterNumber.trim(),
      householdSize: householdSize.clamp(1, 20),
    );

    await _usersBox!.put(updated.email.toLowerCase(), updated.toMap());
    _currentUser = updated;
    notifyListeners();
    return AuthResult.ok(updated);
  }

  /// Changes the logged-in user's password after verifying [currentPassword].
  Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_currentUser == null) {
      return AuthResult.fail('authNotLoggedIn');
    }
    if (_currentUser!.passwordHash != _hashPassword(currentPassword)) {
      return AuthResult.fail('authWrongPassword');
    }
    if (newPassword.length < 6) {
      return AuthResult.fail('authPasswordShort');
    }

    final updated = _currentUser!.copyWith(
      passwordHash: _hashPassword(newPassword),
    );
    await _usersBox!.put(updated.email.toLowerCase(), updated.toMap());
    _currentUser = updated;
    notifyListeners();
    return AuthResult.ok(updated);
  }

  /// Logs out the current user by clearing the Hive session key.
  Future<void> logout() async {
    await _sessionBox?.delete(_currentEmailKey);
    _currentUser = null;
    notifyListeners();
  }
}

/// InheritedNotifier exposing [AuthService] down the widget tree.
class AuthProvider extends InheritedNotifier<AuthService> {
  const AuthProvider({
    super.key,
    required AuthService notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AuthService of(BuildContext context) {
    final provider =
        context.dependOnInheritedWidgetOfExactType<AuthProvider>();
    assert(provider != null, 'No AuthProvider found in context');
    return provider!.notifier!;
  }
}

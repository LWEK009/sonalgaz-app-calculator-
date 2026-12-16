import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../app_colors.dart';
import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../widgets/language_toggle_button.dart';
import '../widgets/taqa_logo.dart';
import 'main_nav_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isSubmitting = false;
  String? _errorKey;

  final _loginFormKey = GlobalKey<FormState>();
  final _signupFormKey = GlobalKey<FormState>();

  // Login controllers
  final _loginIdController = TextEditingController();
  final _loginPasswordController = TextEditingController();

  // Signup controllers
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _wilayaController = TextEditingController();
  final _apartmentController = TextEditingController();
  final _meterController = TextEditingController();

  String _residenceType = 'apartment';
  int _householdSize = 4;

  @override
  void dispose() {
    _loginIdController.dispose();
    _loginPasswordController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _wilayaController.dispose();
    _apartmentController.dispose();
    _meterController.dispose();
    super.dispose();
  }

  void _switchMode(bool toLogin) {
    if (_isLogin == toLogin) return;
    setState(() {
      _isLogin = toLogin;
      _errorKey = null;
    });
  }

  Future<void> _submitLogin() async {
    FocusScope.of(context).unfocus();
    if (!(_loginFormKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSubmitting = true;
      _errorKey = null;
    });

    final auth = AuthProvider.of(context);
    final result = await auth.login(
      identifier: _loginIdController.text,
      password: _loginPasswordController.text,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.success) {
      _goToHome();
    } else {
      setState(() => _errorKey = result.errorKey);
    }
  }

  Future<void> _submitSignup() async {
    FocusScope.of(context).unfocus();
    if (!(_signupFormKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSubmitting = true;
      _errorKey = null;
    });

    final auth = AuthProvider.of(context);
    final result = await auth.register(
      fullName: _fullNameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      password: _passwordController.text,
      address: _streetController.text,
      city: _cityController.text,
      wilaya: _wilayaController.text,
      apartmentOrHouse: _apartmentController.text,
      residenceType: _residenceType,
      meterNumber: _meterController.text,
      householdSize: _householdSize,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.success) {
      _goToHome();
    } else {
      setState(() => _errorKey = result.errorKey);
    }
  }

  void _goToHome() {
    final l = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l.get('authWelcomeToast')),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.techDarkBlue,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const MainNavScreen(),
        transitionDuration: const Duration(milliseconds: 450),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: anim,
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildTopHeader(l),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(30)),
                  ),
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildModeSwitcher(l),
                        const SizedBox(height: 18),
                        if (_errorKey != null) ...[
                          _buildErrorBanner(l.get(_errorKey!)),
                          const SizedBox(height: 14),
                        ],
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 320),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, anim) {
                            final slide = Tween<Offset>(
                              begin: const Offset(0, 0.03),
                              end: Offset.zero,
                            ).animate(anim);
                            return FadeTransition(
                              opacity: anim,
                              child: SlideTransition(
                                position: slide,
                                child: child,
                              ),
                            );
                          },
                          child: _isLogin
                              ? _buildLoginForm(l)
                              : _buildSignupForm(l),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader(AppLocalizations l) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
      child: Column(
        children: [
          Row(
            children: [
              const TaqaLogo(size: 48, showGlow: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.get('appName'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                    Text(
                      l.get('appSubtitle'),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const LanguageToggleButton(),
            ],
          ),
          const SizedBox(height: 18),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isLogin
                      ? l.get('authWelcomeBack')
                      : l.get('authCreateAccount'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isLogin
                      ? l.get('authLoginSubtitle')
                      : l.get('authSignupSubtitle'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeSwitcher(AppLocalizations l) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.cleanBlue.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.techDarkBlue.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildModeTab(
              label: l.get('authTabLogin'),
              icon: Iconsax.login,
              selected: _isLogin,
              onTap: () => _switchMode(true),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _buildModeTab(
              label: l.get('authTabSignup'),
              icon: Iconsax.user_add,
              selected: !_isLogin,
              onTap: () => _switchMode(false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeTab({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.primaryGradient : null,
          borderRadius: BorderRadius.circular(14),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.cleanBlue.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.textSecondary,
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.offline.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.offline.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(Iconsax.warning_2, color: AppColors.offline, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.offline,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm(AppLocalizations l) {
    return Form(
      key: _loginFormKey,
      child: Column(
        key: const ValueKey('login_form'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCardWrapper(
            child: Column(
              children: [
                _buildField(
                  controller: _loginIdController,
                  label: l.get('authEmailOrPhone'),
                  hint: l.get('authEmailOrPhoneHint'),
                  icon: Iconsax.user,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l.get('authRequiredField')
                      : null,
                ),
                const SizedBox(height: 14),
                _buildField(
                  controller: _loginPasswordController,
                  label: l.get('authPassword'),
                  hint: l.get('authPasswordHint'),
                  icon: Iconsax.lock,
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Iconsax.eye_slash : Iconsax.eye,
                      size: 19,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  validator: (v) => (v == null || v.isEmpty)
                      ? l.get('authRequiredField')
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _buildHiveBadge(l),
          const SizedBox(height: 20),
          _buildGradientSubmitButton(
            label: l.get('authLoginBtn'),
            icon: Iconsax.login_1,
            onPressed: _isSubmitting ? null : _submitLogin,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l.get('authNoAccountPrompt'),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              GestureDetector(
                onTap: () => _switchMode(false),
                child: Text(
                  l.get('authTabSignup'),
                  style: const TextStyle(
                    color: AppColors.cleanBlueDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSignupForm(AppLocalizations l) {
    return Form(
      key: _signupFormKey,
      child: Column(
        key: const ValueKey('signup_form'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Personal & Login Info Card
          _buildCardWrapper(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(
                  Iconsax.user_octagon,
                  l.get('userPersonalInfo'),
                  AppColors.cleanBlue,
                ),
                const SizedBox(height: 14),
                _buildField(
                  controller: _fullNameController,
                  label: l.get('authFullName'),
                  hint: l.get('authFullNameHint'),
                  icon: Iconsax.user,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l.get('authRequiredField')
                      : null,
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _emailController,
                  label: l.get('authEmail'),
                  hint: l.get('authEmailHint'),
                  icon: Iconsax.sms,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return l.get('authRequiredField');
                    }
                    if (!v.contains('@') || !v.contains('.')) {
                      return l.get('authInvalidEmail');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _phoneController,
                  label: l.get('authPhone'),
                  hint: l.get('authPhoneHint'),
                  icon: Iconsax.call,
                  keyboardType: TextInputType.phone,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l.get('authRequiredField')
                      : null,
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _passwordController,
                  label: l.get('authPassword'),
                  hint: l.get('authPasswordHint'),
                  icon: Iconsax.lock,
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Iconsax.eye_slash : Iconsax.eye,
                      size: 19,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return l.get('authRequiredField');
                    }
                    if (v.length < 6) {
                      return l.get('authPasswordShort');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _confirmPasswordController,
                  label: l.get('authConfirmPassword'),
                  hint: l.get('authPasswordHint'),
                  icon: Iconsax.lock_1,
                  obscureText: _obscureConfirm,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirm ? Iconsax.eye_slash : Iconsax.eye,
                      size: 19,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                  validator: (v) {
                    if (v != _passwordController.text) {
                      return l.get('authPasswordMismatch');
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Address & Home Info Card
          _buildCardWrapper(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(
                  Iconsax.location,
                  l.get('authAddressSection'),
                  AppColors.energyGreenDark,
                ),
                const SizedBox(height: 14),
                Text(
                  l.get('authResidenceType'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildResidenceChip(
                        'apartment', l.get('resApartment'), Iconsax.building),
                    const SizedBox(width: 8),
                    _buildResidenceChip(
                        'house', l.get('resHouse'), Iconsax.home_2),
                    const SizedBox(width: 8),
                    _buildResidenceChip(
                        'commercial', l.get('resCommercial'), Iconsax.shop),
                  ],
                ),
                const SizedBox(height: 14),
                _buildField(
                  controller: _streetController,
                  label: l.get('authStreetAddress'),
                  hint: l.get('authStreetAddressHint'),
                  icon: Iconsax.map_1,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l.get('authRequiredField')
                      : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildField(
                        controller: _cityController,
                        label: l.get('authCity'),
                        hint: l.get('authCityHint'),
                        icon: Iconsax.buildings,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? l.get('authRequiredField')
                            : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildField(
                        controller: _wilayaController,
                        label: l.get('authWilaya'),
                        hint: l.get('authWilayaHint'),
                        icon: Iconsax.gps,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? l.get('authRequiredField')
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _apartmentController,
                  label: l.get('authApartment'),
                  hint: l.get('authApartmentHint'),
                  icon: Iconsax.building_3,
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _meterController,
                  label: l.get('authMeterOptional'),
                  hint: l.get('authMeterHint'),
                  icon: Iconsax.flash_1,
                ),
                const SizedBox(height: 14),
                _buildHouseholdStepper(l),
              ],
            ),
          ),

          const SizedBox(height: 14),
          _buildHiveBadge(l),
          const SizedBox(height: 18),
          _buildGradientSubmitButton(
            label: l.get('authSignupBtn'),
            icon: Iconsax.user_tick,
            onPressed: _isSubmitting ? null : _submitSignup,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l.get('authHasAccountPrompt'),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              GestureDetector(
                onTap: () => _switchMode(true),
                child: Text(
                  l.get('authTabLogin'),
                  style: const TextStyle(
                    color: AppColors.cleanBlueDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardWrapper({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.cleanBlue.withValues(alpha: 0.18),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.techDarkBlue.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSectionHeader(IconData icon, String title, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildResidenceChip(String value, String label, IconData icon) {
    final selected = _residenceType == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _residenceType = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.cleanBlue.withValues(alpha: 0.14)
                : AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AppColors.cleanBlue
                  : AppColors.textSecondary.withValues(alpha: 0.2),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 18,
                color: selected
                    ? AppColors.cleanBlueDark
                    : AppColors.textSecondary,
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    color: selected
                        ? AppColors.techDarkBlue
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHouseholdStepper(AppLocalizations l) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.cleanBlue.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          const Icon(Iconsax.people, color: AppColors.cleanBlueDark, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l.get('authHouseholdSize'),
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: _householdSize > 1
                ? () => setState(() => _householdSize--)
                : null,
            icon: const Icon(Iconsax.minus_cirlce, size: 20),
            color: AppColors.techDarkBlue,
          ),
          Text(
            '$_householdSize',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.techDarkBlue,
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: _householdSize < 20
                ? () => setState(() => _householdSize++)
                : null,
            icon: const Icon(Iconsax.add_circle, size: 20),
            color: AppColors.cleanBlueDark,
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: TextStyle(
          color: AppColors.textSecondary.withValues(alpha: 0.55),
          fontSize: 12.5,
        ),
        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
        prefixIcon: Icon(icon, color: AppColors.cleanBlueDark, size: 19),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: AppColors.background,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: AppColors.cleanBlue.withValues(alpha: 0.25),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: AppColors.cleanBlue.withValues(alpha: 0.22),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.cleanBlue,
            width: 1.6,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.offline),
        ),
      ),
    );
  }

  Widget _buildHiveBadge(AppLocalizations l) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.energyGreen.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Iconsax.shield_tick,
            color: AppColors.energyGreenDark,
            size: 17,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l.get('authStayLoggedIn'),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradientSubmitButton({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.cleanBlue.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _isSubmitting
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import '../app_colors.dart';
import '../l10n/app_localizations.dart';

class ProfileSheet extends StatefulWidget {
  const ProfileSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ProfileSheet(),
    );
  }

  @override
  State<ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends State<ProfileSheet>
    with SingleTickerProviderStateMixin {
  bool _pushNotifications = true;
  bool _ecoMode = false;
  bool _cloudSync = true;
  bool _showDeveloper = false;
  late final AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.86,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          // Drag handle
          const SizedBox(height: 12),
          Container(
            width: 46,
            height: 4.5,
            decoration: BoxDecoration(
              color: AppColors.cleanBlue.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 14),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(13),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.cleanBlue.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(Iconsax.cpu_setting,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l.get('profileTitle'),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.cleanBlue.withValues(alpha: 0.2),
                    ),
                  ),
                  child: IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.close_rounded,
                        color: AppColors.textSecondary, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),
          Divider(
            height: 1,
            color: AppColors.cleanBlue.withValues(alpha: 0.14),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
              child: Column(
                children: [
                  // Animated Project Owner Hero Card (Souayeb Ouanassa Salssabile)
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOutCubic,
                    builder: (context, t, child) => Opacity(
                      opacity: t,
                      child: Transform.translate(
                        offset: Offset(0, 16 * (1 - t)),
                        child: child,
                      ),
                    ),
                    child: _buildOwnerHeroCard(l),
                  ),

                  const SizedBox(height: 14),

                  // Developer Button & Collapsible Developer Contact Section
                  _buildDeveloperButton(l),

                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    child: _showDeveloper
                        ? AnimatedOpacity(
                            opacity: _showDeveloper ? 1 : 0,
                            duration: const Duration(milliseconds: 220),
                            child: _buildDeveloperCard(context, l),
                          )
                        : const SizedBox.shrink(),
                  ),

                  const SizedBox(height: 18),

                  // Hardware & Simulation Meter Card
                  _buildHardwareSpecsCard(l),

                  const SizedBox(height: 18),

                  // Simulation Settings
                  _buildSimulationPreferencesCard(l),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOwnerHeroCard(AppLocalizations l) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.splashGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.techDarkBlue.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Subtle ambient background glow circles
          Positioned(
            top: -35,
            right: -30,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.cleanBlue.withValues(alpha: 0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -45,
            left: -30,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.energyGreen.withValues(alpha: 0.08),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                // Pulsing Halo Avatar
                AnimatedBuilder(
                  animation: _glowController,
                  builder: (context, child) {
                    final pulse = _glowController.value;
                    return Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.primaryGradient,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.cleanBlue
                                .withValues(alpha: 0.35 + pulse * 0.25),
                            blurRadius: 16 + pulse * 10,
                            spreadRadius: 2 + pulse * 3,
                          ),
                        ],
                      ),
                      child: child,
                    );
                  },
                  child: const Center(
                    child: Icon(
                      Iconsax.crown_1,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Owner Name
                Text(
                  l.get('ownerName'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l.get('projectOwner'),
                  style: const TextStyle(
                    color: AppColors.energyGreenLight,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 14),

                // Academic Project Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Iconsax.award,
                          color: AppColors.cleanBlueLight, size: 17),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l.get('academicProject'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Compact Tech Pills
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    _buildTechPill('ESP32', Iconsax.cpu),
                    _buildTechPill('ADE7953', Iconsax.activity),
                    _buildTechPill('Sonelgaz 54M', Iconsax.flash_1),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTechPill(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cleanBlue.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.cleanBlueLight),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeveloperButton(AppLocalizations l) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          side: BorderSide(
            color: _showDeveloper
                ? AppColors.techDarkBlue
                : AppColors.cleanBlue.withValues(alpha: 0.45),
            width: 1.3,
          ),
          backgroundColor: _showDeveloper ? AppColors.cardBg : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          foregroundColor:
              _showDeveloper ? AppColors.techDarkBlue : AppColors.cleanBlueDark,
        ),
        onPressed: () {
          HapticFeedback.selectionClick();
          setState(() => _showDeveloper = !_showDeveloper);
        },
        icon: Icon(
          _showDeveloper ? Iconsax.eye_slash : Iconsax.code_1,
          size: 19,
        ),
        label: Text(
          _showDeveloper ? l.get('hideDevInfo') : l.get('showDevInfo'),
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildDeveloperCard(BuildContext context, AppLocalizations l) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.cleanBlue.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.cleanBlue.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: AppColors.darkGradient,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(Iconsax.code_circle,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.get('appMadeBy'),
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cleanBlueDark,
                      ),
                    ),
                    Text(
                      l.get('devName'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      l.get('leadDev'),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          _buildContactRow(
            context,
            l,
            Iconsax.call,
            '0562181496',
            l.get('phoneNumber'),
            AppColors.cleanBlue,
            () {
              Clipboard.setData(const ClipboardData(text: '0562181496'));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l.get('phoneCopied'))),
              );
            },
          ),
          const Divider(height: 14),
          _buildContactRow(
            context,
            l,
            Iconsax.sms,
            'hazemabdelouakil@gmail.com',
            l.get('emailAddress'),
            AppColors.energyGreenDark,
            () {
              Clipboard.setData(
                  const ClipboardData(text: 'hazemabdelouakil@gmail.com'));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l.get('emailCopied'))),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHardwareSpecsCard(AppLocalizations l) {
    final specs = [
      (
        Iconsax.cpu,
        AppColors.cleanBlueDark,
        l.get('mcuUnit'),
        'ESP32 Dual-Core (Wi-Fi + BLE)',
      ),
      (
        Iconsax.activity,
        AppColors.energyGreenDark,
        l.get('energyIc'),
        'Analog Devices ADE7953 Polyphase',
      ),
      (
        Iconsax.flash_circle,
        AppColors.cleanBlue,
        l.get('currentSensor'),
        'Split-Core CT (100A/50mA)',
      ),
      (
        Iconsax.toggle_on_circle,
        AppColors.techDarkBlue,
        l.get('contactorRelay'),
        'Electromagnetic 40A Contactor',
      ),
      (
        Iconsax.receipt_2,
        AppColors.energyGreenDark,
        l.get('tariffStructure'),
        'Sonelgaz 4-Tier System (DZD)',
      ),
      (
        Iconsax.global,
        AppColors.cleanBlueDark,
        l.get('gridStandard'),
        'Algeria (230V 50Hz AC)',
      ),
      (
        Iconsax.coin_1,
        AppColors.techDarkBlue,
        l.get('currency'),
        l.get('locationValue'),
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cleanBlue.withValues(alpha: 0.16)),
        boxShadow: [
          BoxShadow(
            color: AppColors.techDarkBlue.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.cleanBlue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Iconsax.cpu_setting,
                    color: AppColors.cleanBlueDark, size: 17),
              ),
              const SizedBox(width: 10),
              Text(
                l.get('hardwareSpecs'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...specs.asMap().entries.map((entry) {
            final idx = entry.key;
            final item = entry.value;
            return Column(
              children: [
                _buildSpecRow(item.$1, item.$2, item.$3, item.$4),
                if (idx < specs.length - 1)
                  Divider(
                    height: 12,
                    color: Colors.grey.shade100,
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSimulationPreferencesCard(AppLocalizations l) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cleanBlue.withValues(alpha: 0.16)),
        boxShadow: [
          BoxShadow(
            color: AppColors.techDarkBlue.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.energyGreen.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Iconsax.setting_2,
                    color: AppColors.energyGreenDark, size: 17),
              ),
              const SizedBox(width: 10),
              Text(
                l.get('simPreferences'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildSwitchRow(
            Iconsax.notification_bing,
            AppColors.cleanBlueDark,
            l.get('pushNotif'),
            l.get('pushNotifSub'),
            _pushNotifications,
            (v) => setState(() => _pushNotifications = v),
          ),
          const Divider(height: 16),
          _buildSwitchRow(
            Iconsax.shield_tick,
            AppColors.energyGreenDark,
            l.get('ecoMode'),
            l.get('ecoModeSub'),
            _ecoMode,
            (v) => setState(() => _ecoMode = v),
          ),
          const Divider(height: 16),
          _buildSwitchRow(
            Iconsax.cloud_connection,
            AppColors.techDarkBlue,
            l.get('cloudSync'),
            l.get('cloudSyncSub'),
            _cloudSync,
            (v) => setState(() => _cloudSync = v),
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow(
    BuildContext context,
    AppLocalizations l,
    IconData icon,
    String value,
    String label,
    Color color,
    VoidCallback onCopy,
  ) {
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
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Iconsax.copy, size: 16, color: AppColors.cleanBlue),
          onPressed: onCopy,
          tooltip: l.get('copy'),
        ),
      ],
    );
  }

  Widget _buildSpecRow(
      IconData icon, Color color, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 14),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style:
                  const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchRow(
    IconData icon,
    Color color,
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 17),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.cleanBlue,
        ),
      ],
    );
  }
}

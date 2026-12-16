import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import '../app_colors.dart';
import '../l10n/app_localizations.dart';
import '../locale_notifier.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../widgets/contact_us_dialog.dart';
import '../widgets/profile_sheet.dart';
import 'auth_screen.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  String _residenceLabel(AppLocalizations l, String type) {
    switch (type) {
      case 'house':
        return l.get('resHouse');
      case 'commercial':
        return l.get('resCommercial');
      default:
        return l.get('resApartment');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final auth = AuthProvider.of(context);
    final user = auth.currentUser;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, l, user),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: user == null
                      ? _buildSignedOutFallback(context, l)
                      : SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildHeroCard(context, l, user),
                              const SizedBox(height: 16),
                              _buildAddressCard(context, l, user),
                              const SizedBox(height: 16),
                              _buildPersonalInfoCard(context, l, user),
                              const SizedBox(height: 16),
                              _buildMeterCard(context, l, user),
                              const SizedBox(height: 16),
                              _buildLanguageCard(context, l),
                              const SizedBox(height: 16),
                              _buildContactBanner(context, l),
                              const SizedBox(height: 16),
                              _buildActionsCard(context, l, user),
                              const SizedBox(height: 18),
                              _buildLogoutButton(context, l),
                              const SizedBox(height: 12),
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

  Widget _buildHeader(
      BuildContext context, AppLocalizations l, UserModel? user) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Iconsax.user_octagon,
                color: Colors.white, size: 21),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l.get('userPageTitle'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                Text(
                  l.get('userPageSubtitle'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          if (user != null) ...[
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25),
                ),
              ),
              child: IconButton(
                icon: const Icon(Iconsax.edit_2, color: Colors.white, size: 19),
                tooltip: l.get('userEditProfile'),
                onPressed: () => _showEditProfileSheet(context, user),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSignedOutFallback(BuildContext context, AppLocalizations l) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Iconsax.user_remove,
                size: 54, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            Text(
              l.get('authNotLoggedIn'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const AuthScreen()),
                (_) => false,
              ),
              child: Text(l.get('authTabLogin')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCard(
      BuildContext context, AppLocalizations l, UserModel user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.darkGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.techDarkBlue.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Glowing Avatar with initials
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.cleanBlue.withValues(alpha: 0.45),
                      blurRadius: 16,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    user.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      user.email,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.energyGreen.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.energyGreen.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Iconsax.shield_tick,
                            color: AppColors.energyGreen,
                            size: 13,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            l.get('userVerifiedBadge'),
                            style: const TextStyle(
                              color: AppColors.energyGreenLight,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.12),
              ),
            ),
            child: Row(
              children: [
                _buildHeroStat(
                  Iconsax.gps,
                  user.wilaya.isEmpty ? '—' : user.wilaya,
                  l.get('authWilaya'),
                  AppColors.cleanBlue,
                ),
                _buildVerticalDivider(),
                _buildHeroStat(
                  Iconsax.home_2,
                  _residenceLabel(l, user.residenceType),
                  l.get('authResidenceType'),
                  AppColors.energyGreen,
                ),
                _buildVerticalDivider(),
                _buildHeroStat(
                  Iconsax.people,
                  '${user.householdSize} ${l.get('userPeople')}',
                  l.get('authHouseholdSize'),
                  AppColors.cleanBlueLight,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      width: 1,
      height: 32,
      color: Colors.white.withValues(alpha: 0.15),
    );
  }

  Widget _buildHeroStat(
      IconData icon, String value, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 17),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 9.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard(
      BuildContext context, AppLocalizations l, UserModel user) {
    return _buildSectionCard(
      icon: Iconsax.location,
      iconColor: AppColors.energyGreenDark,
      title: l.get('userResidenceAddress'),
      trailing: TextButton.icon(
        onPressed: () => _showEditProfileSheet(context, user),
        icon: const Icon(Iconsax.edit_2, size: 15),
        label: Text(l.get('userEditProfile').split(' ').first),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.cleanBlueDark,
          visualDensity: VisualDensity.compact,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.cleanBlue.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                const Icon(Iconsax.location_tick,
                    color: AppColors.cleanBlueDark, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.get('userFullAddress'),
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.formattedAddress.isEmpty
                            ? '—'
                            : user.formattedAddress,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            Iconsax.map_1,
            l.get('userStreet'),
            user.address.isEmpty ? '—' : user.address,
            AppColors.cleanBlue,
          ),
          const Divider(height: 16),
          _buildInfoRow(
            Iconsax.gps,
            l.get('userCityWilaya'),
            [user.city, user.wilaya].where((e) => e.isNotEmpty).join(' • '),
            AppColors.energyGreenDark,
          ),
          const Divider(height: 16),
          _buildInfoRow(
            Iconsax.building_3,
            l.get('userBuildingApt'),
            user.apartmentOrHouse.isEmpty ? '—' : user.apartmentOrHouse,
            AppColors.techDarkBlue,
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard(
      BuildContext context, AppLocalizations l, UserModel user) {
    final created =
        '${user.createdAt.year}-${user.createdAt.month.toString().padLeft(2, '0')}-${user.createdAt.day.toString().padLeft(2, '0')}';

    return _buildSectionCard(
      icon: Iconsax.user,
      iconColor: AppColors.cleanBlueDark,
      title: l.get('userPersonalInfo'),
      child: Column(
        children: [
          _buildCopyableRow(
            context,
            l,
            Iconsax.call,
            l.get('phoneNumber'),
            user.phone.isEmpty ? '—' : user.phone,
            AppColors.cleanBlue,
            l.get('phoneCopied'),
          ),
          const Divider(height: 16),
          _buildCopyableRow(
            context,
            l,
            Iconsax.sms,
            l.get('emailAddress'),
            user.email,
            AppColors.energyGreenDark,
            l.get('emailCopied'),
          ),
          const Divider(height: 16),
          _buildInfoRow(
            Iconsax.calendar_1,
            l.get('userMemberSince'),
            created,
            AppColors.techDarkBlue,
          ),
        ],
      ),
    );
  }

  Widget _buildMeterCard(
      BuildContext context, AppLocalizations l, UserModel user) {
    return _buildSectionCard(
      icon: Iconsax.flash_1,
      iconColor: AppColors.cleanBlue,
      title: l.get('userMeterInfo'),
      child: Column(
        children: [
          _buildCopyableRow(
            context,
            l,
            Iconsax.receipt_2,
            l.get('userMeterId'),
            user.meterNumber,
            AppColors.techDarkBlue,
            l.get('copied'),
          ),
          const Divider(height: 16),
          _buildInfoRow(
            Iconsax.coin_1,
            l.get('userTariffPlan'),
            l.get('userTariffPlanValue'),
            AppColors.energyGreenDark,
          ),
          const Divider(height: 16),
          _buildInfoRow(
            Iconsax.cpu,
            l.get('userConnectedDevice'),
            'ESP32 • ADE7953 • 192.168.1.42',
            AppColors.cleanBlueDark,
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageCard(BuildContext context, AppLocalizations l) {
    final localeNotifier = LocaleProvider.of(context);
    final currentCode = localeNotifier.locale.languageCode;
    final options = [
      ('en', 'English', 'EN'),
      ('fr', 'Français', 'FR'),
      ('ar', 'العربية', 'AR'),
    ];

    return _buildSectionCard(
      icon: Iconsax.global,
      iconColor: AppColors.cleanBlueDark,
      title: l.get('languageSelectorTitle'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.get('languageSelectorSub'),
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: options.map((opt) {
              final selected = currentCode == opt.$1;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    localeNotifier.setLocale(Locale(opt.$1));
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      gradient: selected ? AppColors.primaryGradient : null,
                      color: selected ? null : AppColors.background,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: selected
                            ? Colors.transparent
                            : AppColors.cleanBlue.withValues(alpha: 0.22),
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color:
                                    AppColors.cleanBlue.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      children: [
                        Text(
                          opt.$3,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: selected
                                ? Colors.white.withValues(alpha: 0.85)
                                : AppColors.cleanBlueDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            opt.$2,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildContactBanner(BuildContext context, AppLocalizations l) {
    return GestureDetector(
      onTap: () => ContactUsDialog.show(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.cleanBlue.withValues(alpha: 0.32),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.24),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(Iconsax.call_calling,
                  color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.get('contactBannerTitle'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l.get('contactBannerSub'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsCard(
      BuildContext context, AppLocalizations l, UserModel user) {
    return _buildSectionCard(
      icon: Iconsax.setting_2,
      iconColor: AppColors.techDarkBlue,
      title: l.get('userAccountActions'),
      child: Column(
        children: [
          _buildActionTile(
            icon: Iconsax.user_edit,
            color: AppColors.cleanBlueDark,
            title: l.get('userEditProfile'),
            subtitle: l.get('userEditProfileSub'),
            onTap: () => _showEditProfileSheet(context, user),
          ),
          const Divider(height: 14),
          _buildActionTile(
            icon: Iconsax.lock,
            color: AppColors.energyGreenDark,
            title: l.get('userChangePassword'),
            subtitle: l.get('userChangePasswordSub'),
            onTap: () => _showChangePasswordDialog(context),
          ),
          const Divider(height: 14),
          _buildActionTile(
            icon: Iconsax.cpu_setting,
            color: AppColors.techDarkBlue,
            title: l.get('userSystemSpecs'),
            subtitle: l.get('userSystemSpecsSub'),
            onTap: () => ProfileSheet.show(context),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, AppLocalizations l) {
    return OutlinedButton.icon(
      onPressed: () => _confirmLogout(context, l),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.offline,
        backgroundColor: AppColors.offline.withValues(alpha: 0.06),
        side: BorderSide(color: AppColors.offline.withValues(alpha: 0.4)),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      icon: const Icon(Iconsax.logout, size: 20),
      label: Text(
        l.get('userLogout'),
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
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
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 17),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.5,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoRow(
      IconData icon, String label, String value, Color color) {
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
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value.isEmpty ? '—' : value,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCopyableRow(
    BuildContext context,
    AppLocalizations l,
    IconData icon,
    String label,
    String value,
    Color color,
    String copiedMessage,
  ) {
    return Row(
      children: [
        Expanded(child: _buildInfoRow(icon, label, value, color)),
        if (value != '—' && value.isNotEmpty)
          IconButton(
            icon: const Icon(Iconsax.copy, size: 16, color: AppColors.cleanBlue),
            tooltip: l.get('copy'),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: value));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(copiedMessage)),
              );
            },
          ),
      ],
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.11),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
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
            const Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, AppLocalizations l) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l.get('userLogoutTitle'),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          l.get('userLogoutConfirm'),
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.get('userCancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.offline,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.get('userLogout')),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await AuthProvider.of(context).logout();
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthScreen()),
        (_) => false,
      );
    }
  }

  void _showEditProfileSheet(BuildContext context, UserModel user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditProfileSheet(user: user),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final l = AppLocalizations.of(context);
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    String? errorKey;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text(
            l.get('userChangePassword'),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (errorKey != null) ...[
                  Text(
                    l.get(errorKey!),
                    style: const TextStyle(
                      color: AppColors.offline,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                TextFormField(
                  controller: currentCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: l.get('userCurrentPassword'),
                    prefixIcon: const Icon(Iconsax.lock, size: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (v) => (v == null || v.isEmpty)
                      ? l.get('authRequiredField')
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: newCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: l.get('userNewPassword'),
                    prefixIcon: const Icon(Iconsax.lock_1, size: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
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
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l.get('userCancel')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.cleanBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final res = await AuthProvider.of(context).changePassword(
                  currentPassword: currentCtrl.text,
                  newPassword: newCtrl.text,
                );
                if (!ctx.mounted) return;
                if (res.success) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l.get('userPasswordUpdated'))),
                  );
                } else {
                  setDialogState(() => errorKey = res.errorKey);
                }
              },
              child: Text(l.get('userSaveChanges')),
            ),
          ],
        ),
      ),
    ).then((_) {
      currentCtrl.dispose();
      newCtrl.dispose();
    });
  }
}

class _EditProfileSheet extends StatefulWidget {
  final UserModel user;
  const _EditProfileSheet({required this.user});

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _streetCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _wilayaCtrl;
  late final TextEditingController _aptCtrl;
  late final TextEditingController _meterCtrl;
  late String _residenceType;
  late int _householdSize;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.user.fullName);
    _phoneCtrl = TextEditingController(text: widget.user.phone);
    _streetCtrl = TextEditingController(text: widget.user.address);
    _cityCtrl = TextEditingController(text: widget.user.city);
    _wilayaCtrl = TextEditingController(text: widget.user.wilaya);
    _aptCtrl = TextEditingController(text: widget.user.apartmentOrHouse);
    _meterCtrl = TextEditingController(text: widget.user.meterNumber);
    _residenceType = widget.user.residenceType;
    _householdSize = widget.user.householdSize;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _streetCtrl.dispose();
    _cityCtrl.dispose();
    _wilayaCtrl.dispose();
    _aptCtrl.dispose();
    _meterCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final res = await AuthProvider.of(context).updateProfile(
      fullName: _nameCtrl.text,
      phone: _phoneCtrl.text,
      address: _streetCtrl.text,
      city: _cityCtrl.text,
      wilaya: _wilayaCtrl.text,
      apartmentOrHouse: _aptCtrl.text,
      residenceType: _residenceType,
      meterNumber: _meterCtrl.text,
      householdSize: _householdSize,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (res.success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).get('userProfileUpdated')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l.get('userEditProfile'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _editField(_nameCtrl, l.get('authFullName'), Iconsax.user,
                        required: true, l: l),
                    const SizedBox(height: 12),
                    _editField(_phoneCtrl, l.get('authPhone'), Iconsax.call,
                        keyboardType: TextInputType.phone, l: l),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _residenceType,
                      decoration: InputDecoration(
                        labelText: l.get('authResidenceType'),
                        prefixIcon: const Icon(Iconsax.home_2,
                            color: AppColors.cleanBlueDark, size: 18),
                        filled: true,
                        fillColor: AppColors.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                            value: 'apartment',
                            child: Text(l.get('resApartment'))),
                        DropdownMenuItem(
                            value: 'house', child: Text(l.get('resHouse'))),
                        DropdownMenuItem(
                            value: 'commercial',
                            child: Text(l.get('resCommercial'))),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _residenceType = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    _editField(
                        _streetCtrl, l.get('authStreetAddress'), Iconsax.map_1,
                        l: l),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _editField(
                              _cityCtrl, l.get('authCity'), Iconsax.buildings,
                              l: l),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _editField(
                              _wilayaCtrl, l.get('authWilaya'), Iconsax.gps,
                              l: l),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _editField(
                        _aptCtrl, l.get('authApartment'), Iconsax.building_3,
                        l: l),
                    const SizedBox(height: 12),
                    _editField(
                        _meterCtrl, l.get('userMeterId'), Iconsax.flash_1,
                        l: l),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Iconsax.people,
                              color: AppColors.cleanBlueDark, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l.get('authHouseholdSize'),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _householdSize > 1
                                ? () => setState(() => _householdSize--)
                                : null,
                            icon: const Icon(Iconsax.minus_cirlce),
                          ),
                          Text(
                            '$_householdSize',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          IconButton(
                            onPressed: _householdSize < 20
                                ? () => setState(() => _householdSize++)
                                : null,
                            icon: const Icon(Iconsax.add_circle),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _saving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : Text(
                                l.get('userSaveChanges'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _editField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    required AppLocalizations l,
    bool required = false,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      validator: required
          ? (v) => (v == null || v.trim().isEmpty)
              ? l.get('authRequiredField')
              : null
          : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.cleanBlueDark, size: 18),
        filled: true,
        fillColor: AppColors.background,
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
      ),
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../app_colors.dart';
import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../widgets/stat_card.dart';
import '../widgets/energy_gauge.dart';
import '../widgets/contact_us_dialog.dart';
import '../widgets/notifications_sheet.dart';
import '../widgets/profile_sheet.dart';
import '../widgets/taqa_logo.dart';
import '../services/sonelgaz_calculator.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateToTab;

  const HomeScreen({super.key, this.onNavigateToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  late final AnimationController _pulseController;
  double _currentPower = 1.42;
  double _voltage = 229.5;
  double _current = 6.18;
  double _totalEnergy = 47.3;
  static const bool _deviceOnline = true;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _startSimulation();
  }

  void _startSimulation() {
    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted) return;
      setState(() {
        _currentPower = 1.2 + (DateTime.now().millisecond / 1000) * 0.6;
        _voltage = 228 + (DateTime.now().millisecond % 30) * 0.1;
        _current = _currentPower / (_voltage / 1000);
        _totalEnergy += _currentPower * (2 / 3600);
      });
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildUserWelcomeBanner(context),
                        _buildDeviceStatus(context),
                        const SizedBox(height: 18),
                        _buildPowerGauge(context),
                        const SizedBox(height: 18),
                        _buildStatsGrid(context),
                        const SizedBox(height: 18),
                        _buildQuickActions(context),
                        const SizedBox(height: 18),
                        _buildTodaySummary(context),
                        const SizedBox(height: 10),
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

  Widget _buildHeader(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
      child: Row(
        children: [
          const TaqaLogo(size: 44, showGlow: true),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l.get('appName'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.8,
                  ),
                ),
                Text(
                  l.get('appSubtitle'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Iconsax.notification,
                      color: Colors.white, size: 20),
                  tooltip: l.get('notifications'),
                  onPressed: () => NotificationsSheet.show(context),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: AppColors.energyGreen,
                    shape: BoxShape.circle,
                    border:
                        Border.all(color: AppColors.techDarkBlue, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          _buildHeaderUserButton(context, l),
        ],
      ),
    );
  }

  Widget _buildHeaderUserButton(BuildContext context, AppLocalizations l) {
    final user = AuthProvider.of(context).currentUser;
    return GestureDetector(
      onTap: () {
        if (widget.onNavigateToTab != null) {
          widget.onNavigateToTab!(6);
        } else {
          ProfileSheet.show(context);
        }
      },
      child: Tooltip(
        message: l.get('navProfile'),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            gradient: user != null ? AppColors.primaryGradient : null,
            color: user == null ? Colors.white.withValues(alpha: 0.12) : null,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.35),
              width: 1.2,
            ),
          ),
          child: Center(
            child: user != null
                ? Text(
                    user.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  )
                : const Icon(Iconsax.user, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }

  Widget _buildUserWelcomeBanner(BuildContext context) {
    final l = AppLocalizations.of(context);
    final user = AuthProvider.of(context).currentUser;
    if (user == null) return const SizedBox.shrink();

    final locationText = user.formattedAddress.isNotEmpty
        ? user.formattedAddress
        : l.get('homeTapProfile');

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: () => widget.onNavigateToTab?.call(6),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.cleanBlue.withValues(alpha: 0.25),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.cleanBlue.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    user.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l.get('homeWelcome')} ${user.fullName}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Iconsax.location,
                          size: 12,
                          color: AppColors.cleanBlueDark,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            locationText,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 13,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceStatus(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _deviceOnline
              ? [AppColors.techDarkBlue, AppColors.techDarkBlueMid]
              : [Colors.red.shade900, Colors.red.shade800],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.techDarkBlue.withValues(alpha: 0.3),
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
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Iconsax.cpu, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.get('deviceName'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l.get('deviceSub'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _deviceOnline
                          ? AppColors.online
                          : AppColors.offline,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (_deviceOnline
                                  ? AppColors.online
                                  : AppColors.offline)
                              .withValues(alpha: 0.6),
                          blurRadius: 6,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    _deviceOnline ? l.get('online') : l.get('offline'),
                    style: TextStyle(
                      color: _deviceOnline
                          ? AppColors.online
                          : AppColors.offline,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '192.168.1.42',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPowerGauge(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.cleanBlue.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l.get('livePower'),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.energyGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.energyGreen.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, _) {
                        return Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: AppColors.energyGreenDark.withValues(
                              alpha: 0.45 + _pulseController.value * 0.55,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.energyGreen.withValues(
                                  alpha: _pulseController.value * 0.6,
                                ),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l.get('live'),
                      style: const TextStyle(
                        color: AppColors.energyGreenDark,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          EnergyGauge(value: _currentPower, maxValue: 3.0),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMiniStat('${_voltage.toStringAsFixed(1)} ${l.get('unitV')}',
                  l.get('voltage'), AppColors.cleanBlue),
              _buildMiniStat('${_current.toStringAsFixed(2)} ${l.get('unitA')}',
                  l.get('current'), AppColors.energyGreen),
              _buildMiniStat(
                  '${_currentPower.toStringAsFixed(3)} ${l.get('unitKw')}',
                  l.get('power'),
                  AppColors.techDarkBlue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String value, String label, Color color) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: color,
            ),
          ),
        ),
        Text(
          label,
          style:
              const TextStyle(fontSize: 10, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.get('statistics'),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: StatCard(
                title: l.get('energyToday'),
                value: _totalEnergy.toStringAsFixed(1),
                unit: l.get('unitKwh'),
                icon: Iconsax.flash_1,
                gradient: AppColors.cardGradientBlue,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                title: l.get('costToday'),
                value: (_totalEnergy * 4.18).toStringAsFixed(0),
                unit: l.get('unitDzd'),
                icon: Iconsax.money,
                gradient: AppColors.cardGradientGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: StatCard(
                title: l.get('thisMonth'),
                value: '342.8',
                unit: l.get('unitKwh'),
                icon: Iconsax.calendar,
                gradient: const LinearGradient(
                  colors: [AppColors.techDarkBlue, AppColors.techDarkBlueMid],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                title: l.get('estimatedBill'),
                value: SonelgazCalculator.calculateQuarterlyBill(342.8)
                    .totalTtc
                    .toStringAsFixed(0),
                unit: l.get('unitDzd'),
                icon: Iconsax.receipt,
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A5276), Color(0xFF2874A6)],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.get('quickActions'),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildActionBtn(
                Iconsax.toggle_on_circle,
                l.get('actionPower'),
                AppColors.cleanBlue,
                () => widget.onNavigateToTab?.call(4),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildActionBtn(
                Iconsax.chart_1,
                l.get('actionHistory'),
                AppColors.energyGreen,
                () => widget.onNavigateToTab?.call(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildActionBtn(
                Iconsax.notification_bing,
                l.get('actionAlerts'),
                AppColors.techDarkBlue,
                () => NotificationsSheet.show(context),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildActionBtn(
                Iconsax.call_calling,
                l.get('actionContact'),
                AppColors.cleanBlueDark,
                () => ContactUsDialog.show(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionBtn(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.22)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTodaySummary(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.techDarkBlue, AppColors.techDarkBlueMid],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Iconsax.graph,
                  color: AppColors.cleanBlue, size: 18),
              const SizedBox(width: 8),
              Text(
                l.get('todaySummary'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSummaryItem(l.get('peakHour'), '12:00 - 13:00',
                  Iconsax.sun_1, AppColors.cleanBlue),
              _buildSummaryItem(l.get('peakPower'),
                  '2.84 ${l.get('unitKw')}', Iconsax.flash_1, AppColors.energyGreen),
              _buildSummaryItem(l.get('avgPower'),
                  '1.42 ${l.get('unitKw')}', Iconsax.chart_2, AppColors.cleanBlueLight),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Iconsax.info_circle,
                    color: AppColors.cleanBlue, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.get('summaryNote'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
      String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 18),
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
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.55),
            fontSize: 9,
          ),
        ),
      ],
    );
  }
}

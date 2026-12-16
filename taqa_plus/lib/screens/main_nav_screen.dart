import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import '../app_colors.dart';
import '../l10n/app_localizations.dart';
import 'alerts_screen.dart';
import 'control_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'monitoring_screen.dart';
import 'sijil_screen.dart';
import 'user_profile_screen.dart';

class MainNavScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen>
    with SingleTickerProviderStateMixin {
  late int _currentIndex;
  late final List<Widget> _screens;
  late final AnimationController _tabAnimController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _screens = [
      HomeScreen(onNavigateToTab: _selectTab),
      const MonitoringScreen(),
      const HistoryScreen(),
      const SijilScreen(),
      const ControlScreen(),
      const AlertsScreen(),
      const UserProfileScreen(),
    ];

    _tabAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      value: 1.0,
    );
    _fadeAnim = CurvedAnimation(
      parent: _tabAnimController,
      curve: Curves.easeOutCubic,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.02),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _tabAnimController,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void dispose() {
    _tabAnimController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _currentIndex || index < 0 || index >= _screens.length) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
    _tabAnimController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: IndexedStack(
            index: _currentIndex,
            children: _screens,
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.techDarkBlue,
          border: Border(
            top: BorderSide(
              color: AppColors.cleanBlue.withValues(alpha: 0.25),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.techDarkBlue.withValues(alpha: 0.48),
              blurRadius: 24,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
            child: Row(
              children: [
                _buildNavItem(
                    0, Iconsax.home_2, Iconsax.home_25, l.get('navHome')),
                _buildNavItem(
                    1, Iconsax.chart_2, Iconsax.chart_25, l.get('navMonitor')),
                _buildNavItem(
                    2, Iconsax.clock, Iconsax.clock5, l.get('navHistory')),
                _buildNavItem(
                    3, Iconsax.receipt_21, Iconsax.receipt_2, l.get('navSijil')),
                _buildNavItem(4, Iconsax.toggle_off_circle,
                    Iconsax.toggle_on_circle, l.get('navControl')),
                _buildNavItem(5, Iconsax.notification, Iconsax.notification5,
                    l.get('navAlerts')),
                _buildNavItem(6, Iconsax.user, Iconsax.user_octagon,
                    l.get('navProfile')),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
      int index, IconData icon, IconData activeIcon, String label) {
    final bool isActive = _currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => _selectTab(index),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: isActive ? AppColors.primaryGradient : null,
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: AppColors.cleanBlue.withValues(alpha: 0.34),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: isActive ? 1.12 : 1.0,
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutBack,
                child: Icon(
                  isActive ? activeIcon : icon,
                  color: isActive ? Colors.white : Colors.white54,
                  size: 19,
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    color: isActive ? Colors.white : Colors.white54,
                    fontSize: 9,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

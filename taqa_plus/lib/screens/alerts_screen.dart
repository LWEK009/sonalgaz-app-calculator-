import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../app_colors.dart';
import '../l10n/app_localizations.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  bool _highConsumptionAlert = true;
  bool _connectionLostAlert = true;
  bool _powerLimitAlert = false;
  bool _abnormalVoltageAlert = true;

  final List<Map<String, dynamic>> _alerts = [
    {
      'type': 'warning',
      'titleKey': 'alertHighConsTitle',
      'msgKey': 'alertHighConsMsg',
      'time': '12:35',
      'icon': Iconsax.flash_1,
      'read': false,
    },
    {
      'type': 'info',
      'titleKey': 'alertWifiReconnectTitle',
      'msgKey': 'alertWifiReconnectMsg',
      'time': '10:12',
      'icon': Iconsax.wifi,
      'read': false,
    },
    {
      'type': 'success',
      'titleKey': 'alertReportTitle',
      'msgKey': 'alertReportMsg',
      'time': '08:00',
      'icon': Iconsax.document_text,
      'read': true,
    },
    {
      'type': 'error',
      'titleKey': 'alertWifiLostTitle',
      'msgKey': 'alertWifiLostMsg',
      'timeKey': 'timeYesterday',
      'icon': Iconsax.wifi_square,
      'read': true,
    },
    {
      'type': 'warning',
      'titleKey': 'alertVoltTitle',
      'msgKey': 'alertVoltMsg',
      'timeKey': 'timeYesterday',
      'icon': Iconsax.electricity,
      'read': true,
    },
  ];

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
                        _buildAlertSettings(context),
                        const SizedBox(height: 18),
                        _buildAlertsList(context),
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
    final unread = _alerts.where((a) => !(a['read'] as bool)).length;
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
            child: const Icon(Iconsax.notification5,
                color: Colors.white, size: 21),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l.get('alertsTitle'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                Text(
                  l.get('alertsSubtitle'),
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
          const SizedBox(width: 8),
          if (unread > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$unread ${l.get('unreadCount')}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAlertSettings(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.get('alertSettings'),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            children: [
              _buildAlertToggle(
                l.get('highConsAlert'),
                l.get('highConsDesc'),
                Iconsax.flash_1,
                AppColors.warning,
                _highConsumptionAlert,
                (v) => setState(() => _highConsumptionAlert = v),
              ),
              _buildAlertDivider(),
              _buildAlertToggle(
                l.get('wifiAlert'),
                l.get('wifiDesc'),
                Iconsax.wifi_square,
                AppColors.offline,
                _connectionLostAlert,
                (v) => setState(() => _connectionLostAlert = v),
              ),
              _buildAlertDivider(),
              _buildAlertToggle(
                l.get('powerLimitCutAlert'),
                l.get('powerLimitCutDesc'),
                Iconsax.graph,
                AppColors.cleanBlue,
                _powerLimitAlert,
                (v) => setState(() => _powerLimitAlert = v),
              ),
              _buildAlertDivider(),
              _buildAlertToggle(
                l.get('abnormalVoltAlert'),
                l.get('abnormalVoltDesc'),
                Iconsax.electricity,
                AppColors.energyGreenDark,
                _abnormalVoltageAlert,
                (v) => setState(() => _abnormalVoltageAlert = v),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAlertDivider() => Divider(
      height: 0,
      indent: 16,
      endIndent: 16,
      color: Colors.grey.withValues(alpha: 0.1));

  Widget _buildAlertToggle(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: color,
            activeTrackColor: color.withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertsList(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l.get('recentAlerts'),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
            GestureDetector(
              onTap: () => setState(() {
                for (var a in _alerts) {
                  a['read'] = true;
                }
              }),
              child: Text(
                l.get('markAllRead'),
                style: const TextStyle(
                  color: AppColors.cleanBlue,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ..._alerts.asMap().entries.map((e) {
          final alert = e.value;
          return _buildAlertCard(context, alert, e.key);
        }),
      ],
    );
  }

  Widget _buildAlertCard(
      BuildContext context, Map<String, dynamic> alert, int index) {
    final l = AppLocalizations.of(context);
    Color color;
    switch (alert['type'] as String) {
      case 'warning':
        color = AppColors.warning;
        break;
      case 'error':
        color = AppColors.offline;
        break;
      case 'success':
        color = AppColors.online;
        break;
      default:
        color = AppColors.cleanBlue;
    }

    final bool isRead = alert['read'] as bool;
    final title = l.get(alert['titleKey'] as String);
    final message = l.get(alert['msgKey'] as String);
    final time = alert.containsKey('timeKey')
        ? l.get(alert['timeKey'] as String)
        : (alert['time'] as String);

    return GestureDetector(
      onTap: () => setState(() => alert['read'] = true),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isRead
              ? null
              : Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: isRead
                  ? Colors.black.withValues(alpha: 0.04)
                  : color.withValues(alpha: 0.1),
              blurRadius: isRead ? 6 : 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(alert['icon'] as IconData, color: color, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight:
                          isRead ? FontWeight.w500 : FontWeight.bold,
                      fontSize: 12,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (!isRead) ...[
                  const SizedBox(height: 4),
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

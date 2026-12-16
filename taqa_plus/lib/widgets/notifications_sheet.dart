import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../app_colors.dart';
import '../l10n/app_localizations.dart';

class NotificationsSheet extends StatefulWidget {
  const NotificationsSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const NotificationsSheet(),
    );
  }

  @override
  State<NotificationsSheet> createState() => _NotificationsSheetState();
}

class _NotificationsSheetState extends State<NotificationsSheet> {
  final List<Map<String, dynamic>> _notifications = [
    {
      'titleKey': 'notif1Title',
      'msgKey': 'notif1Msg',
      'timeKey': 'timeJustNow',
      'icon': Iconsax.flash_1,
      'color': AppColors.warning,
      'unread': true,
    },
    {
      'titleKey': 'notif2Title',
      'msgKey': 'notif2Msg',
      'time': '5 min',
      'icon': Iconsax.wifi,
      'color': AppColors.energyGreenDark,
      'unread': true,
    },
    {
      'titleKey': 'notif3Title',
      'msgKey': 'notif3Msg',
      'time': '1 h',
      'icon': Iconsax.receipt_2,
      'color': AppColors.cleanBlue,
      'unread': true,
    },
    {
      'titleKey': 'notif4Title',
      'msgKey': 'notif4Msg',
      'time': '3 h',
      'icon': Iconsax.shield_tick,
      'color': AppColors.techDarkBlueMid,
      'unread': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        children: [
          // Drag handle
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.cleanBlue.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Iconsax.notification_bing,
                    color: AppColors.cleanBlueDark,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.get('notifications'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        l.get('recentAlertsSub'),
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      for (var item in _notifications) {
                        item['unread'] = false;
                      }
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l.get('markAllRead')),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                  child: Text(
                    l.get('markAllRead'),
                    style: const TextStyle(
                      color: AppColors.cleanBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 20),

          // Notification List
          Expanded(
            child: _notifications.isEmpty
                ? Center(
                    child: Text(
                      l.get('recentAlerts'),
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _notifications.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final notif = _notifications[index];
                      final isUnread = notif['unread'] as bool;
                      final Color color = notif['color'] as Color;
                      final title = l.get(notif['titleKey'] as String);
                      final message = l.get(notif['msgKey'] as String);
                      final time = notif.containsKey('timeKey')
                          ? l.get(notif['timeKey'] as String)
                          : (notif['time'] as String);

                      return Dismissible(
                        key: Key('$index-${notif['titleKey']}'),
                        onDismissed: (_) {
                          setState(() => _notifications.removeAt(index));
                        },
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: Colors.red.shade400,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isUnread
                                ? AppColors.cleanBlue.withValues(alpha: 0.05)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isUnread
                                  ? color.withValues(alpha: 0.3)
                                  : Colors.grey.shade200,
                              width: isUnread ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  notif['icon'] as IconData,
                                  color: color,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            title,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: isUnread
                                                  ? FontWeight.bold
                                                  : FontWeight.w600,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          time,
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: isUnread
                                                ? color
                                                : AppColors.textSecondary,
                                            fontWeight: isUnread
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      message,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app_colors.dart';
import '../l10n/app_localizations.dart';

class ContactUsDialog extends StatefulWidget {
  const ContactUsDialog({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ContactUsDialog(),
    );
  }

  @override
  State<ContactUsDialog> createState() => _ContactUsDialogState();
}

class _ContactUsDialogState extends State<ContactUsDialog> {
  bool _showDeveloper = false;

  Future<void> _openWhatsApp() async {
    final uri = Uri.parse('https://wa.me/213562181496');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(uri);
      }
    } catch (_) {
      Clipboard.setData(const ClipboardData(text: '0562181496'));
      if (mounted) {
        final l = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.get('phoneCopied'))),
        );
      }
    }
  }

  Future<void> _openEmail() async {
    final uri = Uri.parse('mailto:hazemabdelouakil@gmail.com');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (_) {
      Clipboard.setData(const ClipboardData(text: 'hazemabdelouakil@gmail.com'));
      if (mounted) {
        final l = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.get('emailCopied'))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),

            // Header Badge
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cleanBlue.withValues(alpha: 0.35),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(
                Iconsax.call_calling,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(height: 14),

            // Title
            Text(
              l.get('contactTitle'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l.get('contactSubtitle'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary.withValues(alpha: 0.8),
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 22),

            // ── SALSABIL CARD: Always visible by default ──
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.cleanBlue.withValues(alpha: 0.35),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cleanBlue.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.cleanBlue, AppColors.energyGreen],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Icon(Iconsax.crown_1, color: Colors.white, size: 26),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.get('projectOwner'),
                          style: const TextStyle(
                            color: AppColors.cleanBlueDark,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l.get('ownerName'),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l.get('academicProject'),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Location Tile (General info, always visible)
            _buildContactTile(
              context: context,
              l: l,
              icon: Iconsax.location,
              label: l.get('locationGrid'),
              value: l.get('locationValue'),
              color: AppColors.cleanBlueDark,
              onCopy: () {
                Clipboard.setData(ClipboardData(text: l.get('locationValue')));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l.get('copied'))),
                );
              },
            ),

            const SizedBox(height: 16),

            // ── HIDDEN SECTION: Hazem Abdelouakil + Phone + Email ──
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 350),
              crossFadeState: _showDeveloper
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              firstChild: Column(
                children: [
                  // Hazem Developer Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.techDarkBlue, AppColors.techDarkBlueMid],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.techDarkBlue.withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Center(
                            child: Icon(Iconsax.code_circle, color: Colors.white, size: 26),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.get('appMadeBy'),
                                style: const TextStyle(
                                  color: AppColors.cleanBlueLight,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l.get('devName'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l.get('leadDev'),
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Phone Number (Included in hidden button - WhatsApp redirect)
                  _buildContactTile(
                    context: context,
                    l: l,
                    icon: Iconsax.call,
                    label: '${l.get('phoneNumber')} (WhatsApp)',
                    value: '0562181496',
                    color: AppColors.energyGreen,
                    onTap: _openWhatsApp,
                    trailingAction: IconButton(
                      icon: const Icon(Iconsax.message_notif, size: 20, color: AppColors.energyGreen),
                      tooltip: 'WhatsApp',
                      onPressed: _openWhatsApp,
                    ),
                    onCopy: () {
                      Clipboard.setData(const ClipboardData(text: '0562181496'));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l.get('phoneCopied'))),
                      );
                    },
                  ),

                  const SizedBox(height: 10),

                  // Email Address (Included in hidden button)
                  _buildContactTile(
                    context: context,
                    l: l,
                    icon: Iconsax.sms,
                    label: l.get('emailAddress'),
                    value: 'hazemabdelouakil@gmail.com',
                    color: AppColors.energyGreenDark,
                    onTap: _openEmail,
                    onCopy: () {
                      Clipboard.setData(
                        const ClipboardData(text: 'hazemabdelouakil@gmail.com'),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l.get('emailCopied'))),
                      );
                    },
                  ),

                  const SizedBox(height: 12),
                ],
              ),
              secondChild: const SizedBox.shrink(),
            ),

            // ── TOGGLE BUTTON to show/hide Hazem, Phone, and Email ──
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  side: BorderSide(
                    color: _showDeveloper
                        ? AppColors.techDarkBlue
                        : AppColors.cleanBlue.withValues(alpha: 0.4),
                    width: 1.2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  foregroundColor: _showDeveloper
                      ? AppColors.techDarkBlue
                      : AppColors.cleanBlueDark,
                ),
                onPressed: () => setState(() => _showDeveloper = !_showDeveloper),
                icon: Icon(
                  _showDeveloper ? Iconsax.eye_slash : Iconsax.code_1,
                  size: 18,
                ),
                label: Text(
                  _showDeveloper ? l.get('hideDevInfo') : l.get('showDevInfo'),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Close Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.techDarkBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(
                  l.get('close'),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactTile({
    required BuildContext context,
    required AppLocalizations l,
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required VoidCallback onCopy,
    VoidCallback? onTap,
    Widget? trailingAction,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            if (trailingAction != null) trailingAction,
            IconButton(
              icon: const Icon(Iconsax.copy, size: 18, color: AppColors.cleanBlue),
              tooltip: l.get('copy'),
              onPressed: onCopy,
            ),
          ],
        ),
      ),
    );
  }
}

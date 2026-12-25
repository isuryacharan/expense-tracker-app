import 'package:material_ui/material_ui.dart';

import '../../sms/sms_reader.dart';
import '../../ui/app_colors.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_page.dart';
import '../../ui/glass.dart';

class PermissionScreen extends StatelessWidget {
  const PermissionScreen({
    super.key,
    required this.permission,
    required this.onRequest,
    required this.onOpenSettings,
  });

  /// Null when the user has not been asked yet.
  final SmsPermission? permission;
  final VoidCallback onRequest;
  final VoidCallback onOpenSettings;

  static const _reasons = [
    'Your bank, card, wallet, UPI and FASTag alerts arrive by SMS. The app reads them to find '
        'your spending.',
    'Everything stays on this phone. Your messages are never uploaded.',
    'OTPs and personal messages are ignored. The app cannot send SMS.',
  ];

  static const _icons = [AppIcons.chatCircleText, AppIcons.lockKey, AppIcons.eyeSlash];

  @override
  Widget build(BuildContext context) {
    final blocked = permission == SmsPermission.blocked;
    final safe = MediaQuery.paddingOf(context);
    return AppPage(
      ground: Ground.overview,
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, safe.top + 48, 20, safe.bottom + 24),
        children: [
          const PageTitle('See where your money goes'),
          const SizedBox(height: 14),
          Panel(
            children: [
              for (final (index, reason) in _reasons.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 14,
                    children: [
                      IconOrb(_icons[index], color: const Color(0xFF4A6CF0)),
                      Expanded(child: Text(reason)),
                    ],
                  ),
                ),
            ],
          ),
          if (permission == SmsPermission.denied)
            const _Warning(
              'SMS access was denied. The app can’t show any transactions without it.',
            ),
          if (blocked)
            const _Warning(
              'Android has blocked the permission request. Open app settings, then choose '
              'Permissions, SMS, Allow. If SMS can’t be changed, look for “Allow restricted '
              'settings” in the ⋮ menu of the app settings page.',
            ),
          const SizedBox(height: 24),
          if (blocked) ...[
            PillButton(
              'Open app settings',
              isWide: true,
              isFilled: true,
              onPressed: onOpenSettings,
            ),
            const SizedBox(height: 8),
            PillButton('Ask again', isWide: true, onPressed: onRequest),
          ] else
            PillButton(
              permission == null ? 'Allow SMS access' : 'Try again',
              isWide: true,
              isFilled: true,
              onPressed: onRequest,
            ),
        ],
      ),
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Glass(
      color: AppColors.of(context).danger.withValues(alpha: 0.14),
      padding: const EdgeInsets.all(16),
      child: Text(text),
    ),
  );
}

import 'package:material_ui/material_ui.dart';

import '../../sms/sms_reader.dart';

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

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final blocked = permission == SmsPermission.blocked;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          children: [
            Semantics(
              header: true,
              child: Text('Allow SMS access', style: textTheme.headlineMedium),
            ),
            for (final reason in _reasons)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(reason, style: textTheme.bodyLarge),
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
              FilledButton(onPressed: onOpenSettings, child: const Text('Open app settings')),
              const SizedBox(height: 8),
              TextButton(onPressed: onRequest, child: const Text('Ask again')),
            ] else
              FilledButton(
                onPressed: onRequest,
                child: Text(permission == null ? 'Allow SMS access' : 'Try again'),
              ),
          ],
        ),
      ),
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 24),
      child: Padding(padding: const EdgeInsets.all(16), child: Text(text)),
    );
  }
}

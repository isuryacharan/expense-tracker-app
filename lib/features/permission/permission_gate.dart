import 'package:material_ui/material_ui.dart';

import '../../sms/sms_reader.dart';
import '../../ui/app_colors.dart';
import '../../ui/app_page.dart';
import 'permission_screen.dart';

/// Shows [child] once SMS access is granted, and the permission screen until then.
class PermissionGate extends StatefulWidget {
  const PermissionGate({super.key, required this.reader, required this.child});

  final SmsReader reader;
  final Widget child;

  @override
  State<PermissionGate> createState() => _PermissionGateState();
}

class _PermissionGateState extends State<PermissionGate> {
  late final AppLifecycleListener _lifecycle;
  bool _checked = false;

  /// Null until the user has been asked. Android cannot tell us why a permission is missing.
  SmsPermission? _permission;

  @override
  void initState() {
    super.initState();
    // Picks up a change made in Android settings.
    _lifecycle = AppLifecycleListener(onResume: _check);
    _check();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final granted = await widget.reader.hasPermission();
    if (!mounted) return;
    setState(() {
      _checked = true;
      if (granted) {
        _permission = SmsPermission.granted;
      } else if (_permission == SmsPermission.granted) {
        _permission = null;
      }
    });
  }

  Future<void> _request() async {
    final permission = await widget.reader.requestPermission();
    if (mounted) setState(() => _permission = permission);
  }

  @override
  Widget build(BuildContext context) {
    if (!_checked) return const AppPage(ground: Ground.overview, body: SizedBox());
    if (_permission == SmsPermission.granted) return widget.child;
    return PermissionScreen(
      permission: _permission,
      onRequest: _request,
      onOpenSettings: widget.reader.openAppSettings,
    );
  }
}

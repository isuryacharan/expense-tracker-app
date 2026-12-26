import 'package:material_ui/material_ui.dart';

import '../../ui/app_colors.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_sheet.dart';
import '../../ui/glass.dart';
import '../../ui/switches.dart';
import 'notification_controller.dart';

const _reportHours = [20, 21, 22, 23];

String _hourLabel(int hour) => '${hour - 12} pm';

Future<void> showNotificationSheet(
  BuildContext context,
  NotificationController controller, {
  required VoidCallback onOpenSettings,
}) => showAppSheet<void>(
  context,
  title: 'Notifications',
  children: (context) => [
    ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final hour = controller.settings.reportHour;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 6),
            AppRow(
              leading: IconOrb(AppIcons.wallet, color: const Color(0xFF4A6CF0)),
              title: 'Today’s spending',
              subtitle: 'Stays in your notifications and follows each payment',
              trailing: GlassSwitch(isOn: controller.showsToday),
              onTap: () => controller.setShowsToday(!controller.showsToday),
            ),
            AppRow(
              leading: IconOrb(AppIcons.receipt, color: const Color(0xFFD9761F)),
              title: 'Daily report',
              subtitle: 'Every day at ${_hourLabel(hour)}, even when the app is closed',
              trailing: GlassSwitch(isOn: controller.sendsReport),
              onTap: () => controller.setSendsReport(!controller.sendsReport),
            ),
            if (controller.sendsReport)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: SlidingChoice(
                  labels: [for (final hour in _reportHours) _hourLabel(hour)],
                  selected: _reportHours.indexOf(hour),
                  onSelected: (index) => controller.setReportHour(_reportHours[index]),
                ),
              ),
            if (controller.settings.canAddWidget && !controller.settings.hasWidget)
              AppRow(
                leading: const IconOrb(AppIcons.houseLine, color: Color(0xFF12A093)),
                title: 'Home screen widget',
                subtitle: 'Today’s spending without opening the app',
                trailing: const Icon(AppIcons.plusBold, size: 18),
                onTap: controller.addWidget,
              ),
            AppRow(
              leading: IconOrb(AppIcons.lightning, color: AppColors.of(context).soft),
              title: 'Not arriving?',
              subtitle: 'In app settings, allow notifications and set battery use to Unrestricted',
              trailing: const RowArrow(),
              onTap: onOpenSettings,
            ),
          ],
        );
      },
    ),
  ],
);

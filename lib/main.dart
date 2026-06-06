import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'core/services/app_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppNotificationService.instance.initialize();
  await AppNotificationService.instance.syncAll();
  runApp(const HostelAttendanceApp());
}

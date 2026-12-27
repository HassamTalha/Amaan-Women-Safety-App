import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/app_controller.dart';
import 'core/safety_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SafetyService.init();
  final controller = AppController();
  await controller.start();
  runApp(AmaanApp(controller: controller));
}

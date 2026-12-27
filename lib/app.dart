import 'package:material_ui/material_ui.dart';

import 'core/app_controller.dart';
import 'screens/main_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme.dart';

class AmaanApp extends StatelessWidget {
  const AmaanApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: MaterialApp(
        title: 'Amaan',
        debugShowCheckedModeBanner: false,
        theme: amaanTheme(),
        home: controller.welcomed ? const MainScreen() : const WelcomeScreen(),
      ),
    );
  }
}

/// Hands the [AppController] to every screen and rebuilds them when it changes.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Rebuilds the caller on every change. Use it in build methods.
  static AppController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Reads it once. Use it in callbacks.
  static AppController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

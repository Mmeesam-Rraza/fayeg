import 'package:flutter/material.dart';

import '../screens/about_screen.dart';
import '../screens/class_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/pin_lock_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/student_detail_screen.dart';
import 'route_args.dart';

class AppRoutes {
  static const splash = '/';
  static const pin = '/pin';
  static const dashboard = '/dashboard';
  static const classScreen = '/class';
  static const student = '/student';
  static const settings = '/settings';
  static const about = '/about';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case pin:
        return MaterialPageRoute(builder: (_) => const PinLockScreen());
      case dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
      case classScreen:
        final args = settings.arguments as ClassScreenArgs;
        return MaterialPageRoute(
          builder: (_) => ClassScreen(args: args),
        );
      case student:
        final args = settings.arguments as StudentDetailArgs;
        return MaterialPageRoute(
          builder: (_) => StudentDetailScreen(args: args),
        );
      case settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case about:
        return MaterialPageRoute(builder: (_) => const AboutScreen());
      default:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
    }
  }
}

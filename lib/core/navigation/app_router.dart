import 'package:flutter/material.dart';
import '../../main.dart'; // For AuthWrapper
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/pos/presentation/pages/main_screen.dart';
import '../../features/business_profile/presentation/pages/business_profile_page.dart';
import '../../features/auth/domain/entities/user.dart';

class AppRoutes {
  static const String initial = '/';
  static const String login = '/login';
  static const String main = '/main';
  static const String profile = '/profile';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case initial:
        return MaterialPageRoute(builder: (_) => const AuthWrapper());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case main:
        final user = settings.arguments as User;
        return MaterialPageRoute(builder: (_) => MainScreen(user: user));
      case profile:
        final user = settings.arguments as User;
        return MaterialPageRoute(builder: (_) => BusinessProfilePage(user: user));
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}

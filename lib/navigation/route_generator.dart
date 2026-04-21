import 'package:flutter/material.dart';
import 'package:tasks/navigation/app_routes.dart';
import 'package:tasks/pages/auth/login_page.dart';
import 'package:tasks/pages/auth/signup_page.dart';
import 'package:tasks/pages/home/main_screen.dart';
import 'package:tasks/pages/news/news_page.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    final args = settings.arguments;

    switch (settings.name) {
      case AppRoutes.login:
        return MaterialPageRoute(
          builder: (_) => const LoginPage(),
        );

      case AppRoutes.signup:
        return MaterialPageRoute(
          builder: (_) => const SignupPage(),
        );

      case AppRoutes.home:
        return MaterialPageRoute(
          builder: (_) => const MainScreen(),
        );

      case AppRoutes.newsPage:
        if (args is Map<String, dynamic>) {
          return MaterialPageRoute(
            builder: (_) => NewsPage(
              onToggleFavourite: args['onToggleFavourite'],
              onMenuSelected: args['onMenuSelected'],
              newsTitle: args['newsTitle'],
            ),
          );
        }
        return _errorRoute();

      default:
        return _errorRoute();
    }
  }

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(
          title: const Text('Error'),
        ),
        body: const Center(
          child: Text('Page not found'),
        ),
      ),
    );
  }
}

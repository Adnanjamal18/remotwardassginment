import 'package:flutter/material.dart';
import '../../presentation/screens/bug_description_screen.dart';
import '../../presentation/screens/google_login_screen.dart';
import '../../presentation/screens/media_collection_screen.dart';
import '../../presentation/screens/thank_you_screen.dart';
import '../../presentation/screens/user_details_screen.dart';

class AppRoutes {
  static const String login = '/';
  static const String userDetails = '/user-details';
  static const String bugDescription = '/bug-description';
  static const String mediaCollection = '/media-collection';
  static const String thankYou = '/thank-you';
}

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final Widget page = switch (settings.name) {
      AppRoutes.login => const GoogleLoginScreen(),
      AppRoutes.userDetails => const UserDetailsScreen(),
      AppRoutes.bugDescription => const BugDescriptionScreen(),
      AppRoutes.mediaCollection => const MediaCollectionScreen(),
      AppRoutes.thankYou => const ThankYouScreen(),
      _ => const GoogleLoginScreen(),
    };

    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, animation, secondaryAnimation) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.06, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

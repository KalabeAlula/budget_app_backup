import 'package:flutter/material.dart';
import 'package:budget_app/features/auth/presentation/screens/login_screen.dart';
import 'package:budget_app/features/auth/presentation/screens/register_screen.dart';
import 'package:budget_app/features/home/presentation/screens/home_screen.dart';
import 'package:budget_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:budget_app/features/settings/presentation/screens/settings_screen.dart';
import 'package:budget_app/features/groups/presentation/screens/group_screen.dart';
import 'package:budget_app/features/groups/presentation/screens/diary_screen.dart';
import 'package:budget_app/features/groups/presentation/screens/pet_screen.dart';
import 'package:budget_app/features/groups/presentation/screens/time_capsule_screen.dart';
import 'package:budget_app/features/groups/presentation/screens/milestone_screen.dart';
import 'package:budget_app/features/groups/presentation/screens/location_screen.dart';
import 'package:budget_app/features/groups/presentation/screens/relationship_settings_screen.dart';

class AppRouter {
  static const String initialRoute = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String group = '/group';
  static const String diary = '/diary';
  static const String pet = '/pet';
  static const String timeCapsule = '/time-capsule';
  static const String milestone = '/milestone';
  static const String location = '/location';
  static const String relationshipSettings = '/relationship-settings';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    // Extract arguments if provided
    final args = settings.arguments;

    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case AppRouter.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case group:
        return MaterialPageRoute(
            builder: (_) => GroupScreen(
                groupId: args != null ? (args as Map)['groupId'] : null));
      case diary:
        return MaterialPageRoute(
            builder: (_) => DiaryScreen(groupId: (args as Map)['groupId']));
      case pet:
        return MaterialPageRoute(
            builder: (_) => PetScreen(groupId: (args as Map)['groupId']));
      case timeCapsule:
        return MaterialPageRoute(
            builder: (_) =>
                TimeCapsuleScreen(groupId: (args as Map)['groupId']));
      case milestone:
        return MaterialPageRoute(
            builder: (_) => MilestoneScreen(groupId: (args as Map)['groupId']));
      case location:
        return MaterialPageRoute(
            builder: (_) => LocationScreen(groupId: (args as Map)['groupId']));
      case relationshipSettings:
        return MaterialPageRoute(
            builder: (_) =>
                RelationshipSettingsScreen(groupId: (args as Map)['groupId']));
      default:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
    }
  }
}

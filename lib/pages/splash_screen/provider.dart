import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/user.dart';
import '../../data/network/api_services/auth.dart';
import '../../data/network/dio_client.dart';
import '../../main.dart';
import '../../routers/app_routes.dart';
import '../../screens/login_screen/screen.dart';
import '../../screens/select_login_type_screen/screen.dart';
import '../../utils/providers.dart';
import '../onboarding/page.dart';

final splashScreenProvider = Provider((ref) => _Provider(ref));

class _Provider {
  _Provider(this._ref) {
    _initState();
  }

  final Ref _ref;
  late final DateTime _startTime;

  void _initState() {
    _startTime = DateTime.now();
    _getNextScreen();
  }

  Future<void> _getNextScreen() async {
    late final String routeName;

    if (DioClient.tokens != null) {
      final user = await UserProfile.fromStorage;
      _ref.read(userProfileProvider.notifier).state = user!;
      routeName = AppRoutes.navigation.routeName;
    } else if (await AuthApiService().isOnBoarded) {
      routeName = LoginScreen.routeName;
    } else {
      routeName = OnboardingScreen.routeName;
    }

    _gotoOnboardingPage(routeName);
  }

  Future<void> _gotoOnboardingPage(String routeName) async {
    final timeSpent = DateTime.now().difference(_startTime).inMilliseconds;
    final splashDelay = const Duration(seconds: 2).inMilliseconds;

    final delay = max(0, splashDelay - timeSpent);

    await Future.delayed(Duration(milliseconds: delay));

    final context = navigatorKey.currentContext;

    if (context == null || !context.mounted) return;

    pushReplacementNamed(context, routeName);
  }

  // TODO:: Not in use for now
  // ignore: unused_element
  Future<void> _loginWithTokens() async {
    final response = await AuthApiService.loginWithTokens();

    final context = navigatorKey.currentContext;

    if (context == null || !context.mounted) return;

    if (response.hasError) {
      return pushReplacementNamed(context, OnboardingScreen.routeName);
    }

    if (response.hasData) {
      pushReplacementNamed(context, SelectLoginTypeScreen.routeName);
      _ref.read(userProfileProvider.notifier).state = response.data!;
    }
  }
}

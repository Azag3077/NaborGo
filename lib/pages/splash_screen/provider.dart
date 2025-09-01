import 'package:app_links/app_links.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/user.dart';
import '../../data/network/api_services/auth.dart';
import '../../data/network/dio_client.dart';
import '../../main.dart';
import '../../routers/app_routes.dart';
import '../../utils/deep_link.dart';
import '../../utils/providers.dart';
import '../login/page.dart';
import '../onboarding/page.dart';

final splashScreenProvider = Provider((ref) => _Provider(ref));

class _Provider {
  _Provider(this._ref);

  final Ref _ref;

  Future<void> initialize() async {
    final stopwatch = Stopwatch()..start();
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

    final delay = const Duration(seconds: 2) - stopwatch.elapsed;
    if (!delay.isNegative) await Future.delayed(delay);

    final context = navigatorKey.currentContext;

    if (context == null || !context.mounted) return;

    pushReplacementNamed(context, routeName);
    handleDeepLink(await AppLinks().getInitialLink());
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
      pushReplacementNamed(context, LoginScreen.routeName);
      _ref.read(userProfileProvider.notifier).state = response.data!;
    }
  }
}

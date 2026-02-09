import 'package:app_links/app_links.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/user.dart';
import '../../data/network/api_services/auth.dart';
import '../../data/network/dio_client.dart';
import '../../main.dart';
import '../../routers/app_routes.dart';
import '../../utils/deep_link.dart';
import '../../utils/providers.dart';
import '../../utils/version_checker.dart';
import '../login/page.dart';
import '../onboarding/page.dart';

final splashScreenProvider = Provider((ref) => _Provider(ref));

class _Provider {
  _Provider(this._ref);

  final Ref _ref;

  Future<void> initialize() async {
    final stopwatch = Stopwatch()..start();
    late final String routeName;

    // Initialize DioClient to load tokens from storage
    await DioClient().initializeClient();

    // Check app version and handle force update if needed
    var context = navigatorKey.currentContext;
    if (context != null && context.mounted) {
      final canProceed = await checkAppVersion(context);
      if (!canProceed) {
        // Force update dialog is blocking - user cannot proceed
        // Keep them on splash screen until they update
        return;
      }
    }

    if (DioClient.tokens != null) {
      final user = await UserProfile.fromStorage;
      
      // If tokens exist but no user data, clear tokens and go to login
      if (user == null) {
        await DioClient().clearToken();
        DioClient.tokens = null;
        routeName = LoginScreen.routeName;
      } else {
        _ref.read(userProfileProvider.notifier).state = user;
        routeName = AppRoutes.navigation.routeName;
      }
    } else if (await AuthApiService().isOnBoarded) {
      routeName = LoginScreen.routeName;
    } else {
      routeName = OnboardingScreen.routeName;
    }

    final delay = const Duration(seconds: 2) - stopwatch.elapsed;
    if (!delay.isNegative) await Future.delayed(delay);

    context = navigatorKey.currentContext;

    if (context == null || !context.mounted) return;

    pushReplacementNamed(context, routeName);
    handleDeepLink(await AppLinks().getInitialLink());
  }
}

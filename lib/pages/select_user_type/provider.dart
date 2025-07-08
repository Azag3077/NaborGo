import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums.dart';
import '../../data/models/user.dart';
import '../../routers/app_routes.dart';
import '../../utils/providers.dart';
import '../select_signup_type/page.dart';

final selectUserTypePageProvider =
    AutoDisposeNotifierProvider<_Notifier, int>(_Notifier.new);

class _Notifier extends AutoDisposeNotifier<int> {
  @override
  int build() => 0;

  void onPageChanged(int index) => state = index;

  void onSelect(BuildContext context, bool isCurrentUserCustomer, bool signingInAsGuest) {
    final role = isCurrentUserCustomer ? Role.customer : Role.vendor;

    if (signingInAsGuest) return _signInAsGuest(context, role);

    pushNamed(context, SelectSignupType.routeName, arguments: role);
  }

  void _signInAsGuest(BuildContext context, Role role) {
    ref.read(userProfileProvider.notifier).state = UserProfile.guestUser(role);
    pushNamedAndRemoveUntil(context, AppRoutes.navigation.routeName);
  }

  void onSignIn(BuildContext context) => pop(context);
}

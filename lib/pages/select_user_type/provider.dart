import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums.dart';
import '../../pages/select_login_type/page.dart';
import '../../routers/app_routes.dart';
import '../../routers/router.dart';
import '../select_signup_type/page.dart';

final selectUserTypePageProvider =
    AutoDisposeNotifierProvider<_Notifier, int>(_Notifier.new);

class _Notifier extends AutoDisposeNotifier<int> {
  @override
  int build() => 0;

  void onPageChanged(int index) => state = index;

  void onSelect(BuildContext context, bool isCustomer) {
    final role = isCustomer ? Role.customer : Role.vendor;
    pushNamed(context, SelectSignupType.routeName, arguments: role);
  }

  void onSignIn(BuildContext context) =>
      pushNamed(context, SelectLoginTypeScreen.routeName);
}

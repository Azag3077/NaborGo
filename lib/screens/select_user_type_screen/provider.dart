import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums.dart';
import '../../routers/app_routes.dart';
import '../../routers/router.dart';
import '../select-auth-method/select_auth_method_screen.dart';
import '../select_login_type_screen/screen.dart';

final selectUserTypePageProvider =
    AutoDisposeNotifierProvider<_Notifier, int>(_Notifier.new);

class _Notifier extends AutoDisposeNotifier<int> {
  @override
  int build() => 0;

  void onPageChanged(int index) => state = index;

  void onSelect(BuildContext context, bool isCustomer) {
    final role = isCustomer ? Role.customer : Role.vendor;
    pushNamed(context, SelectAuthMethodScreen.routeName, arguments: role);
  }

  void onSignIn(BuildContext context) =>
      pushNamed(context, SelectLoginTypeScreen.routeName);
}

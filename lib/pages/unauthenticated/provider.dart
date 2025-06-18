import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/app_routes.dart';
import '../select_login_type/page.dart';
import '../select_user_type/screen.dart';

final unAuthenticatedPageProvider = Provider((_) => _ProfileNotifier());

class _ProfileNotifier {
  void onSignUp(BuildContext context, bool shouldPop) {
    if (shouldPop) pop(context);
    pushNamed(context, SelectUserTypeScreen.routeName);
  }

  void onSignIn(BuildContext context, bool shouldPop) {
    if (shouldPop) pop(context);
    pushNamed(context, SelectLoginTypeScreen.routeName);
  }
}

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/app_routes.dart';

class _State {
  _State();

  _State copyWith() => _State();
}

class CustomerEditProfileNotifier extends StateNotifier<_State> {
  CustomerEditProfileNotifier() : super(_State());

  void onEditProfile(BuildContext context) =>
      pushNamed(context, AppRoutes.bankAccountDetails.routeName);

  void onSave(BuildContext context) {}

  void onMyService(BuildContext context) =>
      pushNamed(context, AppRoutes.myServices.routeName);

  void onBankAccountDetails(BuildContext context) =>
      pushNamed(context, AppRoutes.bankAccountDetails.routeName);

  void onValidDocUpload(BuildContext context) =>
      pushNamed(context, AppRoutes.documentUpload.routeName);
}

final editProfileNotifierProvider =
    StateNotifierProvider<CustomerEditProfileNotifier, _State>(
        (_) => CustomerEditProfileNotifier());

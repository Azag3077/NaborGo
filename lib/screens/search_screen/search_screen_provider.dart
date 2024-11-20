import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/app_routes.dart';

class _State {
  _State();

  _State copyWith() => _State();
}

class SearchScreenNotifier extends StateNotifier<_State> {
  SearchScreenNotifier() : super(_State());

  void onQuickRequest(BuildContext context, int id) =>
      pushNamed(context, AppRoutes.vendorList.routeName, arguments: id);
}

final searchScreenNotifierProvider =
    StateNotifierProvider<SearchScreenNotifier, _State>(
        (_) => SearchScreenNotifier());

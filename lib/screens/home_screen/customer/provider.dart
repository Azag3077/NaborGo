import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../routers/app_routes.dart';
import '../../../data/models/service.dart';
import '../../../data/network/api_services/services.dart';
import '../../search_screen/search_screen_provider.dart';

class _State {
  _State({
    this.quickServices = const ServicesData(),
  });

  final ServicesData quickServices;

  _State copyWith({
    ServicesData? quickServices,
  }) {
    return _State(
      quickServices: quickServices ?? this.quickServices,
    );
  }
}

class _AsyncNotifier extends AsyncNotifier<_State> {
  @override
  Future<_State> build() async {
    final quickServices = await ServicesController.getServices();
    return _State(quickServices: quickServices);
  }

  Future<void> onQuickRequest(BuildContext context, int id) async {
    ref.invalidateSelf();
    ref.read(searchServicesFutureNotifierProvider.notifier).invalidate();
    pushNamed(context, AppRoutes.vendorList.routeName, arguments: id);
  }

  void onMoreQuickRequest(BuildContext context) =>
      pushNamed(context, AppRoutes.search.routeName);

  Future<void> retry() async {
    state = const AsyncLoading();
    ref.invalidateSelf();
  }
}

final customerHomeFutureProvider =
    AsyncNotifierProvider<_AsyncNotifier, _State>(_AsyncNotifier.new);

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../routers/app_routes.dart';
import '../../../data/models/service.dart';
import '../../../data/network/api_services/services.dart';
import '../../vendor_list_screen/vendor_list_provider.dart';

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
    return _State(quickServices: await ServicesController.getServices());
  }

  Future<void> onQuickRequest(BuildContext context, int id) async {
    final servicesData = await ServicesController.getServices();
    final value = _State(
        quickServices: ServicesData(
          services: servicesData.services,
          totalCount: servicesData.totalCount,
          )
        );
    state = AsyncData(value);

    // To allow vendor list to refresh.
    ref.invalidate(vendorListFutureNotifierProvider(id));
    pushNamed(context, AppRoutes.vendorList.routeName, arguments: id);
  }

  void onMoreQuickRequest(BuildContext context) =>
      pushNamed(context, AppRoutes.search.routeName);

  Future<void> onRefresh() async {
    ref.read(skipLoadingStateProvider.notifier).state = true;
    final _ = await ref.refresh(customerHomeFutureProvider.future);
    ref.read(skipLoadingStateProvider.notifier).state = false;
  }
}

final skipLoadingStateProvider = StateProvider<bool>((_) => false);
final customerHomeFutureProvider =
    AsyncNotifierProvider<_AsyncNotifier, _State>(_AsyncNotifier.new);

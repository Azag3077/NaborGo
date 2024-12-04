import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../routers/app_routes.dart';
import '../../../../services/models/service.dart';
import '../../../data/network/api_services/services.dart';

class _State {
  _State({
    this.quickServices = const Services(),
  });

  final Services quickServices;

  _State copyWith({
    Services? quickServices,
  }) {
    return _State(
      quickServices: quickServices ?? this.quickServices,
    );
  }
}

class _AsyncNotifier extends AsyncNotifier<_State> {
  @override
  Future<_State> build() async {
    return _State(
      quickServices: await ServicesController.getServices(),
    );
  }

  void onQuickRequest(BuildContext context, int id) {
    final List<Service> services = state.value!.quickServices.services;
    final service = services.singleWhere((s) => s.id == id);
    services.remove(service);
    final newServices = <Service>[
      service,
      ...services,
    ];
    final value = _State(
        quickServices: Services(
      services: newServices,
      totalCount: state.value!.quickServices.totalCount,
    ));
    state = AsyncData(value);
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

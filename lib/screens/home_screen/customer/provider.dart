import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../routers/app_routes.dart';
import '../../../../services/models/service.dart';
import '../../../../utils/providers.dart';

class _State {
  _State({
    this.quickServices = const ServicesModel(),
  });

  final ServicesModel quickServices;

  _State copyWith({
    ServicesModel? quickServices,
  }) {
    return _State(
      quickServices: quickServices ?? this.quickServices,
    );
  }
}

class _AsyncNotifier extends AsyncNotifier<_State> {
  late final apiService = ref.read(apiServiceProvider);

  @override
  Future<_State> build() async {
    final quickServices = await apiService.services.getServices();

    return _State(
      quickServices: quickServices,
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
        quickServices: ServicesModel(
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

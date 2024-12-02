import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../routers/app_routes.dart';
import '../../../../services/models/service.dart';
import '../../../../utils/providers.dart';
import '../../../services/controller/services.dart';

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
  late ServicesController _quickServices;

  @override
  Future<_State> build() async {
// <<<<<<< HEAD
//     final quickServices = await apiService.services.getServices();
//
// =======
    _quickServices = await _initializeAuth();
// >>>>>>> a8165641f51321b1cf15c62100419fcf6fdafe1e
    return _State(
      quickServices: await _quickServices.getServices(),
    );
  }

// <<<<<<< HEAD
//   void onQuickRequest(BuildContext context, int id) {
//     final List<Service> services = state.value!.quickServices.services;
//     final service = services.singleWhere((s) => s.id == id);
//     services.remove(service);
//     final newServices = <Service>[
//       service,
//       ...services,
//     ];
//     final value = _State(
//         quickServices: ServicesModel(
//       services: newServices,
//       totalCount: state.value!.quickServices.totalCount,
//     ));
//     state = AsyncData(value);
//     pushNamed(context, AppRoutes.vendorList.routeName, arguments: id);
//   }
// =======
  Future<ServicesController> _initializeAuth() async {
    final apiServices = await ref.read(apiServiceProvider.future);
    return apiServices.services;
  }

  void onQuickRequest(BuildContext context, int id) =>
      pushNamed(context, AppRoutes.vendorList.routeName, arguments: id);

// >>>>>>> a8165641f51321b1cf15c62100419fcf6fdafe1e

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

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

class _AsyncNotifier extends AutoDisposeAsyncNotifier<_State> {
  late final apiService = ref.read(apiServiceProvider);

  @override
  Future<_State> build() async {
    final quickServices = await apiService.services.getServices();
    return _State(
      quickServices: quickServices,
    );
  }

  void onQuickRequest(BuildContext context, int id) =>
      pushNamed(context, AppRoutes.vendorList.routeName, arguments: id);

  void onMoreQuickRequest(BuildContext context) =>
      pushNamed(context, AppRoutes.vendorList.routeName);
}

final customerHomeFutureProvider =
AutoDisposeAsyncNotifierProvider<_AsyncNotifier, _State>(
    _AsyncNotifier.new);

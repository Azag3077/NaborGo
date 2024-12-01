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

class _AsyncNotifier extends AutoDisposeAsyncNotifier<_State> {
  late final apiService = ref.read(apiServiceProvider);
  late ServicesController _quickServices;
  @override
  Future<_State> build() async {
    _quickServices = await _initializeAuth();
    return _State(
      quickServices: await _quickServices.getServices(),
    );
  }

  Future<ServicesController> _initializeAuth() async {
    final apiServices = await ref.read(apiServiceProvider.future);
    return apiServices.services;
  }

  void onQuickRequest(BuildContext context, int id) =>
      pushNamed(context, AppRoutes.vendorList.routeName, arguments: id);

  void onMoreQuickRequest(BuildContext context) =>
      pushNamed(context, AppRoutes.vendorList.routeName);
}

final customerHomeFutureProvider =
AutoDisposeAsyncNotifierProvider<_AsyncNotifier, _State>(
    _AsyncNotifier.new);

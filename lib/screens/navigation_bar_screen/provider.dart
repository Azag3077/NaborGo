import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../utils/providers.dart';
import '../../core/services/fcm_helper.dart';
import '../../data/network/api_services/user.dart';

final streamProvider = StreamProvider<int>((ref) async* {
  yield* Stream.periodic(const Duration(seconds: 1), (count) => count);
});

class _Notifier extends AutoDisposeNotifier<int> {
  @override
  int build() {
    ref.listen(positionStreamProvider, _updateUserCoordinate);
    FCMHelper.initialize();
    return 0;
  }

  Future<void> _updateUserCoordinate(_, AsyncValue<Position?> next) async {
    final isGuest = ref.watch(userProfileProvider)!.isGuest;
    if (isGuest || next.value == null) return;

    final _ = await UserApiService.updateCoordinates(
      latitude: next.value!.latitude,
      longitude: next.value!.longitude,
    );
  }

  void updatePageIndex(int index) => state = index;
}

final navigationScreenProvider =
    AutoDisposeNotifierProvider<_Notifier, int>(_Notifier.new);

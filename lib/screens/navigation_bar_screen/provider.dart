import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../utils/providers.dart';

final streamProvider = StreamProvider<int>((ref) async* {
  yield* Stream.periodic(const Duration(seconds: 1), (count) => count);
});

class _Notifier extends AutoDisposeNotifier<int> {
  // late final apiService = ref.read(apiServiceProvider.future);

  @override
  int build() {
    ref.listen(positionStreamProvider, _updateUserCoordinate);
    return 0;
  }

  Future<void> _updateUserCoordinate(_, AsyncValue<Position?> next) async {
    final isGuest = ref.watch(userProfileProvider)!.isGuest;
    if (isGuest || next.value == null) return;

    final apiService = await ref.read(apiServiceProvider.future);

    final _ = await apiService.user.updateCoordinates(
      latitude: next.value!.latitude,
      longitude: next.value!.longitude,
    );
  }

  void updatePageIndex(int index) => state = index;
}

final navigationScreenProvider =
    AutoDisposeNotifierProvider<_Notifier, int>(_Notifier.new);

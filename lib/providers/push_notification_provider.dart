import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../utils/providers.dart';


class _PushNotificationAsyncNotifier extends AutoDisposeAsyncNotifier {
  

  @override
  Future<void> build() async {
  }

  Future<void> updateToken(String token) async {
    final apiService = await ref.read(apiServiceProvider.future);
    await apiService.deviceTokens.update(token);
  }
}

final deviceTokenProvider = AutoDisposeAsyncNotifierProvider(_PushNotificationAsyncNotifier.new);
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../pages/post_and_regular_order_details/regular/customer/provider.dart';
import '../../../pages/post_and_regular_order_details/regular/page.dart';
import '../../../utils/toast.dart';
import '../../chat/chat_hub.dart';
import '../../navigation_bar_screen/unattended_order_count_notifier.dart';
import 'provider.dart';

class ChatHubNotifier extends StateNotifier<void> {
  final Ref ref;
  final ChatHub _chatHub;

  ChatHubNotifier(this.ref, String hubUrl)
      : _chatHub = ChatHub(hubUrl),
        super(null) {
    _connectAndRegister();
  }

  ChatHub get hub => _chatHub;

  Future<void> _connectAndRegister() async {
    // Registering these handlers first — They will persist after reconnect
    _chatHub.onUnattendedOrderCountIncremented((orderId) {
      ref.read(unattendedOrderCountProvider.notifier).increment(orderId);
    });

    _chatHub.onOrderStatusChanged((data) async {
      try {
        final orderId = data['id'] as String?;
        final isPost = data['postId'] != null;

        ref.invalidate(customerPendingActionsProvider);

        final activeId = ref.read(activeOrderDetailsIdProvider);
        if (activeId == orderId) {
          final arg = (orderId!, false); // fetchFull = false
          final provider = isPost
              ? customerRegularOrderDetailsAsyncNotifierProvider(arg)
              : customerRegularOrderDetailsAsyncNotifierProvider(arg);

          ref.invalidate(provider);

          await ref.read(provider.future);
        }
      } catch (e, stack) {
        debugPrint('⚠️ Error in onOrderStatusChanged: $e\n$stack');
        showToast('Something went wrong updating the order.'); // Optional
      }
    });

    _chatHub.onPostDetailStatusChanged((data) {
      //ref.invalidate(customerPendingActionsProvider);
    });

    _chatHub.setOnReconnected(() {
      ref.invalidate(customerPendingActionsProvider);
    });

    _chatHub.setOnDisconnected((error) {
      showToast('Connection lost. Reconnecting...');
    });

    await _chatHub.connect();
  }
}
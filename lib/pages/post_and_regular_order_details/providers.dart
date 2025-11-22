import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/bottom_sheet_layout.dart';
import '../../data/network/api_services/orders.dart';
import '../../routers/router.dart';
import '../../screens/chat/chat_screen.dart';
import '../../screens/chat/chat_screen_args.dart';
import '../../utils/dail_contact.dart';
import '../../utils/providers.dart';
import '../../utils/snack_bar.dart';
import '../dispute/page.dart';
import '../issue_report/page.dart';
import '../order_details/regular/components/modals.dart';
import '../order_details/regular/customer/provider.dart';
import '../order_details/regular/customer/unread_chat_count_notifier.dart';

/// The state [OrderDetailsPageState] and methods in the notifier
/// [OrderDetailsPageNotifier] are used by all the orders.
///
/// The orders:
/// [CustomerPostOrderDetailsPage],
/// [VendorPostOrderDetailsPage],
/// [CustomerRegularOrderDetailsPage] and
/// [VendorRegularOrderDetailsPage]
///

/// Tracks the currently opened order details page
final activeOrderDetailsIdProvider = StateProvider<String?>((_) => null);

class RegularOrderProviderArg {
  const RegularOrderProviderArg({
    required this.orderId,
    this.fetchFull = false,
  });

  final String orderId;
  final bool fetchFull;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is RegularOrderProviderArg &&
            runtimeType == other.runtimeType &&
            fetchFull == other.fetchFull &&
            orderId == other.orderId;
  }

  @override
  int get hashCode => orderId.hashCode;
}

final orderDetailsPageStateProvider = NotifierProviderFamily<
    OrderDetailsPageNotifier,
    OrderDetailsPageState,
    String>(OrderDetailsPageNotifier.new);

enum BtnLoadingStates {
  accept,
  decline,
  cancel,
  mark,
  confirmInProgress,
  serviceNotStarted,
}

class OrderDetailsPageState {
  const OrderDetailsPageState({
    this.isSilentlyReloading = false,
    this.imageGridIsExpanded = true,
    this.buttonLoadingStates = const {},
  });

  final bool isSilentlyReloading;
  final bool imageGridIsExpanded;
  final Set<BtnLoadingStates> buttonLoadingStates;

  OrderDetailsPageState copyWith({
    bool? isSilentlyReloading,
    bool? imageGridIsExpanded,
    Set<BtnLoadingStates>? buttonLoadingStates,
  }) {
    return OrderDetailsPageState(
      isSilentlyReloading: isSilentlyReloading ?? this.isSilentlyReloading,
      imageGridIsExpanded: imageGridIsExpanded ?? this.imageGridIsExpanded,
      buttonLoadingStates: buttonLoadingStates ?? this.buttonLoadingStates,
    );
  }

  Set<BtnLoadingStates> get _list => buttonLoadingStates;

  bool get isAccepting => _list.contains(BtnLoadingStates.accept);

  bool get isDeclining => _list.contains(BtnLoadingStates.decline);

  bool get isMarking => _list.contains(BtnLoadingStates.mark);

  bool get isCanceling => _list.contains(BtnLoadingStates.cancel);

  bool get isConfirmingProgress =>
      _list.contains(BtnLoadingStates.confirmInProgress);

  bool get isReportingNotStarted =>
      _list.contains(BtnLoadingStates.serviceNotStarted);
}

class OrderDetailsPageNotifier
    extends FamilyNotifier<OrderDetailsPageState, String> {
  @override
  OrderDetailsPageState build(String arg) => const OrderDetailsPageState();

  void updateSilentlyReloading(bool value) =>
      state = state.copyWith(isSilentlyReloading: value);

  void toggleImageGridExpansion() =>
      state = state.copyWith(imageGridIsExpanded: !state.imageGridIsExpanded);

  void updateLoadingButton(BtnLoadingStates btn, bool append) {
    if (append) {
      final value = {...state.buttonLoadingStates, btn};
      state = state.copyWith(buttonLoadingStates: value);
    } else {
      final values = Set.from(state.buttonLoadingStates);
      values.remove(btn);
      state = state.copyWith(buttonLoadingStates: {...values});
    }
  }

  Future<DateTime?> cancelOrder(
    BuildContext context, [
    String? message,
  ]) async {
    final notifier = ValueNotifier<bool>(false);

    DateTime? result;

    await showDialog<bool?>(
      context: context,
      builder: (_) => CancelAlertModal(
        message: message,
        notifier: notifier,
        callback: (context, [_]) async => result = await _cancelOrder(context),
      ),
    );

    notifier.dispose();

    return result;
  }

  Future<DateTime?> _cancelOrder(BuildContext context) async {
    updateLoadingButton(BtnLoadingStates.cancel, true);
    final response = await OrdersController.cancelOrderPrice(arg);
    updateLoadingButton(BtnLoadingStates.cancel, false);

    if (!context.mounted) return null;

    if (response.hasError) {
      showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
      return null;
    }

    showSnackBar(
      'Order canceled successfully!',
      SnackBarType.success,
    );
    
    // Invalidate pending actions to remove the banner immediately
    ref.invalidate(pendingActionsProvider);
    
    pop(context);
    return response.data!.statusDateChanged;
  }

  void enterDisputeThreadPage(BuildContext context, bool isPost) =>
      pushNamed(context, DisputePage.routeName, arguments: (arg, isPost));

  void enterUserChatPage(
    BuildContext context,
    String username,
    String? profileImage,
    bool isPost, [
    String? phoneNumber,
  ]) {
    ref.read(unreadOrderChatCountProvider.notifier).reset(arg);
    pushNamed(
      context,
      ChatScreen.routeName,
      arguments: ChatScreenArgs(
        isRegularOrder: !isPost,
        orderId: arg,
        photoFileUri: profileImage,
        username: username,
        phoneNumber: phoneNumber,
      ),
    );
  }

  void openUserAddressOnMap(String address) => openAddressOnMap(address);

  void showCallUserModal(
    BuildContext context,
    String username, [
    String? phoneNumber,
  ]) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return BottomSheetLayout(
          title: 'Call $username',
          pryButtonText: 'In-App Call',
          secButtonText: 'Dial Number',
          onPryButton: () {
            pop(context);
            showSnackBar('Feature coming soon');
          },
          onSecButton: () {
            pop(context);
            if (phoneNumber != null && phoneNumber.isNotEmpty) {
              dialContact(phoneNumber);
            } else {
              showSnackBar('Phone number not available');
            }
          },
        );
      },
    );
  }

  Future<dynamic> reportIssue(BuildContext context, bool isPost) async =>
      await pushNamed(context, IssueReportPage.routeName,
          arguments: OrderDetailsRequest(id: arg, isPost: isPost));
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/error_banner.dart';
import '../../../components/network_error_widget.dart';
import '../../../components/scrollview.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../data/enums.dart';
import '../../../data/models/orders.dart';
import '../../../pages/unauthenticated/page.dart';
import '../../../screens/home_screen/customer/components/home_card.dart';
import '../../../utils/providers.dart';
import '../components/order_card.dart';
import 'provider.dart';

class CustomerOrderTabBarView extends ConsumerWidget {
  const CustomerOrderTabBarView({super.key});

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final dynamic userProfile = ref.watch(userProfileProvider)!;

    if (userProfile.isGuest) {
      return const UnAuthenticatedPage('view your orders and activities.');
    }

    final stateAsyncValue = ref.watch(customerOrdersPageProvider);
    final notifier = ref.read(customerOrdersPageProvider.notifier);

    final OrderSortMode sortMode = ref.watch(customerOrderSortModeProvider);

    // Check if we have an error with cached data
    final hasErrorWithData =
        stateAsyncValue.hasValue && notifier.lastError != null;

    return stateAsyncValue.when(
      loading: () => const ServiceLoadingListView(length: 7),
      error: (final Object error, final StackTrace stackTrace) {
        return NetworkErrorWidget(
          error: error,
          stackTrace: stackTrace,
          actionCallback: notifier.onRetry,
        );
      },
      data: (final dynamic state) {
        if (state.data.isEmpty) {
          return Column(
            children: [
              if (hasErrorWithData)
                ErrorBanner(message: getErrorMessage(notifier.lastError)),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32.0.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          padding: EdgeInsets.all(32.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFF066DD1).withOpacity(0.08),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.receipt_long_outlined,
                            color: const Color(0xFF066DD1),
                            size: 80.sp,
                          ),
                        ),
                        SizedBox(height: 32.h),
                        Text(
                          'No Orders Yet',
                          style: TextStyle(
                            fontSize: 24.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1F2937),
                            letterSpacing: -0.5,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          'Your booking history will appear here once you start requesting services from vendors.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15.sp,
                            color: const Color(0xFF6B7280),
                            fontWeight: FontWeight.w400,
                            height: 1.5,
                          ),
                        ),
                        SizedBox(height: 32.h),
                        FilledButton(
                          onPressed: () => notifier.onRequestVendor(context),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF066DD1),
                            padding: EdgeInsets.symmetric(
                              horizontal: 32.w,
                              vertical: 16.h,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(Icons.search, size: 20.sp),
                              SizedBox(width: 10.w),
                              Text(
                                'Search for Vendors',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        // --- Helper: single source of truth for "requires attention" ---
        bool requiresAttentionFor(final RegularOrder order) {
          // Always attention
          if (order.onHold ||
              order.status == RegularOrderStatus.$AwaitingPayment ||
              order.status == RegularOrderStatus.$PendingStartConfirmation) {
            return true;
          }

          // Accepted + Regular (not from post)
          if (order.status == RegularOrderStatus.$Accepted && order.postId == null) {
            // Vendor marked as started, customer needs to confirm
            if (order.startAgreementReinitiated == true) {
              return true;
            }
            // Vendor proposed a price, customer needs to respond
            if (order.price != null && !order.priceLastProposedByCurrentUser) {
              return true;
            }
          }

          return false;
        }

        // Sorting helper
        int updatedNewest(final RegularOrder a, final RegularOrder b) =>
            b.statusDateChanged.compareTo(a.statusDateChanged);

        // ----------------------------
        // Mode A: Updated (Newest) — flat unified list
        // ----------------------------
        if (sortMode == OrderSortMode.newest) {
          final List<RegularOrder> flat = <RegularOrder>[...state.data];

          final List<_SectionOrOrder> displayList = <_SectionOrOrder>[
            if (hasErrorWithData) _SectionOrOrder.header('__error__'),
            _SectionOrOrder.header('__sort__'),
            ...flat.map(_SectionOrOrder.order),
          ];

          return PaginatedScrollView(
            onRefresh: notifier.onRefresh,
            onFetch: notifier.onFetch,
            data: displayList,
            totalCount: state.totalCount,
            padding: EdgeInsets.fromLTRB(16.0.w, 10.0.h, 16.0.w, 16.0.h),
            itemBuilder: (_, final int index) {
              final _SectionOrOrder item = displayList[index];

              if (item.isHeader && item.header == '__error__') {
                return const ErrorBanner();
              }

              if (item.isHeader && item.header == '__sort__') {
                return _SortBar(
                  mode: sortMode,
                  onChanged: (final OrderSortMode value) => ref
                      .read(customerOrderSortModeProvider.notifier)
                      .state = value,
                );
              }

              final RegularOrder order = item.order!;
              final bool isAttention = requiresAttentionFor(order);

              return OrderCard(
                name: order.otherPartyName,
                price: order.price,
                serviceAction: order.serviceAction,
                datetime: order.statusDateChanged,
                status: order.status,
                isOnHold: order.onHold,
                isCurrentUserCustomer: order.isCurrentUserCustomer,
                isRegularOrder: order.postId == null,
                isAttention: isAttention,
                priceLastProposedByCurrentUser:
                    order.priceLastProposedByCurrentUser,
                priceAgreed: order.priceAgreed ?? false,
                onPressed: () => notifier.onPressed(context, order),
              );
            },
          );
        }

        // ----------------------------
        // Mode B: Default — grouped sections (existing behavior)
        // ----------------------------
        final List<RegularOrder> requiresAttention = <RegularOrder>[];
        final List<RegularOrder> active = <RegularOrder>[];
        final List<RegularOrder> completedCancelled = <RegularOrder>[];

        for (final RegularOrder order in state.data) {
          final bool isCompleted =
              order.status == RegularOrderStatus.$Completed;
          final bool isCancelled =
              order.status == RegularOrderStatus.$Cancelled ||
                  order.status == RegularOrderStatus.$Rejected;

          final bool attention = requiresAttentionFor(order);

          if (attention) {
            requiresAttention.add(order);
          } else if (!isCompleted && !isCancelled) {
            active.add(order);
          } else {
            completedCancelled.add(order);
          }
        }

        // keep your existing “by date inside block” behavior
        requiresAttention.sort(updatedNewest);
        active.sort(updatedNewest);
        completedCancelled.sort(updatedNewest);

        final List<_SectionOrOrder> displayList = <_SectionOrOrder>[
          if (hasErrorWithData) _SectionOrOrder.header('__error__'),
          _SectionOrOrder.header('__sort__'),
          if (requiresAttention.isNotEmpty)
            _SectionOrOrder.header('Requires Attention (Active)'),
          ...requiresAttention.map(_SectionOrOrder.order),
          if (active.isNotEmpty) _SectionOrOrder.header('Active'),
          ...active.map(_SectionOrOrder.order),
          if (completedCancelled.isNotEmpty)
            _SectionOrOrder.header('Completed / Cancelled'),
          ...completedCancelled.map(_SectionOrOrder.order),
        ];

        return PaginatedScrollView(
          onRefresh: notifier.onRefresh,
          onFetch: notifier.onFetch,
          data: displayList,
          totalCount: state.totalCount,
          padding: EdgeInsets.fromLTRB(16.0.w, 10.0.h, 16.0.w, 16.0.h),
          itemBuilder: (_, final int index) {
            final _SectionOrOrder item = displayList[index];

            if (item.isHeader && item.header == '__error__') {
              return ErrorBanner(message: getErrorMessage(notifier.lastError));
            }

            if (item.isHeader && item.header == '__sort__') {
              return _SortBar(
                mode: sortMode,
                onChanged: (final OrderSortMode value) => ref
                    .read(customerOrderSortModeProvider.notifier)
                    .state = value,
              );
            }

            if (item.isHeader) {
              return Padding(
                padding: EdgeInsets.only(top: 15.0.h, bottom: 3.0.h),
                child: Text(
                  item.header!,
                  style: Work4MeTextStyle.body2SemiBold.copyWith(
                    fontSize: 16.0.sp,
                    color: Colors.black87,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              );
            }

            final RegularOrder order = item.order!;
            final bool isAttention = requiresAttentionFor(order);

            return OrderCard(
              name: order.otherPartyName,
              price: order.price,
              serviceAction: order.serviceAction,
              datetime: order.statusDateChanged,
              status: order.status,
              isOnHold: order.onHold,
              isCurrentUserCustomer: order.isCurrentUserCustomer,
              isRegularOrder: order.postId == null,
              isAttention: isAttention,
              priceLastProposedByCurrentUser:
                  order.priceLastProposedByCurrentUser,
              priceAgreed: order.priceAgreed ?? false,
              onPressed: () => notifier.onPressed(context, order),
            );
          },
        );
      },
    );
  }
}

class _SortBar extends StatelessWidget {
  const _SortBar({required this.mode, required this.onChanged});

  final OrderSortMode mode;
  final ValueChanged<OrderSortMode> onChanged;

  String get _label =>
      mode == OrderSortMode.defaultOrder ? 'Default' : 'Updated (Newest)';

  IconData get _labelIcon => mode == OrderSortMode.defaultOrder
      ? Icons.tune_rounded
      : Icons.history_rounded;

  @override
  Widget build(final BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    // Pill visuals
    final Color pillBg = isDark ? const Color(0xFF2B2F33) : Colors.white;
    final Color pillBorder =
        isDark ? const Color(0xFF3A4046) : const Color(0xFFD7DCE2);
    final Color textColor =
        isDark ? const Color(0xFFE6E8EA) : const Color(0xFF2C3136);
    final Color subColor =
        isDark ? const Color(0xFFAAB0B6) : const Color(0xFF61666B);

    return Padding(
      padding: EdgeInsets.only(bottom: 4.0.h),
      child: Row(
        children: <Widget>[
          Icon(Icons.sort_rounded, size: 16.0, color: subColor),
          SizedBox(width: 6.0.w),
          Text('Sort by',
              style: TextStyle(fontWeight: FontWeight.w700, color: textColor)),
          const Spacer(),
          Material(
            color: pillBg,
            elevation: isDark ? 0 : 1,
            shadowColor: Colors.black.withValues(alpha: .04),
            shape: StadiumBorder(side: BorderSide(color: pillBorder, width: 1)),
            clipBehavior: Clip.antiAlias,
            child: PopupMenuButton<OrderSortMode>(
              tooltip: 'Change sort',
              initialValue: mode,
              onSelected: onChanged,
              offset: const Offset(0, 8),
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0.r),
              ),
              constraints: const BoxConstraints(minWidth: 220),
              itemBuilder: (final BuildContext ctx) =>
                  <PopupMenuEntry<OrderSortMode>>[
                _menuItem(
                  value: OrderSortMode.defaultOrder,
                  title: 'Default',
                  subtitle: 'Keep current grouping/order',
                  icon: Icons.tune_rounded,
                  isSelected: mode == OrderSortMode.defaultOrder,
                  textColor: textColor,
                  subColor: subColor,
                ),
                _menuItem(
                  value: OrderSortMode.newest,
                  title: 'Updated (Newest)',
                  subtitle: 'Latest activity at the top',
                  icon: Icons.history_rounded,
                  isSelected: mode == OrderSortMode.newest,
                  textColor: textColor,
                  subColor: subColor,
                ),
              ],
              child: Padding(
                padding:
                    EdgeInsets.symmetric(horizontal: 12.0.w, vertical: 7.0.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(_labelIcon, size: 16.0, color: subColor),
                    SizedBox(width: 6.0.w),
                    Text(
                      _label,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: textColor,
                        letterSpacing: 0.2,
                      ),
                    ),
                    SizedBox(width: 2.0.w),
                    Icon(Icons.arrow_drop_down_rounded, color: subColor),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<OrderSortMode> _menuItem({
    required OrderSortMode value,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required Color textColor,
    required Color subColor,
  }) {
    return PopupMenuItem<OrderSortMode>(
      value: value,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18.0, color: subColor),
          const SizedBox(width: 10.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (isSelected)
                      Icon(Icons.check_rounded, size: 16.0, color: subColor),
                  ],
                ),
                const SizedBox(height: 2.0),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: subColor,
                    fontSize: 12.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionOrOrder {
  _SectionOrOrder.header(this.header) : order = null;

  _SectionOrOrder.order(this.order) : header = null;

  final String? header;
  final RegularOrder? order;

  bool get isHeader => header != null;
}

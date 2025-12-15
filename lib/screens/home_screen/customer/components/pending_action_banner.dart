import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/buttons.dart';
import '../../../../constants/text_style_constants.dart';
import '../../../../constants/color_constants.dart'; // <— to use epicBlue
import '../../../../data/enums.dart';
import '../../../../data/models/order_pending_action.dart';
import '../../../../pages/order_details/regular/components/banner.dart';
import 'accepted_action_banner.dart';

enum BannerStripeEffect { shimmer, static_ }

class PendingActionBanner extends StatefulWidget {
  const PendingActionBanner({
    super.key,
    required this.order,
    required this.currentUserId,
    required this.onViewOrder,
    required this.onCancelOrder,
    this.onConfirmStart,
    this.onMakePayment,
    this.onRateVendor,
    this.onRequestNewVendor,
    this.onDismiss,
    this.stripeEffect = BannerStripeEffect.shimmer,
    this.activeOrderId,
  });

  final OrderPendingAction order;
  final String currentUserId;
  final VoidCallback onViewOrder;
  final VoidCallback onCancelOrder;

  // Optional CTAs (shown if provided)
  final VoidCallback? onConfirmStart;
  final VoidCallback? onMakePayment;
  final VoidCallback? onRateVendor;
  final VoidCallback? onRequestNewVendor;
  final VoidCallback? onDismiss; // For dismissing completed orders

  final BannerStripeEffect stripeEffect;

  /// The order ID that the user is currently viewing (if any).
  /// If this matches order.id, the "View Order" button will be hidden.
  final String? activeOrderId;

  bool get isCurrentUserCustomer => order.customerUserId == currentUserId;

  @override
  State<PendingActionBanner> createState() => _PendingActionBannerState();
}

class _PendingActionBannerState extends State<PendingActionBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerController;
  bool get _isCustomer => widget.isCurrentUserCustomer;

  bool get _isAttentionState {
    final RegularOrderStatus s = widget.order.status;
    return s == RegularOrderStatus.$PendingStartConfirmation ||
        s == RegularOrderStatus.$AwaitingPayment;
  }

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    if (widget.order.status == RegularOrderStatus.$Accepted) {
      return AcceptedOrderBanner(
        order: widget.order,
        currentUserId: widget.currentUserId,
        onViewOrder: widget.onViewOrder,
        onCancelOrder: widget.onCancelOrder,
      );
    }

    final _BannerConfig cfg = _resolveConfig(widget.order.status, _isCustomer);

    final bool isAwaitingPayment =
        widget.order.status == RegularOrderStatus.$AwaitingPayment;

    return AnimatedAlertBanner(
      delay: const Duration(milliseconds: 40),
      duration: const Duration(milliseconds: 400),
      borderRadius: BorderRadius.circular(20.0.r),
      orderId: widget.order.id,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.0.w, 0, 16.0.w, 14.0.h),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _getBackgroundGradient(cfg.status),
            ),
            borderRadius: BorderRadius.circular(20.0.r),
            border: Border.all(
              color: cfg.color.withValues(alpha: 0.15),
              width: 1.5,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: cfg.color.withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
                spreadRadius: -2,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (!isAwaitingPayment) _buildLeftStripe(cfg.color),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    isAwaitingPayment ? 16.w : 12.w,
                    isAwaitingPayment ? 18.h : 12.h,
                    16.w,
                    18.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          _buildStatusIcon(cfg),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  _titleText(cfg.status),
                                  style:
                                      Work4MeTextStyle.body2SemiBold.copyWith(
                                    fontSize: 16.spMin,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.3,
                                    height: 1.2,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (isAwaitingPayment) ...[
                                  SizedBox(height: 2.h),
                                  Row(
                                    children: <Widget>[
                                      Icon(
                                        Icons.schedule_rounded,
                                        size: 12.w,
                                        color: Colors.grey.shade600,
                                      ),
                                      SizedBox(width: 4.w),
                                      Flexible(
                                        child: Text(
                                          'Vendor waiting for payment',
                                          style: Work4MeTextStyle.body3Regular
                                              .copyWith(
                                            fontSize: 11.5.spMin,
                                            color: Colors.grey.shade600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          SizedBox(width: 8.w),
                          _StatusPill(label: cfg.pillLabel, color: cfg.color),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        _descriptionText(cfg.status),
                        style: Work4MeTextStyle.body3Regular.copyWith(
                          fontSize: 13.5.spMin,
                          color: Colors.grey.shade700,
                          height: 1.4,
                          letterSpacing: 0.1,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Wrap(
                          spacing: 8.w,
                          runSpacing: 6.h,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: _buildActions(cfg.status),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // VISUALS

  Widget _buildLeftStripe(final Color color) {
    final double width = 5.w;
    final double height = 110.h;
    final bool isAwaitingPayment =
        widget.order.status == RegularOrderStatus.$AwaitingPayment;

    if (_isAttentionState &&
        widget.stripeEffect == BannerStripeEffect.shimmer) {
      return AnimatedBuilder(
        animation: _shimmerController,
        builder: (context, child) {
          final double t = _shimmerController.value;
          final Alignment begin = Alignment(-1.0 + 2.0 * t, 0);
          final Alignment end = Alignment(0.0 + 2.0 * t, 0);
          return Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.r),
                bottomLeft: Radius.circular(20.r),
              ),
              gradient: LinearGradient(
                begin: begin,
                end: end,
                colors: <Color>[
                  color.withValues(alpha: 0.3),
                  color.withValues(alpha: 1.00),
                  color.withValues(alpha: 0.3),
                ],
                stops: const <double>[0.0, 0.5, 1.0],
              ),
            ),
          );
        },
      );
    }

    // Special gradient stripe for awaiting payment
    if (isAwaitingPayment) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              const Color(0xFF3B82F6), // Brighter blue at top
              const Color(0xFFEA580C), // Orange at bottom
            ],
          ),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.r),
            bottomLeft: Radius.circular(20.r),
          ),
        ),
      );
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            color,
            color.withValues(alpha: 0.7),
          ],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          bottomLeft: Radius.circular(20.r),
        ),
      ),
    );
  }

  Widget _buildStatusIcon(final _BannerConfig cfg) {
    final bool isAwaitingPayment =
        widget.order.status == RegularOrderStatus.$AwaitingPayment;

    return Container(
      width: 48.w,
      height: 48.w,
      decoration: BoxDecoration(
        color: isAwaitingPayment ? null : cfg.color.withValues(alpha: 0.15),
        gradient: isAwaitingPayment
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  const Color(0xFFEA580C),
                  const Color(0xFFF97316),
                ],
              )
            : null,
        shape: BoxShape.circle,
        border: Border.all(
          color: isAwaitingPayment
              ? Colors.transparent
              : cfg.color.withValues(alpha: 0.2),
          width: 1.5,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: isAwaitingPayment
                ? const Color(0xFFEA580C).withValues(alpha: 0.3)
                : cfg.color.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: -2,
          ),
        ],
      ),
      child: Center(
        child: Icon(
          cfg.icon,
          size: 22.w,
          color: isAwaitingPayment ? Colors.white : cfg.color,
        ),
      ),
    );
  }

  // ACTIONS

  List<Widget> _buildActions(final RegularOrderStatus status) {
    final List<Widget> actions = <Widget>[];

    actions.add(
      ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 150.0.w),
        child: CustomFilledButton(
          text: 'View Order',
          onPressed: widget.onViewOrder,
        ),
      ),
    );

    if (_isCustomer) {
      switch (status) {
        case RegularOrderStatus.$PendingStartConfirmation:
          if (widget.onConfirmStart != null) {
            actions.insert(
                0,
                CustomTextButton(
                    text: 'Confirm start', onPressed: widget.onConfirmStart!));
          }
          break;
        case RegularOrderStatus.$AwaitingPayment:
          if (widget.onMakePayment != null) {
            actions.insert(
              0,
              Expanded(
                child: FilledButton.icon(
                  onPressed: widget.onMakePayment!,
                  style: FilledButton.styleFrom(
                    backgroundColor: epicBlue,
                    foregroundColor: Colors.white,
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 11.h),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0.r)),
                  ),
                  icon: Icon(Icons.payment, size: 16.w),
                  label: Text(
                    'Pay Now',
                    style: Work4MeTextStyle.body3Regular.copyWith(
                      fontSize: 13.spMin,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          }
          break;
        case RegularOrderStatus.$Completed:
          final bool hasReviewed = widget.order.hasReviewed ?? false;
          if (widget.onRateVendor != null && !hasReviewed) {
            actions.insert(
                0,
                CustomTextButton(
                    text: 'Rate vendor', onPressed: widget.onRateVendor!));
          }
          break;
        case RegularOrderStatus.$Rejected:
        case RegularOrderStatus.$Cancelled:
          if (widget.onRequestNewVendor != null) {
            actions.insert(
                0,
                CustomTextButton(
                    text: 'Find new vendor',
                    onPressed: widget.onRequestNewVendor!));
          }
          break;
        default:
          break;
      }
    }

    // Dismiss button for completed orders (available to both customer and vendor)
    if (status == RegularOrderStatus.$Completed && widget.onDismiss != null) {
      actions.insert(
          0, CustomTextButton(text: 'Dismiss', onPressed: widget.onDismiss!));
    }

    if (_isCustomer &&
        (status == RegularOrderStatus.$Pending ||
            status == RegularOrderStatus.$Available ||
            status == RegularOrderStatus.$Created ||
            status == RegularOrderStatus.$Active)) {
      actions.insert(
        0,
        CustomTextButton(
          text: 'Cancel',
          onPressed: widget.onCancelOrder,
          textColor: Colors.red.shade600,
        ),
      );
    }

    return actions;
  }

  // COPY

  String _titleText(final RegularOrderStatus status) {
    switch (status) {
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Created:
      case RegularOrderStatus.$Available:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Lost:
        return _isCustomer ? 'Awaiting vendor' : 'New request';
      case RegularOrderStatus.$PendingStartConfirmation:
        return _isCustomer ? 'Confirm start' : 'Start confirmation pending';
      case RegularOrderStatus.$Started:
        return _isCustomer ? 'Work in progress' : 'You’re working';
      case RegularOrderStatus.$AwaitingPayment:
        return _isCustomer ? 'Payment required' : 'Awaiting payment';
      case RegularOrderStatus.$Completed:
        return _isCustomer ? 'Order Completed!' : 'Order Completed!';
      case RegularOrderStatus.$Rejected:
        return _isCustomer ? 'Request rejected' : 'You rejected';
      case RegularOrderStatus.$Cancelled:
        return 'Order cancelled';
      default:
        return '';
    }
  }

  String _descriptionText(final RegularOrderStatus status) {
    switch (status) {
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Created:
      case RegularOrderStatus.$Available:
      case RegularOrderStatus.$Active:
        final agentNoun = widget.order.serviceAgentNoun ?? 'vendor';
        return _isCustomer
            ? 'Waiting for the ${agentNoun.toLowerCase()} to accept your request.'
            : 'Review the details and accept if suitable.';
      case RegularOrderStatus.$PendingStartConfirmation:
        final agentNoun = widget.order.serviceAgentNoun ?? 'vendor';
        return _isCustomer
            ? 'The ${agentNoun.toLowerCase()} requested to start. Please confirm so they can begin.'
            : 'Waiting for customer to confirm start.';
      case RegularOrderStatus.$Started:
        final agentNoun = widget.order.serviceAgentNoun ?? 'vendor';
        return _isCustomer
            ? 'The ${agentNoun.toLowerCase()} has started working on your request.'
            : 'Stay focused and keep the customer updated.';
      case RegularOrderStatus.$AwaitingPayment:
        return _isCustomer
            ? 'Service completed successfully. Please process payment to close this order.'
            : 'Service completed. Waiting for customer payment.';
      case RegularOrderStatus.$Completed:
        if (_isCustomer) {
          final bool hasReviewed = widget.order.hasReviewed ?? false;
          final agentNoun = widget.order.serviceAgentNoun ?? 'vendor';
          return hasReviewed
              ? 'Thank you for using NaborGo! This order is completed.'
              : 'Thank you for using NaborGo! Help others by rating your experience with this ${agentNoun.toLowerCase()}.';
        } else {
          return 'Great job! This order is completed and payment has been received.';
        }
      case RegularOrderStatus.$Rejected:
        final agentNoun = widget.order.serviceAgentNoun ?? 'vendor';
        return _isCustomer
            ? 'This ${agentNoun.toLowerCase()} rejected the request. You can request a new ${agentNoun.toLowerCase()}.'
            : 'You rejected this request.';
      case RegularOrderStatus.$Cancelled:
        return 'This order was cancelled.';
      default:
        return '';
    }
  }

  // STATUS VISUAL CONFIG

  List<Color> _getBackgroundGradient(RegularOrderStatus status) {
    switch (status) {
      case RegularOrderStatus.$AwaitingPayment:
        return [
          Colors.white,
          const Color(0xFFFFF7ED), // Light orange tint
        ];
      case RegularOrderStatus.$PendingStartConfirmation:
        return [
          Colors.white,
          const Color(0xFFEFF6FF), // Light blue tint
        ];
      case RegularOrderStatus.$Started:
        return [
          Colors.white,
          const Color(0xFFF0FDF4), // Light green tint
        ];
      case RegularOrderStatus.$Completed:
        return [
          Colors.white,
          const Color(0xFFF0FDF4), // Light green tint
        ];
      default:
        return [
          Colors.white,
          const Color(0xFFFAFAFA), // Very light gray
        ];
    }
  }

  _BannerConfig _resolveConfig(
      final RegularOrderStatus status, final bool isCustomer) {
    switch (status) {
      // Awaiting vendor / New request → use people/inbox, not hourglass
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Created:
      case RegularOrderStatus.$Available:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Lost:
        return _BannerConfig(
          status: status,
          color: epicBlue,
          icon: isCustomer ? Icons.person_search : Icons.inbox,
          pillLabel: isCustomer ? 'Pending' : 'New',
        );

      case RegularOrderStatus.$PendingStartConfirmation:
        return _BannerConfig(
          status: status,
          color: const Color(0xFF4293AF),
          icon: Icons.play_circle_fill,
          pillLabel: 'Action needed',
        );

      case RegularOrderStatus.$Started:
        return _BannerConfig(
          status: status,
          color: const Color(0xFF4BAF8E),
          icon: Icons.work,
          pillLabel: 'In progress',
        );

      case RegularOrderStatus.$AwaitingPayment:
        return _BannerConfig(
          status: status,
          color: const Color(0xFFEA580C), // Rich orange
          icon: Icons.account_balance_wallet_rounded,
          pillLabel: 'Payment due',
        );

      case RegularOrderStatus.$Completed:
        return _BannerConfig(
          status: status,
          color: const Color(0xFF10B981), // More vibrant green
          icon: Icons.check_circle,
          pillLabel: 'Completed',
        );

      case RegularOrderStatus.$Rejected:
        return _BannerConfig(
          status: status,
          color: const Color(0xFFF44336),
          icon: Icons.close,
          pillLabel: 'Rejected',
        );

      case RegularOrderStatus.$Cancelled:
        return _BannerConfig(
          status: status,
          color: const Color(0xFF9E9E9E),
          icon: Icons.cancel,
          pillLabel: 'Cancelled',
        );

      default:
        return _BannerConfig(
          status: status,
          color: epicBlue,
          icon: Icons.info_outline,
          pillLabel: 'Info',
        );
    }
  }
}

class _BannerConfig {
  const _BannerConfig({
    required this.status,
    required this.color,
    required this.icon,
    required this.pillLabel,
  });

  final RegularOrderStatus status;
  final Color color;
  final IconData icon;
  final String pillLabel;
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(final BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(0.15),
            color.withOpacity(0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.35), width: 1.2),
      ),
      child: Text(
        label,
        style: Work4MeTextStyle.caption2Regular.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 11.spMin,
          height: 1,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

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

    return AnimatedAlertBanner(
      delay: const Duration(milliseconds: 40),
      duration: const Duration(milliseconds: 400),
      borderRadius: BorderRadius.circular(16.0.r),
      orderId: widget.order.id,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.0.w, 0, 16.0.w, 14.0.h),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.0.r),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildLeftStripe(cfg.color),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 12.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          _buildStatusIcon(cfg),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Text(
                              _titleText(cfg.status),
                              style: Work4MeTextStyle.body2SemiBold.copyWith(
                                fontSize: 15.spMin,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          _StatusPill(label: cfg.pillLabel, color: cfg.color),
                        ],
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        _descriptionText(cfg.status),
                        style: Work4MeTextStyle.body3Regular.copyWith(
                          fontSize: 13.spMin,
                          color: Colors.grey.shade700,
                          height: 1.25,
                        ),
                      ),
                      SizedBox(height: 10.h),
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
    final double width = 4.w;
    final double height = 96.h;

    if (_isAttentionState && widget.stripeEffect == BannerStripeEffect.shimmer) {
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
                topLeft: Radius.circular(16.r),
                bottomLeft: Radius.circular(16.r),
              ),
              gradient: LinearGradient(
                begin: begin,
                end: end,
                colors: <Color>[
                  color.withValues(alpha: 0.35), // ↑ a bit stronger so it “reads”
                  color.withValues(alpha: 1.00),
                  color.withValues(alpha: 0.35),
                ],
                stops: const <double>[0.1, 0.5, 0.9],
              ),
            ),
          );
        },
      );
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16.r),
          bottomLeft: Radius.circular(16.r),
        ),
      ),
    );
  }

  Widget _buildStatusIcon(final _BannerConfig cfg) {
    return Container(
      width: 38.w,
      height: 38.w,
      decoration: BoxDecoration(
        color: cfg.color.withValues(alpha: 0.10),
        shape: BoxShape.circle,
        border: Border.all(color: cfg.color.withValues(alpha: 0.50), width: 1.2),
      ),
      child: Center(
        child: Icon(cfg.icon, size: 18.w, color: cfg.color),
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
            actions.insert(0, CustomTextButton(text: 'Confirm start', onPressed: widget.onConfirmStart!));
          }
          break;
        case RegularOrderStatus.$AwaitingPayment:
          if (widget.onMakePayment != null) {
            actions.insert(
              0, 
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 150.0.w),
                child: CustomFilledButton(
                  text: 'Complete Payment',
                  onPressed: widget.onMakePayment!,
                  backgroundColor: const Color(0xFFFF9800),
                ),
              ),
            );
          }
          break;
        case RegularOrderStatus.$Completed:
          if (widget.onRateVendor != null) {
            actions.insert(0, CustomTextButton(text: 'Rate vendor', onPressed: widget.onRateVendor!));
          }
          break;
        case RegularOrderStatus.$Rejected:
        case RegularOrderStatus.$Cancelled:
          if (widget.onRequestNewVendor != null) {
            actions.insert(0, CustomTextButton(text: 'Find new vendor', onPressed: widget.onRequestNewVendor!));
          }
          break;
        default:
          break;
      }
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
        return 'Order completed';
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
        return _isCustomer
            ? 'Waiting for the vendor to accept your request.'
            : 'Review the details and accept if suitable.';
      case RegularOrderStatus.$PendingStartConfirmation:
        return _isCustomer
            ? 'The vendor requested to start. Please confirm so they can begin.'
            : 'Waiting for customer to confirm start.';
      case RegularOrderStatus.$Started:
        return _isCustomer
            ? 'Your neighbor has started working on your request.'
            : 'Stay focused and keep the customer updated.';
      case RegularOrderStatus.$AwaitingPayment:
        return _isCustomer
            ? 'Your service is complete. Please complete payment to finalize this order.'
            : 'Service completed. Waiting for customer payment.';
      case RegularOrderStatus.$Completed:
        return _isCustomer
            ? 'All done. Thank you for using NaborGo!'
            : 'Great job. This order is completed.';
      case RegularOrderStatus.$Rejected:
        return _isCustomer
            ? 'This vendor rejected the request. You can request a new vendor.'
            : 'You rejected this request.';
      case RegularOrderStatus.$Cancelled:
        return 'This order was cancelled.';
      default:
        return '';
    }
  }

  // STATUS VISUAL CONFIG

  _BannerConfig _resolveConfig(final RegularOrderStatus status, final bool isCustomer) {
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
        color: const Color(0xFFFF9800),
        icon: Icons.account_balance_wallet_rounded,
        pillLabel: 'Payment due',
      );

    case RegularOrderStatus.$Completed:
      return _BannerConfig(
        status: status,
        color: const Color(0xFF4CAF50),
        icon: Icons.emoji_events,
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
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.50), width: 1),
      ),
      child: Text(
        label,
        style: Work4MeTextStyle.caption2Regular.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 11.spMin,
          height: 1,
        ),
      ),
    );
  }
}

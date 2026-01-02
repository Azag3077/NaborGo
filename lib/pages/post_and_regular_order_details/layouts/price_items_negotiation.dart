import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/num.dart';
import '../components/title_text.dart';

class PriceItemsNegotiationLayout extends StatefulWidget {
  const PriceItemsNegotiationLayout({
    super.key,
    required this.priceItems,
    required this.priceLastProposedByCurrentUser,
    required this.pricingItemsFinalized,
    required this.isVendor,
    required this.onProposeCounterOffer,
    required this.onAccept,
    this.onReject,
  });

  final List<Map<String, dynamic>> priceItems;
  final bool priceLastProposedByCurrentUser;
  final bool pricingItemsFinalized;
  final bool isVendor;
  final Function(List<Map<String, dynamic>>) onProposeCounterOffer;
  final VoidCallback onAccept;
  final VoidCallback? onReject;

  @override
  State<PriceItemsNegotiationLayout> createState() =>
      _PriceItemsNegotiationLayoutState();
}

class _PriceItemsNegotiationLayoutState
    extends State<PriceItemsNegotiationLayout> {
  late Map<String, TextEditingController> _priceControllers;
  late Map<String, num> _negotiatedPrices;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    _priceControllers = {};
    _negotiatedPrices = {};

    for (var item in widget.priceItems) {
      final itemId = item['vendorServicePriceItemId']?.toString() ?? '';
      final negotiableAmount = item['negotiableAmount'] as num?;
      final amount = item['amount'] as num;

      if (negotiableAmount != null && negotiableAmount > 0) {
        _negotiatedPrices[itemId] = negotiableAmount;
        _priceControllers[itemId] = TextEditingController(
          text: negotiableAmount.toStringAsFixed(0),
        );
      } else {
        _negotiatedPrices[itemId] = amount;
        _priceControllers[itemId] = TextEditingController(
          text: amount.toStringAsFixed(0),
        );
      }

      _priceControllers[itemId]!.addListener(() => _onPriceChanged(itemId));
    }
  }

  void _onPriceChanged(String itemId) {
    final text = _priceControllers[itemId]!.text;
    if (text.isEmpty) {
      setState(() {
        _hasChanges = true;
      });
      return;
    }

    final value = num.tryParse(text);
    if (value != null) {
      final originalPrice = _negotiatedPrices[itemId];
      setState(() {
        _hasChanges = value != originalPrice;
      });
    }
  }

  bool _validatePrices() {
    for (var item in widget.priceItems) {
      if (!(item['isNegotiable'] ?? false)) continue;

      final itemId = item['vendorServicePriceItemId']?.toString() ?? '';
      final controller = _priceControllers[itemId];
      final text = controller?.text ?? '';

      if (text.isEmpty) {
        _showError('Please enter a price for ${item['name']}');
        return false;
      }

      final value = num.tryParse(text);
      if (value == null) {
        _showError('Invalid price for ${item['name']}');
        return false;
      }

      if (value < 1000) {
        _showError('Price for ${item['name']} must be at least ₦1,000');
        return false;
      }

      final maxAmount = item['amount'] as num;
      if (value > maxAmount) {
        _showError(
            'Price for ${item['name']} cannot exceed ${maxAmount.toPrice()}');
        return false;
      }
    }
    return true;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _handlePropose() {
    if (!_validatePrices()) return;

    final updatedPriceItems = widget.priceItems.map((item) {
      final itemId = item['vendorServicePriceItemId']?.toString() ?? '';
      final controller = _priceControllers[itemId];
      final newPrice = num.tryParse(controller?.text ?? '0') ?? 0;

      return {
        if (item.containsKey('id')) 'id': item['id'],
        'vendorServicePriceItemId': item['vendorServicePriceItemId'],
        'quantity': item['quantity'],
        'amount': newPrice,
      };
    }).toList();

    widget.onProposeCounterOffer(updatedPriceItems);
  }

  @override
  void dispose() {
    for (var controller in _priceControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Calculate current total
    num currentTotal = 0;
    for (var item in widget.priceItems) {
      final itemId = item['vendorServicePriceItemId']?.toString() ?? '';
      final controller = _priceControllers[itemId];
      final price = num.tryParse(controller?.text ?? '0') ?? 0;
      final quantity = item['quantity'] as num? ?? 1;
      currentTotal += price * quantity;
    }

    final canPropose = !widget.priceLastProposedByCurrentUser &&
        (!widget.isVendor || !widget.pricingItemsFinalized);
    final canAcceptOrReject =
        widget.priceLastProposedByCurrentUser && widget.isVendor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: [
            const TitleText('Price Negotiation'),
            SizedBox(width: 12.w),
            _buildStatusBadge(),
          ],
        ),
        Container(
          margin: EdgeInsets.only(bottom: 16.0.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.0.r),
            border: Border.all(
              color: epicBlue.withValues(alpha: 0.15),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: epicBlue.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Item list
              ...widget.priceItems.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                final isLast = index == widget.priceItems.length - 1;
                return _buildPriceItem(item, index + 1, isLast, canPropose);
              }),

              // Current total
              Container(
                padding: EdgeInsets.all(16.0.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      epicBlue.withValues(alpha: 0.08),
                      epicBlueSecondary.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(16.0.r),
                    bottomRight: Radius.circular(16.0.r),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Current Total',
                      style: TextStyle(
                        fontSize: 16.spMin,
                        fontWeight: FontWeight.w700,
                        color: epicBlue,
                        fontFamily: Work4MeAssetsPath.work4MeFont,
                      ),
                    ),
                    Text(
                      currentTotal.toPrice(),
                      style: TextStyle(
                        fontSize: 20.spMin,
                        fontWeight: FontWeight.w800,
                        color: epicBlue,
                        fontFamily: Work4MeAssetsPath.work4MeFont,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Action buttons
        if (canPropose)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _hasChanges ? _handlePropose : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: epicBlue,
                disabledBackgroundColor: Colors.grey.shade300,
                padding: EdgeInsets.symmetric(vertical: 16.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                'Propose Counter Offer',
                style: TextStyle(
                  fontSize: 16.spMin,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),

        if (canAcceptOrReject) ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.onAccept,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                padding: EdgeInsets.symmetric(vertical: 16.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                'Accept Offer',
                style: TextStyle(
                  fontSize: 16.spMin,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          if (widget.onReject != null)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: widget.onReject,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red, width: 1.5),
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  'Reject Offer',
                  style: TextStyle(
                    fontSize: 16.spMin,
                    fontWeight: FontWeight.w600,
                    color: Colors.red,
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildStatusBadge() {
    String text;
    Color backgroundColor;

    if (widget.priceLastProposedByCurrentUser) {
      text = 'Waiting for response';
      backgroundColor = Colors.orange;
    } else if (widget.isVendor && widget.pricingItemsFinalized) {
      text = 'Final offer';
      backgroundColor = Colors.red;
    } else {
      text = 'Your turn';
      backgroundColor = const Color(0xFF10B981);
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.spMin,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildPriceItem(
      Map<String, dynamic> item, int number, bool isLast, bool canEdit) {
    final name = item['name'] as String? ?? 'Item';
    final quantity = item['quantity'] as num? ?? 1;
    final amount = item['amount'] as num;
    final negotiableAmount = item['negotiableAmount'] as num?;
    final isNegotiable = item['isNegotiable'] as bool? ?? false;
    final itemId = item['vendorServicePriceItemId']?.toString() ?? '';

    final currentPrice = negotiableAmount ?? amount;
    final hasNegotiated = negotiableAmount != null &&
        negotiableAmount > 0 &&
        negotiableAmount != amount;

    return Container(
      padding: EdgeInsets.all(16.0.w),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(
                  color: epicBlue.withValues(alpha: 0.1),
                  width: 1,
                ),
              ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Number badge
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: epicBlue,
              borderRadius: BorderRadius.circular(8.r),
            ),
            alignment: Alignment.center,
            child: Text(
              number.toString(),
              style: TextStyle(
                fontSize: 16.spMin,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),

          SizedBox(width: 12.w),

          // Item details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: TextStyle(
                          fontSize: 14.5.spMin,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),

                // Quantity and negotiated badges
                Row(
                  children: [
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        'Qty: $quantity',
                        style: TextStyle(
                          fontSize: 12.spMin,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                    if (hasNegotiated) ...[
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified,
                              size: 14.sp,
                              color: Colors.white,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              'Negotiated',
                              style: TextStyle(
                                fontSize: 11.spMin,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),

                SizedBox(height: 12.h),

                // Price input or display
                if (isNegotiable && canEdit)
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _priceControllers[itemId],
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            labelText: 'Your offer',
                            prefixText: '₦',
                            hintText: amount.toStringAsFixed(0),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              borderSide: BorderSide(color: epicBlue),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              borderSide: BorderSide(
                                color: epicBlue.withValues(alpha: 0.3),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              borderSide: BorderSide(color: epicBlue, width: 2),
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 12.h,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Original',
                            style: TextStyle(
                              fontSize: 11.spMin,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          Text(
                            amount.toPrice(),
                            style: TextStyle(
                              fontSize: 13.spMin,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                              decoration: hasNegotiated
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Unit Price',
                        style: TextStyle(
                          fontSize: 13.spMin,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Row(
                        children: [
                          if (hasNegotiated) ...[
                            Text(
                              amount.toPrice(),
                              style: TextStyle(
                                fontSize: 14.spMin,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade500,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            SizedBox(width: 8.w),
                          ],
                          Text(
                            currentPrice.toPrice(),
                            style: TextStyle(
                              fontSize: 16.spMin,
                              fontWeight: FontWeight.w800,
                              color: epicBlue,
                              fontFamily: Work4MeAssetsPath.work4MeFont,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

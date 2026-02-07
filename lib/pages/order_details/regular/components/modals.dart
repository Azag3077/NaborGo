import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/app_buttons.dart';
import '../../../../components/network_error_widget.dart';
import '../../../../components/spinner.dart';
import '../../../../components/text_fields.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/num.dart';
import '../../../../routers/router.dart';
import '../../../../utils/validators.dart';

class RenegotiateDialog extends StatelessWidget {
  const RenegotiateDialog({
    super.key,
    required this.price,
    required this.notifier,
    required this.onCancelOrder,
    required this.onProposePrice,
    this.serviceMayRequireMaterialCost = false,
    this.initialRequireMaterialCost = false,
  });

  final num price;
  final ValueNotifier<bool> notifier;
  final Future Function(BuildContext) onCancelOrder;
  final Future Function(BuildContext, num, bool) onProposePrice;
  final bool serviceMayRequireMaterialCost;
  final bool initialRequireMaterialCost;

  Future<void> _onCancelOrder(BuildContext context) async =>
      await onCancelOrder(context);

  Future<void> _showPriceDialog(BuildContext context) async {
    await showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (_) => ProposePriceDialog(
        price: price,
        notifier: notifier,
        serviceMayRequireMaterialCost: serviceMayRequireMaterialCost,
        initialRequireMaterialCost: initialRequireMaterialCost,
        callback: (context, price, requireMaterialCost) => onProposePrice(context, price, requireMaterialCost),
      ),
    );
    notifier.dispose();
    if (context.mounted) pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: notifier,
      builder: (context, isLoading, __) {
        return PopScope(
          canPop: !isLoading,
          child: AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.0.r),
            ),
            contentPadding: EdgeInsets.fromLTRB(24.w, 28.h, 24.w, 24.h),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Icon with background
                Container(
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    color: epicBlueSecondary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.handshake_rounded,
                    size: 32.sp,
                    color: epicBlue,
                  ),
                ),
                
                SizedBox(height: 20.h),
                
                // Title
                Text(
                  'Negotiate Price',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 20.0.spMin,
                    color: const Color(0xFF0E0E0E),
                  ),
                ),
                
                SizedBox(height: 12.h),
                
                // Description
                Text.rich(
                  TextSpan(
                    text: 'The current price is ',
                    children: <InlineSpan>[
                      TextSpan(
                        text: price.toPrice(),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: epicBlue,
                        ),
                      ),
                      const TextSpan(text: '. Would you like to propose a different price or cancel this order?'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.0.spMin,
                    fontWeight: FontWeight.w500,
                    color: Colors.black.withValues(alpha: 0.68),
                    height: 1.4,
                  ),
                ),
                
                SizedBox(height: 24.h),
                
                // Propose new price button
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.0.r),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF066DD1), Color(0xFF0B5AB8)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: epicBlue.withValues(alpha: 0.25),
                        offset: Offset(0, 3.h),
                        blurRadius: 8.r,
                      ),
                    ],
                  ),
                  width: double.infinity,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: isLoading ? null : () => _showPriceDialog(context),
                      borderRadius: BorderRadius.circular(12.0.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.edit_rounded,
                              color: Colors.white,
                              size: 18.sp,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              'Negotiate Price',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15.0.spMin,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                
                SizedBox(height: 8.h),
                
                // Cancel order button
                AppButton.filledError(
                  onPressed: isLoading ? null : () => _onCancelOrder(context),
                  mainAxisSize: MainAxisSize.max,
                  isLoading: isLoading,
                  text: 'Cancel order',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class ProposePriceDialog extends StatefulWidget {
  const ProposePriceDialog({
    super.key,
    this.price,
    required this.notifier,
    required this.callback,
    this.serviceMayRequireMaterialCost = false,
    this.initialRequireMaterialCost = false,
  });

  final num? price;
  final ValueNotifier<bool> notifier;
  final Future Function(BuildContext, num, bool) callback;
  final bool serviceMayRequireMaterialCost;
  final bool initialRequireMaterialCost;

  @override
  State<ProposePriceDialog> createState() => _ProposePriceDialogState();
}

class _ProposePriceDialogState extends State<ProposePriceDialog> {
  static final _formKey = GlobalKey<FormState>();
  static String _text = '';
  late bool _requireMaterialCost;

  @override
  void initState() {
    super.initState();
    _requireMaterialCost = widget.initialRequireMaterialCost;
  }

  Future<void> _onValidate(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return HapticFeedback.vibrate();
    widget.notifier.value = true;

    final price = num.parse(_text.replaceAll(',', ''));
    await widget.callback(context, price, _requireMaterialCost);

    if (context.mounted) widget.notifier.value = false;
  }

  @override
  Widget build(BuildContext context) {
    return BlurryBackground(
      child: ValueListenableBuilder<bool>(
        valueListenable: widget.notifier,
        builder: (context, isLoading, __) {
          return PopScope(
            canPop: !isLoading,
            child: AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0.r),
              ),
              contentPadding: EdgeInsets.fromLTRB(24.w, 28.h, 24.w, 24.h),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                  // Icon with background
                  Center(
                    child: Container(
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        color: epicBlueSecondary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.attach_money_rounded,
                        size: 32.sp,
                        color: epicBlue,
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 20.h),
                  
                  // Title
                  Center(
                    child: Text(
                      'Propose ${widget.price == null ? '' : 'New '}Price',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 20.0.spMin,
                        color: const Color(0xFF0E0E0E),
                        height: 1.2,
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 16.h),
                  
                  if (widget.price != null) ...[
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 10.h,
                      ),
                      decoration: BoxDecoration(
                        color: epicBlueSecondary,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Text.rich(
                        TextSpan(
                          text: 'Current price: ',
                          style: TextStyle(
                            fontSize: 13.5.spMin,
                            color: Colors.black.withValues(alpha: 0.7),
                          ),
                          children: <InlineSpan>[
                            TextSpan(
                              text: widget.price!.toPrice(),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14.spMin,
                                color: epicBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                  ],
                  
                  Form(
                    key: _formKey,
                    child: CustomTextFormField(
                      label: 'Enter your price (₦)',
                      hintText: '0.0',
                      validator: (value) => Validator.amount(value,
                          minValue: 1000, prevValue: widget.price),
                      inputFormatters: const [NumberInputFormatter()],
                      keyboardType: TextInputType.number,
                      margin: EdgeInsets.zero,
                      onChanged: (value) => _text = value,
                    ),
                  ),
                  
                  if (widget.serviceMayRequireMaterialCost) ...[
                    SizedBox(height: 16.h),
                    
                    // Material Cost Checkbox
                    InkWell(
                      onTap: () => setState(() => _requireMaterialCost = !_requireMaterialCost),
                      borderRadius: BorderRadius.circular(10.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 12.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color: _requireMaterialCost 
                                ? epicBlue.withValues(alpha: 0.3)
                                : Colors.grey.shade300,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 20.w,
                              height: 20.h,
                              decoration: BoxDecoration(
                                color: _requireMaterialCost ? epicBlue : Colors.white,
                                borderRadius: BorderRadius.circular(4.r),
                                border: Border.all(
                                  color: _requireMaterialCost ? epicBlue : Colors.grey.shade400,
                                  width: 2,
                                ),
                              ),
                              child: _requireMaterialCost
                                  ? Icon(
                                      Icons.check,
                                      size: 14.sp,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Require Material Cost',
                                    style: TextStyle(
                                      fontSize: 14.spMin,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF0E0E0E),
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    'Request upfront cost for materials after order starts',
                                    style: TextStyle(
                                      fontSize: 12.spMin,
                                      color: Colors.black.withValues(alpha: 0.6),
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  
                  SizedBox(height: 24.h),
                  
                  // Send proposal button
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.0.r),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF066DD1), Color(0xFF0B5AB8)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: epicBlue.withValues(alpha: 0.25),
                          offset: Offset(0, 3.h),
                          blurRadius: 8.r,
                        ),
                      ],
                    ),
                    width: double.infinity,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: isLoading ? null : () => _onValidate(context),
                        borderRadius: BorderRadius.circular(12.0.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          alignment: Alignment.center,
                          child: isLoading
                              ? SizedBox(
                                  height: 20.h,
                                  width: 20.w,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5.w,
                                    color: Colors.white,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.send_rounded,
                                      color: Colors.white,
                                      size: 18.sp,
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      'Send Proposal',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 15.0.spMin,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 12.h),
                  
                  OutlinedButton(
                    onPressed: isLoading ? null : () => pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: epicBlue,
                      side: BorderSide(color: epicBlue, width: 1.5),
                      minimumSize: Size(double.infinity, 48.h),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 15.spMin,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          );
        },
      ),
    );
  }
}

class CancelAlertModal extends StatelessWidget {
  const CancelAlertModal({
    super.key,
    this.id,
    this.title,
    this.message,
    this.pryActBtnText,
    this.secActBtnText,
    this.notifier,
    this.callback,
    this.isPositiveAction = false,
  });

  final String? id;
  final String? title;
  final String? message;
  final String? pryActBtnText;
  final String? secActBtnText;
  final ValueNotifier<bool>? notifier;
  final Future Function(BuildContext context, [String? id])? callback;
  final bool isPositiveAction;

  Future<void> _onCancel(BuildContext context) async {
    if (callback == null) return pop(context, true);

    notifier?.value = true;
    await callback!.call(context, id);
    if (context.mounted) notifier?.value = false;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: notifier ?? ValueNotifier<bool>(false),
      builder: (context, isLoading, __) {
        return PopScope(
          canPop: !isLoading,
          child: AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0.r),
            ),
            contentPadding: EdgeInsets.fromLTRB(24.w, 28.h, 24.w, 24.h),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Icon
                Container(
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    color: isPositiveAction 
                        ? epicBlueSecondary 
                        : Colors.red.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isPositiveAction 
                        ? Icons.check_circle_rounded 
                        : Icons.warning_rounded,
                    color: isPositiveAction 
                        ? epicBlue 
                        : Colors.red.shade600,
                    size: 32.sp,
                  ),
                ),
                
                20.0.verticalSpace,
                
                Text(
                  title ?? 'Cancel this order?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 20.0.spMin,
                    color: const Color(0xFF0E0E0E),
                    height: 1.2,
                  ),
                ),
                12.0.verticalSpace,
                Text(
                  message ?? 'Are you sure you want to continue?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.0.spMin,
                    fontWeight: FontWeight.w400,
                    color: Colors.black.withValues(alpha: 0.65),
                    height: 1.5,
                  ),
                ),
                24.0.verticalSpace,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        gradient: LinearGradient(
                          colors: isPositiveAction
                              ? [epicBlue, const Color(0xFF0B5AB8)]
                              : [
                                  Colors.red.shade500,
                                  Colors.red.shade600,
                                ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isPositiveAction
                                ? epicBlue.withValues(alpha: 0.25)
                                : Colors.red.shade400.withValues(alpha: 0.3),
                            offset: Offset(0, 3.h),
                            blurRadius: 8.r,
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: isLoading ? null : () => _onCancel(context),
                          borderRadius: BorderRadius.circular(12.r),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            alignment: Alignment.center,
                            child: isLoading
                                ? SizedBox(
                                    height: 20.h,
                                    width: 20.w,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5.w,
                                      color: Colors.white,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        isPositiveAction
                                            ? Icons.check_circle_rounded
                                            : Icons.cancel_rounded,
                                        color: Colors.white,
                                        size: 18.sp,
                                      ),
                                      SizedBox(width: 8.w),
                                      Text(
                                        pryActBtnText ?? 'Cancel Order',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 15.spMin,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                    12.0.verticalSpace,
                    OutlinedButton(
                      onPressed: isLoading ? null : () => pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: epicBlue,
                        side: BorderSide(color: epicBlue, width: 1.5),
                        minimumSize: Size(double.infinity, 48.h),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        secActBtnText ?? 'Keep Order',
                        style: TextStyle(
                          fontSize: 15.spMin,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class OrderNotStartedModal extends StatelessWidget {
  const OrderNotStartedModal({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(20.0.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // Icon with background
            Container(
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                color: epicBlueSecondary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.access_time_rounded,
                size: 32.sp,
                color: epicBlue,
              ),
            ),
            
            SizedBox(height: 16.h),
            
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0.w),
              child: Column(
                children: <Widget>[
                  Text(
                    'Thanks for Your Response',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 20.0.spMin,
                      color: const Color(0xFF0E0E0E),
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    "We've noted that the service hasn't started yet. The vendor has been notified and may contact you when ready.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5.spMin,
                      fontWeight: FontWeight.w400,
                      color: Colors.black.withValues(alpha: 0.65),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 20.h),
            
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.0.r),
                gradient: const LinearGradient(
                  colors: [Color(0xFF066DD1), Color(0xFF0B5AB8)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: epicBlue.withValues(alpha: 0.25),
                    offset: Offset(0, 3.h),
                    blurRadius: 8.r,
                  ),
                ],
              ),
              width: double.infinity,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => pop(context, false),
                  borderRadius: BorderRadius.circular(12.0.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                          size: 18.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Go Back to Order',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.0.spMin,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            SizedBox(height: 12.h),
            
            OutlinedButton.icon(
              onPressed: () => pop(context, true),
              icon: Icon(
                Icons.cancel_rounded,
                size: 18.sp,
              ),
              label: const Text('Cancel Order'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red.shade600,
                side: BorderSide(color: Colors.red.shade600, width: 1.5),
                minimumSize: Size(double.infinity, 48.h),
                padding: EdgeInsets.symmetric(vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
            
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }
}

class VendorLocation {
  const VendorLocation({
    required this.address,
    required this.time,
  });

  final String address;
  final String time;
}

final _vendorLocationProvider = FutureProvider.family
    .autoDispose<(String, String), String>((_, id) async {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));
      
      // Hardcoded vendor location - simulating vendor buying materials
      return ('Agungi', '8 minutes ago');
    });

class WhereIsMyVendorModal extends ConsumerWidget {
  const WhereIsMyVendorModal({
    super.key,
    required this.id,
    required this.vendorName,
  });

  final String id;
  final String vendorName;

  Widget _buildLoadingSpinner(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          CircularProgressIndicator(
            color: epicBlue,
            strokeCap: StrokeCap.round,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          ),
          12.0.verticalSpace,
          Text(
            'Locating for your vendor...',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.blueGrey.shade600,
              fontSize: 15.0.spMin,
            ),
          ),
          48.0.verticalSpace,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vendorLocationAsyncValue = ref.watch(_vendorLocationProvider(id));

    return vendorLocationAsyncValue.when(
      loading: () => SafeArea(child: _buildLoadingSpinner(context)),
      error: (error, stackTrace) {
        if (vendorLocationAsyncValue.isLoading) {
          return SafeArea(child: _buildLoadingSpinner(context));
        }

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(top: 70.0.h),
            child: NetworkErrorWidget(
              error: error,
              stackTrace: stackTrace,
              actionCallback: () => ref.refresh(_vendorLocationProvider(id)),
            ),
          ),
        );
      },
      data: (data) {
        final (address, timeAgo) = data;

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.0.w, vertical: 16.0.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Icon
                Container(
                  padding: EdgeInsets.all(12.0.sp),
                  decoration: BoxDecoration(
                    color: epicBlue.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.location_on_rounded,
                    size: 32.sp,
                    color: epicBlue,
                  ),
                ),
                12.0.verticalSpace,
                
                // Title
                Text(
                  'Vendor Location',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 18.0.spMin,
                    color: Colors.black.withValues(alpha: 0.9),
                  ),
                ),
                6.0.verticalSpace,
                
                // Vendor name
                Text(
                  vendorName,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15.0.spMin,
                    color: epicBlue,
                  ),
                ),
                16.0.verticalSpace,
                
                // Location info card
                Container(
                  padding: EdgeInsets.all(14.0.sp),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12.0.r),
                    border: Border.all(
                      color: const Color(0xFFE5E7EB),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.place_rounded,
                            size: 18.sp,
                            color: const Color(0xFF059669),
                          ),
                          6.0.horizontalSpace,
                          Expanded(
                            child: Text(
                              address,
                              style: TextStyle(
                                fontSize: 17.0.spMin,
                                fontWeight: FontWeight.w700,
                                color: Colors.black.withValues(alpha: 0.9),
                              ),
                            ),
                          ),
                        ],
                      ),
                      8.0.verticalSpace,
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 16.sp,
                            color: Colors.grey.shade600,
                          ),
                          6.0.horizontalSpace,
                          Text(
                            'Updated $timeAgo',
                            style: TextStyle(
                              fontSize: 13.0.spMin,
                              fontWeight: FontWeight.w500,
                              color: Colors.black.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                14.0.verticalSpace,
                
                // Info text
                Container(
                  padding: EdgeInsets.all(10.0.sp),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8.0.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16.sp,
                        color: epicBlue,
                      ),
                      10.0.horizontalSpace,
                      Expanded(
                        child: Text(
                          'Location updates as vendor moves',
                          style: TextStyle(
                            fontSize: 12.0.spMin,
                            color: Colors.black.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                16.0.verticalSpace,
              ],
            ),
          ),
        );
      },
    );
  }
}

class RequestMaterialCostDialog extends StatefulWidget {
  const RequestMaterialCostDialog({
    super.key,
    required this.notifier,
    required this.callback,
    this.maximumAmount,
  });

  final ValueNotifier<bool> notifier;
  final Future Function(BuildContext, num) callback;
  final num? maximumAmount;

  @override
  State<RequestMaterialCostDialog> createState() => _RequestMaterialCostDialogState();
}

class _RequestMaterialCostDialogState extends State<RequestMaterialCostDialog> {
  final _formKey = GlobalKey<FormState>();
  String _text = '';

  Future<void> _onValidate(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return HapticFeedback.vibrate();
    widget.notifier.value = true;

    final amount = num.parse(_text.replaceAll(',', ''));
    await widget.callback(context, amount);

    if (context.mounted) widget.notifier.value = false;
  }

  @override
  Widget build(BuildContext context) {
    return BlurryBackground(
      child: ValueListenableBuilder<bool>(
        valueListenable: widget.notifier,
        builder: (context, isLoading, __) {
          return PopScope(
            canPop: !isLoading,
            child: AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0.r),
              ),
              contentPadding: EdgeInsets.fromLTRB(24.w, 28.h, 24.w, 24.h),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Icon with background
                    Center(
                      child: Container(
                        padding: EdgeInsets.all(14.r),
                        decoration: BoxDecoration(
                          color: epicBlueSecondary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.construction,
                          size: 32.sp,
                          color: epicBlue,
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 20.h),
                    
                    // Title
                    Center(
                      child: Text(
                        'Request Material Cost',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 20.0.spMin,
                          color: const Color(0xFF0E0E0E),
                          height: 1.2,
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 12.h),
                    
                    // Description
                    Center(
                      child: Text(
                        'Enter the amount you need for materials to complete this order',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5.spMin,
                          color: Colors.black.withValues(alpha: 0.7),
                          height: 1.4,
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 16.h),
                    
                    Form(
                      key: _formKey,
                      child: CustomTextFormField(
                        label: 'Material cost amount (₦)',
                        hintText: '0.0',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter an amount';
                          }
                          final amount = num.tryParse(value.replaceAll(',', ''));
                          if (amount == null || amount <= 0) {
                            return 'Please enter a valid amount';
                          }
                          if (widget.maximumAmount != null && amount > widget.maximumAmount!) {
                            return 'Amount cannot exceed ${widget.maximumAmount!.toPrice()}';
                          }
                          return null;
                        },
                        inputFormatters: const [NumberInputFormatter()],
                        keyboardType: TextInputType.number,
                        margin: EdgeInsets.zero,
                        onChanged: (value) => _text = value,
                      ),
                    ),
                    
                    if (widget.maximumAmount != null) ...[
                      SizedBox(height: 12.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 10.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color: Colors.orange.shade200,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 16.sp,
                              color: Colors.orange.shade700,
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(
                                'Maximum allowed: ${widget.maximumAmount!.toPrice()}',
                                style: TextStyle(
                                  fontSize: 12.spMin,
                                  color: Colors.orange.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    
                    SizedBox(height: 24.h),
                    
                    // Submit button
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.0.r),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF066DD1), Color(0xFF0B5AB8)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: epicBlue.withValues(alpha: 0.25),
                            offset: Offset(0, 3.h),
                            blurRadius: 8.r,
                          ),
                        ],
                      ),
                      width: double.infinity,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: isLoading ? null : () => _onValidate(context),
                          borderRadius: BorderRadius.circular(12.0.r),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            alignment: Alignment.center,
                            child: isLoading
                                ? SizedBox(
                                    height: 20.h,
                                    width: 20.w,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5.w,
                                      color: Colors.white,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.send_rounded,
                                        color: Colors.white,
                                        size: 18.sp,
                                      ),
                                      SizedBox(width: 8.w),
                                      Text(
                                        'Send Request',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 15.0.spMin,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 12.h),
                    
                    OutlinedButton(
                      onPressed: isLoading ? null : () => pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: epicBlue,
                        side: BorderSide(color: epicBlue, width: 1.5),
                        minimumSize: Size(double.infinity, 48.h),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 15.spMin,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class CompleteOrderModal extends StatelessWidget {
  const CompleteOrderModal({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 20.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // Drag handle
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            
            20.0.verticalSpace,
            
            // Success icon with gradient background
            Container(
              width: 64.w,
              height: 64.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [epicBlue.withOpacity(0.15), epicBlue.withOpacity(0.05)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.task_alt_rounded,
                size: 36.sp,
                color: epicBlue,
              ),
            ),
            
            16.0.verticalSpace,
            
            Text(
              'Complete Job',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 20.spMin,
                color: const Color(0xFF0E0E0E),
                letterSpacing: -0.5,
              ),
            ),
            
            10.0.verticalSpace,
            
            Text(
              "Confirm that all work is finished and ready for final payment",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.spMin,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
            ),
            
            24.0.verticalSpace,
            
            // Confirm button with gradient
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                gradient: LinearGradient(
                  colors: [Color(0xFF066DD1), Color(0xFF0B5AB8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: epicBlue.withOpacity(0.3),
                    offset: Offset(0, 4.h),
                    blurRadius: 12.r,
                  ),
                ],
              ),
              width: double.infinity,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => pop(context, true),
                  borderRadius: BorderRadius.circular(12.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 13.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: Colors.white,
                          size: 18.sp,
                        ),
                        10.0.horizontalSpace,
                        Text(
                          'Complete Job',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.spMin,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            10.0.verticalSpace,
            
            TextButton(
              onPressed: () => pop(context, false),
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                minimumSize: Size(double.infinity, 40.h),
              ),
              child: Text(
                'Not Yet',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 15.spMin,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AcceptPriceWithMaterialCostModal extends StatefulWidget {
  const AcceptPriceWithMaterialCostModal({
    super.key,
    required this.serviceMayRequireMaterialCost,
    required this.initialRequireMaterialCost,
    required this.onAccept,
  });

  final bool serviceMayRequireMaterialCost;
  final bool initialRequireMaterialCost;
  final Function(bool requireMaterialCost) onAccept;

  @override
  State<AcceptPriceWithMaterialCostModal> createState() => _AcceptPriceWithMaterialCostModalState();
}

class _AcceptPriceWithMaterialCostModalState extends State<AcceptPriceWithMaterialCostModal> {
  late bool _requireMaterialCost;

  @override
  void initState() {
    super.initState();
    _requireMaterialCost = widget.initialRequireMaterialCost;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 20.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            
            20.0.verticalSpace,
            
            // Icon with gradient background
            Container(
              width: 64.w,
              height: 64.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [epicBlue.withOpacity(0.15), epicBlue.withOpacity(0.05)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.handshake_rounded,
                size: 32.sp,
                color: epicBlue,
              ),
            ),
            
            16.0.verticalSpace,
            
            Text(
              'Accept Offer',
              style: TextStyle(
                fontSize: 20.spMin,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0E0E0E),
                letterSpacing: -0.5,
              ),
            ),
            
            if (widget.serviceMayRequireMaterialCost) ...[
              20.0.verticalSpace,
              
              InkWell(
                onTap: () => setState(() => _requireMaterialCost = !_requireMaterialCost),
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  padding: EdgeInsets.all(14.w),
                  decoration: BoxDecoration(
                    color: _requireMaterialCost 
                        ? epicBlue.withOpacity(0.08)
                        : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: _requireMaterialCost 
                          ? epicBlue.withOpacity(0.4)
                          : Colors.grey.shade300,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 22.w,
                        height: 22.h,
                        decoration: BoxDecoration(
                          color: _requireMaterialCost ? epicBlue : Colors.white,
                          borderRadius: BorderRadius.circular(6.r),
                          border: Border.all(
                            color: _requireMaterialCost ? epicBlue : Colors.grey.shade400,
                            width: 2,
                          ),
                        ),
                        child: _requireMaterialCost
                            ? Icon(
                                Icons.check_rounded,
                                size: 14.sp,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Require Material Cost',
                              style: TextStyle(
                                fontSize: 14.spMin,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF0E0E0E),
                              ),
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              'Do you need upfront payment for materials?',
                              style: TextStyle(
                                fontSize: 12.spMin,
                                color: Colors.grey.shade600,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            
            24.0.verticalSpace,
            
            // Accept button with gradient
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                gradient: LinearGradient(
                  colors: [Color(0xFF066DD1), Color(0xFF0B5AB8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: epicBlue.withOpacity(0.3),
                    offset: Offset(0, 4.h),
                    blurRadius: 12.r,
                  ),
                ],
              ),
              width: double.infinity,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => widget.onAccept(_requireMaterialCost),
                  borderRadius: BorderRadius.circular(12.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 13.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: Colors.white,
                          size: 18.sp,
                        ),
                        10.0.horizontalSpace,
                        Text(
                          'Accept Offer',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.spMin,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            10.0.verticalSpace,
            
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                minimumSize: Size(double.infinity, 40.h),
              ),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 15.spMin,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

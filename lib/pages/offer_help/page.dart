import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/text_fields.dart';
import '../../core/extensions/animation.dart';
import '../../core/extensions/num.dart';
import '../../data/models/offer.dart';
import '../../utils/validators.dart';
import 'provider.dart';

class OfferHelpPage extends ConsumerStatefulWidget {
  const OfferHelpPage({
    super.key,
    required this.postId,
    required this.pageIsActive,
    this.offer,
  });

  final int postId;
  final Offer? offer;
  final bool pageIsActive;

  @override
  ConsumerState<OfferHelpPage> createState() => _OfferHelpPageState();
}

class _OfferHelpPageState extends ConsumerState<OfferHelpPage> {
  final _formKey = GlobalKey<FormState>();
  final _priceController = TextEditingController();
  final _responseController = TextEditingController();

  // simple presets; tune values to your market
  static const List<int> _pricePresets = <int>[2000, 5000, 10000];

  @override
  void initState() {
    super.initState();
    final offer = widget.offer;

    if (offer == null) return;

    _priceController.text = offer.price.delimit();
    _responseController.text = offer.response ?? '';

    _priceController.addListener(_controllerListener);
    _responseController.addListener(_controllerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(offerHelpPageProvider.notifier);
      notifier.updatePrice(_priceController.text);
      notifier.updateDescription(_responseController.text);
    });
  }

  @override
  void dispose() {
    _priceController.removeListener(_controllerListener);
    _responseController.removeListener(_controllerListener);
    _priceController.dispose();
    _responseController.dispose();
    super.dispose();
  }

  void _controllerListener() {
    // Rebuild so chips reflect typed value as a dynamic suggestion
    if (mounted) {
      setState(() {});
    }
  }

  int? _parseAmount(String input) {
    final String digitsOnly = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) {
      return null;
    }
    return int.tryParse(digitsOnly);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(offerHelpPageProvider);
    final notifier = ref.read(offerHelpPageProvider.notifier);

    const Color surface = Colors.white;
    const Color surfaceVariant = Color(0xFFF7F8FA);

    final TextStyle helperStyle = TextStyle(
      color: Colors.blueGrey.shade600,
      fontSize: 11.5.sp,
      height: 1.2,
    );

    final int? typedAmount = _parseAmount(_priceController.text);

    final price = state.priceInNum;
    final oldPrice = widget.offer?.price ?? 0;
    final response = state.description.trim();
    final oldResponse = widget.offer?.response?.trim() ?? '';
    final hasChanged = oldPrice != price || oldResponse != response;

    return SafeArea(
      child: PopScope<bool>(
        canPop: !hasChanged,
        onPopInvokedWithResult: (didPop, result) =>
            notifier.onPopInvokedWithResult(context, didPop, result),
        child: Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          decoration: BoxDecoration(
            color: surfaceVariant,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0.r),
              topRight: Radius.circular(20.0.r),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 18.0.h, horizontal: 16.0.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20.0.r),
                    topRight: Radius.circular(20.0.r),
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.grey.shade200,
                      width: 1,
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: EdgeInsets.all(10.sp),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF066DD1), Color(0xFF0B5AB8)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12.r),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xFF066DD1).withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Icon(
                            widget.offer == null ? Icons.diversity_3_rounded : Icons.edit_rounded,
                            color: Colors.white,
                            size: 24.sp,
                          ),
                        ),
                        12.0.horizontalSpace,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.offer == null ? 'Offer Your Help' : 'Edit Your Offer',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 20.0.spMin,
                                color: Colors.black87,
                                letterSpacing: -0.3,
                              ),
                            ),
                            2.0.verticalSpace,
                            Text(
                              widget.offer == null 
                                  ? 'Set your price and help a neighbor'
                                  : 'Update your offer details',
                              style: TextStyle(
                                fontWeight: FontWeight.w400,
                                fontSize: 13.0.spMin,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Flexible(
                child: Container(
                  margin: EdgeInsets.fromLTRB(16.0.w, 0, 16.0.w, 8.0.h),
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.0.w,
                    vertical: 20.0.h,
                  ),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(16.0.r),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .03),
                        blurRadius: 12.0,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          // Media summary (if any)

                          // Amount
                          CustomTextFormField(
                            hideLabelText: true,
                            label: 'Your Price',
                            labelIcon: Icons.payments_rounded,
                            hintText: 'Enter your price (e.g., ₦5,000)',
                            prefixIcon: Container(
                              alignment: Alignment.centerRight,
                              padding: EdgeInsets.only(right: 6.0.w),
                              child: const Text('₦'),
                            ),
                            prefixIconConstraints: BoxConstraints(
                              minWidth: 34.0.w,
                              maxWidth: 34.0.w,
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: const [NumberInputFormatter()],
                            validator: (value) =>
                                Validator.amount(value, minValue: 1000),
                            onChanged: notifier.updatePrice,
                            controller: _priceController,
                          ),
                          // Helper text under the amount input
                          Text(
                            'Tap a suggestion or enter any amount.',
                            style: helperStyle,
                          ),

                          8.0.verticalSpace,
                          Text(
                            '💡 Quick suggestions',
                            style: TextStyle(
                              fontSize: 13.0.spMin,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          8.0.verticalSpace,
                          _PricePresetChips(
                            presets: _pricePresets,
                            currentValue: typedAmount,
                            onSelected: (int value) {
                              _priceController.text = value.delimit();
                              notifier.updatePrice(value.toString());
                            },
                          ),

                          16.0.verticalSpace,

                          // Note (Optional)
                          CustomTextFormField(
                            hideLabelText: true,
                            label: 'Add a Note (Optional)',
                            labelIcon: Icons.chat_bubble_outline_rounded,
                            hintText: 'E.g., "I can help today!" or share your experience',
                            onChanged: notifier.updateDescription,
                            textCapitalization: TextCapitalization.sentences,
                            maxLength: 400,
                            maxLines: 3,
                            controller: _responseController,
                            margin: EdgeInsets.zero,
                          ),
                          Text(
                            'Leave blank if you have nothing to add.',
                            style: helperStyle,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Bottom action with elongated CTA
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(16.0.w, 8.0.h, 16.0.w, 12.0.h),
                child: Container(
                  height: 48.h,
                  decoration: BoxDecoration(
                    gradient: state.priceInNum == 0 || !hasChanged
                        ? null
                        : LinearGradient(
                            colors: [Color(0xFF066DD1), Color(0xFF0B5AB8)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                    color: state.priceInNum == 0 || !hasChanged
                        ? Colors.grey.shade300
                        : null,
                    borderRadius: BorderRadius.circular(40.0.r),
                    boxShadow: state.priceInNum == 0 || !hasChanged
                        ? null
                        : [
                            BoxShadow(
                              color: Color(0xFF066DD1).withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: state.priceInNum == 0 || !hasChanged
                          ? null
                          : () => notifier.onPostRequest(
                                context,
                                _formKey,
                                widget.postId,
                                widget.pageIsActive,
                                widget.offer,
                              ),
                      borderRadius: BorderRadius.circular(40.0.r),
                      child: Container(
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              widget.offer == null ? 'Send Offer' : 'Update Offer',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.3,
                                color: state.priceInNum == 0 || !hasChanged
                                    ? Colors.grey.shade500
                                    : Colors.white,
                              ),
                            ),
                            8.horizontalSpace,
                            Icon(
                              Icons.check_circle_rounded,
                              size: 20.sp,
                              color: state.priceInNum == 0 || !hasChanged
                                  ? Colors.grey.shade500
                                  : Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ).animateBaseButton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _PricePresetChips extends StatelessWidget {
  const _PricePresetChips({
    required this.presets,
    required this.currentValue,
    required this.onSelected,
  });

  final List<int> presets;
  final int? currentValue;
  final void Function(int value) onSelected;

  @override
  Widget build(BuildContext context) {
    final Set<int> values = <int>{...presets};
    if (currentValue != null && currentValue! > 0) {
      values.add(currentValue!);
    }

    final List<int> display = values.toList()..sort();

    return Wrap(
      spacing: 8.0.w,
      runSpacing: 6.0.h,
      children: display.map((int v) {
        final bool isSelected = currentValue == v;
        return ChoiceChip(
          label: Text(v.toPrice()),
          selected: isSelected,
          onSelected: (_) => onSelected(v),
          labelStyle: TextStyle(
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : Colors.blueGrey.shade800,
          ),
          backgroundColor: Colors.transparent,
          selectedColor: Colors.blueGrey.shade800,
          side: BorderSide(
            color: isSelected
                ? Colors.blueGrey.shade800
                : Colors.blueGrey.shade200,
            width: 1,
          ),
          checkmarkColor: Colors.white,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        );
      }).toList(),
    );
  }
}

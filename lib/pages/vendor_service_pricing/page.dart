import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../components/text_fields.dart';
import '../../constants/color_constants.dart';
import '../../core/extensions/num.dart';
import '../../data/models/vendor_profile.dart';
import '../../data/network/api_services/services.dart';
import '../../utils/snack_bar.dart';

class VendorServicePricingPage extends ConsumerStatefulWidget {
  const VendorServicePricingPage({
    super.key,
    required this.vendorServiceId,
    required this.serviceName,
  });

  final String vendorServiceId;
  final String serviceName;

  @override
  ConsumerState<VendorServicePricingPage> createState() =>
      _VendorServicePricingPageState();
}

class _VendorServicePricingPageState
    extends ConsumerState<VendorServicePricingPage> {
  bool _isLoading = true;
  bool _isSaving = false;
  VendorPricing? _pricing;

  String _pricingType = 'StartingFrom';
  final TextEditingController _startingPriceController =
      TextEditingController();
  final List<PriceItemEdit> _priceItems = [];
  bool _requireMaterialCost = false;

  // Validation errors
  String? _startingPriceError;
  final Map<int, Map<String, String?>> _priceItemErrors = {};

  final NumberFormat _currencyFormat = NumberFormat('#,##0.00', 'en_US');
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadPricing();
    _startingPriceController.addListener(_validateStartingPrice);
  }

  void _validateStartingPrice() {
    if (_pricingType != 'StartingFrom') return;

    final text = _startingPriceController.text.trim();
    if (text.isEmpty) {
      setState(() => _startingPriceError = null);
      return;
    }

    final value = double.tryParse(text);
    if (value == null) {
      setState(() => _startingPriceError = 'Please enter a valid number');
    } else if (value <= 0) {
      setState(() => _startingPriceError = 'Price must be greater than 0');
    } else {
      setState(() => _startingPriceError = null);
    }
  }

  void _validatePriceItem(int index) {
    final item = _priceItems[index];
    final errors = <String, String?>{};

    final name = item.nameController.text.trim();
    if (name.isEmpty) {
      errors['name'] = 'Name is required';
    }

    final amountText = item.amountController.text.trim();
    if (amountText.isEmpty) {
      errors['amount'] = null;
    } else {
      final amount = double.tryParse(amountText);
      if (amount == null) {
        errors['amount'] = 'Invalid amount';
      } else if (amount <= 0) {
        errors['amount'] = 'Must be greater than 0';
      }
    }

    setState(() => _priceItemErrors[index] = errors);
  }

  Future<void> _loadPricing() async {
    setState(() => _isLoading = true);

    final pricing = await ServicesController.getVendorServicePricing(
        widget.vendorServiceId);

    if (pricing != null) {
      setState(() {
        _pricing = pricing;
        _pricingType = pricing.pricingType;
        _startingPriceController.text = pricing.startingPrice?.toString() ?? '';
        _requireMaterialCost = pricing.requireMaterialCost ?? false;

        if (pricing.priceItems.isNotEmpty) {
          _priceItems.clear();
          for (var item in pricing.priceItems.where((i) => i.isActive)) {
            _priceItems.add(PriceItemEdit(
              id: item.id,
              nameController: TextEditingController(text: item.name),
              amountController:
                  TextEditingController(text: item.amount.toString()),
              sortOrder: item.sortOrder,
              isNegotiable: item.isNegotiable,
            ));
          }
        }
      });
    } else {
      // Initialize with empty state
      setState(() {
        _pricingType = 'StartingFrom';
      });
    }

    setState(() => _isLoading = false);
  }

  Future<void> _savePricing() async {
    if (_isSaving) return;

    // Validation
    if (_pricingType == 'StartingFrom') {
      final startingPrice = double.tryParse(_startingPriceController.text);
      if (startingPrice == null || startingPrice <= 0) {
        showSnackBar('Please enter a valid starting price', SnackBarType.error);
        return;
      }
    } else if (_pricingType == 'Fixed') {
      // Filter out empty items
      final validItems = _priceItems.where((item) {
        final hasName = item.nameController.text.trim().isNotEmpty;
        final hasAmount = item.amountController.text.trim().isNotEmpty;
        return hasName || hasAmount;
      }).toList();

      if (validItems.isEmpty) {
        showSnackBar(
            'Please add at least one price package', SnackBarType.error);
        return;
      }

      // Validate only non-empty items
      for (var item in validItems) {
        if (item.nameController.text.trim().isEmpty) {
          showSnackBar(
              'Please enter a name for all packages', SnackBarType.error);
          return;
        }
        final amount = double.tryParse(item.amountController.text);
        if (amount == null || amount <= 0) {
          showSnackBar('Please enter valid amounts for all packages',
              SnackBarType.error);
          return;
        }
      }
    }

    setState(() => _isSaving = true);

    final response = await ServicesController.updateVendorServicePricing(
      vendorServiceId: widget.vendorServiceId,
      pricingType: _pricingType,
      startingPrice: _pricingType == 'StartingFrom'
          ? double.tryParse(_startingPriceController.text)
          : null,
      requireMaterialCost: _requireMaterialCost,
      priceItems: _pricingType == 'Fixed'
          ? _priceItems
              .where((item) =>
                  item.nameController.text.trim().isNotEmpty &&
                  item.amountController.text.trim().isNotEmpty)
              .toList()
              .asMap()
              .entries
              .map((entry) => {
                    if (entry.value.id != null) 'id': entry.value.id!,
                    'name': entry.value.nameController.text.trim(),
                    'amount': double.parse(entry.value.amountController.text),
                    'isActive': true,
                    'sortOrder': entry.key,
                    'isNegotiable': entry.value.isNegotiable,
                  })
              .toList()
          : null,
    );

    setState(() => _isSaving = false);

    if (!mounted) return;

    if (response.data == true) {
      showSnackBar('Pricing updated successfully', SnackBarType.success);
      Navigator.pop(context, true);
    } else {
      showSnackBar(response.error?.message ?? 'Failed to update pricing',
          SnackBarType.error);
    }
  }

  void _addPriceItem() {
    HapticFeedback.lightImpact();
    setState(() {
      final newItem = PriceItemEdit(
        nameController: TextEditingController(),
        amountController: TextEditingController(),
        sortOrder: _priceItems.length,
      );
      newItem.nameController
          .addListener(() => _validatePriceItem(_priceItems.indexOf(newItem)));
      newItem.amountController
          .addListener(() => _validatePriceItem(_priceItems.indexOf(newItem)));
      _priceItems.add(newItem);
    });

    // Scroll to the bottom after the new item is added
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _removePriceItem(int index) {
    HapticFeedback.mediumImpact();
    setState(() {
      _priceItems[index].dispose();
      _priceItems.removeAt(index);
      _priceItemErrors.remove(index);
    });
  }

  void _movePriceItem(int oldIndex, int newIndex) {
    if (newIndex < 0 || newIndex >= _priceItems.length) return;

    HapticFeedback.selectionClick();
    setState(() {
      final item = _priceItems.removeAt(oldIndex);
      _priceItems.insert(newIndex, item);

      // Update sort orders
      for (int i = 0; i < _priceItems.length; i++) {
        _priceItems[i].sortOrder = i;
      }
    });
  }

  @override
  void dispose() {
    _startingPriceController.dispose();
    _scrollController.dispose();
    for (var item in _priceItems) {
      item.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('Pricing - ${widget.serviceName}'),
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        actions: [
          if (_isSaving)
            Padding(
              padding: EdgeInsets.all(16.w),
              child: SizedBox(
                height: 24.h,
                width: 24.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(epicBlue),
                ),
              ),
            )
          else
            IconButton(
              onPressed: _savePricing,
              icon: Icon(Icons.check, color: epicBlue),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.fromLTRB(
                20.w,
                20.h,
                20.w,
                40.h + MediaQuery.of(context).padding.bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Pricing Type Selection
                  Text(
                    'Pricing Type',
                    style: TextStyle(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF111827),
                    ),
                  ),
                  16.0.verticalSpace,

                  Row(
                    children: [
                      Expanded(
                        child: _PricingTypeCard(
                          title: 'Starting From',
                          subtitle: 'Show a base price',
                          icon: Icons.arrow_upward_rounded,
                          isSelected: _pricingType == 'StartingFrom',
                          onTap: () => setState(() {
                            _pricingType = 'StartingFrom';
                            _startingPriceError = null;
                          }),
                        ),
                      ),
                      16.0.horizontalSpace,
                      Expanded(
                        child: _PricingTypeCard(
                          title: 'Fixed Price',
                          subtitle: 'List specific packages',
                          icon: Icons.list_alt_rounded,
                          isSelected: _pricingType == 'Fixed',
                          onTap: () => setState(() => _pricingType = 'Fixed'),
                        ),
                      ),
                    ],
                  ),

                  32.0.verticalSpace,

                  // Material Cost Option
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: Colors.grey.shade200,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Require Material Cost',
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF111827),
                                ),
                              ),
                              4.0.verticalSpace,
                              Text(
                                'Allow requesting upfront material cost after order starts',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: const Color(0xFF6B7280),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        12.0.horizontalSpace,
                        Switch(
                          value: _requireMaterialCost,
                          onChanged: (value) {
                            setState(() => _requireMaterialCost = value);
                          },
                          activeColor: epicBlue,
                        ),
                      ],
                    ),
                  ),

                  32.0.verticalSpace,

                  // Pricing Fields
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.1),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: _pricingType == 'StartingFrom'
                        ? _buildStartingPriceSection()
                        : _buildFixedPriceSection(),
                  ),

                  32.0.verticalSpace,

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _savePricing,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: epicBlue,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        disabledBackgroundColor: epicBlue.withOpacity(0.5),
                      ),
                      child: _isSaving
                          ? SizedBox(
                              height: 20.h,
                              width: 20.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                    Colors.white),
                              ),
                            )
                          : Text(
                              'Save Pricing',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStartingPriceSection() {
    return Container(
      key: const ValueKey('starting-price'),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  Icons.payments_outlined,
                  color: const Color(0xFF10B981),
                  size: 20.sp,
                ),
              ),
              12.0.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Starting Price',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF111827),
                      ),
                    ),
                    Text(
                      'Actual price may vary',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          20.0.verticalSpace,
          CustomTextFormField(
            controller: _startingPriceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            hintText: '10,000.00',
            errorText: _startingPriceError,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
            radius: 12.0,
            prefixIcon: Container(
              padding: EdgeInsets.only(left: 16.w, right: 8.w),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '₦',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF111827),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Container(
                    width: 1,
                    height: 24.h,
                    color: Colors.grey.shade300,
                  ),
                ],
              ),
            ),
          ),
          if (_startingPriceController.text.isNotEmpty &&
              _startingPriceError == null) ...[
            12.0.verticalSpace,
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.visibility_outlined,
                    size: 16.sp,
                    color: const Color(0xFF6B7280),
                  ),
                  8.0.horizontalSpace,
                  Expanded(
                    child: Text(
                      'Customers will see: "From ₦${_currencyFormat.format(double.tryParse(_startingPriceController.text) ?? 0)}"',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: const Color(0xFF374151),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFixedPriceSection() {
    return Container(
      key: const ValueKey('fixed-price'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: epicBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(
                        Icons.list_alt,
                        color: epicBlue,
                        size: 20.sp,
                      ),
                    ),
                    12.0.horizontalSpace,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Price Packages',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF111827),
                          ),
                        ),
                        Text(
                          '${_priceItems.length} ${_priceItems.length == 1 ? 'package' : 'packages'}',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: _addPriceItem,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: epicBlue,
                    foregroundColor: Colors.white,
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  icon: Icon(Icons.add, size: 18.sp, color: Colors.white),
                  label: Text(
                    'Add',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          16.0.verticalSpace,
          if (_priceItems.isEmpty)
            _buildEmptyState()
          else
            ..._priceItems.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return _buildPriceItemCard(index, item);
            }),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: EdgeInsets.all(40.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 2,
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              size: 48.sp,
              color: Colors.grey.shade400,
            ),
          ),
          16.0.verticalSpace,
          Text(
            'No Packages Yet',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF374151),
            ),
          ),
          8.0.verticalSpace,
          Text(
            'Add your first package to get started',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.sp,
              color: const Color(0xFF6B7280),
            ),
          ),
          20.0.verticalSpace,
          OutlinedButton.icon(
            onPressed: _addPriceItem,
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: epicBlue, width: 2),
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            icon: Icon(Icons.add, color: epicBlue),
            label: Text(
              'Add Package',
              style: TextStyle(
                color: epicBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceItemCard(int index, PriceItemEdit item) {
    final errors = _priceItemErrors[index] ?? {};

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color:
                errors.isNotEmpty ? Colors.red.shade200 : Colors.grey.shade200,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 32.w,
                  height: 32.h,
                  decoration: BoxDecoration(
                    color: epicBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: epicBlue,
                      ),
                    ),
                  ),
                ),
                12.0.horizontalSpace,
                Expanded(
                  child: Text(
                    'Package ${index + 1}',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF374151),
                    ),
                  ),
                ),
                // Reorder buttons
                if (_priceItems.length > 1) ...[
                  IconButton(
                    icon: Icon(Icons.arrow_upward, size: 18.sp),
                    onPressed: index == 0
                        ? null
                        : () => _movePriceItem(index, index - 1),
                    color: epicBlue,
                    padding: EdgeInsets.all(8.w),
                    constraints: const BoxConstraints(),
                  ),
                  IconButton(
                    icon: Icon(Icons.arrow_downward, size: 18.sp),
                    onPressed: index == _priceItems.length - 1
                        ? null
                        : () => _movePriceItem(index, index + 1),
                    color: epicBlue,
                    padding: EdgeInsets.all(8.w),
                    constraints: const BoxConstraints(),
                  ),
                ],
                IconButton(
                  icon: Icon(Icons.delete_outline, size: 20.sp),
                  color: Colors.red,
                  onPressed: () => _removePriceItem(index),
                  padding: EdgeInsets.all(8.w),
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            16.0.verticalSpace,
            CustomTextFormField(
              controller: item.nameController,
              hintText: 'e.g., Basic Package, Premium Package',
              labelText: 'Package Name',
              errorText: errors['name'],
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
              radius: 12.0,
            ),
            16.0.verticalSpace,
            CustomTextFormField(
              controller: item.amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              hintText: '10,000.00',
              labelText: 'Price',
              errorText: errors['amount'],
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
              radius: 12.0,
              prefixIcon: Container(
                padding: EdgeInsets.only(left: 16.w, right: 8.w),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '₦',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF111827),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Container(
                      width: 1,
                      height: 24.h,
                      color: Colors.grey.shade300,
                    ),
                  ],
                ),
              ),
            ),
            16.0.verticalSpace,
            InkWell(
              onTap: () {
                setState(() {
                  item.isNegotiable = !item.isNegotiable;
                });
              },
              borderRadius: BorderRadius.circular(10.r),
              child: Container(
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: item.isNegotiable
                      ? epicBlue.withOpacity(0.08)
                      : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: item.isNegotiable ? epicBlue : Colors.grey.shade300,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: item.isNegotiable
                            ? epicBlue.withOpacity(0.15)
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(
                        item.isNegotiable
                            ? Icons.handshake
                            : Icons.handshake_outlined,
                        color:
                            item.isNegotiable ? epicBlue : Colors.grey.shade600,
                        size: 20.sp,
                      ),
                    ),
                    12.0.horizontalSpace,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Price is Negotiable',
                            style: TextStyle(
                              fontSize: 15.sp,
                              color: item.isNegotiable
                                  ? epicBlue
                                  : Colors.grey.shade800,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          3.0.verticalSpace,
                          Text(
                            'Allow customers to request a different price',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    12.0.horizontalSpace,
                    Transform.scale(
                      scale: 1.15,
                      child: Checkbox(
                        value: item.isNegotiable,
                        onChanged: (value) {
                          setState(() {
                            item.isNegotiable = value ?? false;
                          });
                        },
                        activeColor: epicBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PricingTypeCard extends StatelessWidget {
  const _PricingTypeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: isSelected ? epicBlue.withOpacity(0.08) : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isSelected ? epicBlue : Colors.grey.shade300,
            width: 2.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: epicBlue.withOpacity(0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: isSelected
                    ? epicBlue.withOpacity(0.15)
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                icon,
                color: isSelected ? epicBlue : Colors.grey.shade600,
                size: 28.sp,
              ),
            ),
            12.0.verticalSpace,
            Text(
              title,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: isSelected ? epicBlue : const Color(0xFF374151),
              ),
            ),
            4.0.verticalSpace,
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.sp,
                color: const Color(0xFF6B7280),
              ),
            ),
            SizedBox(height: 8.h),
            Icon(
              Icons.check_circle,
              color: isSelected ? epicBlue : Colors.transparent,
              size: 20.sp,
            ),
          ],
        ),
      ),
    );
  }
}

class PriceItemEdit {
  final int? id;
  final TextEditingController nameController;
  final TextEditingController amountController;
  int sortOrder;
  bool isNegotiable;

  PriceItemEdit({
    this.id,
    required this.nameController,
    required this.amountController,
    required this.sortOrder,
    this.isNegotiable = false,
  });

  void dispose() {
    nameController.dispose();
    amountController.dispose();
  }
}

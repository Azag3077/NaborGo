import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
  ConsumerState<VendorServicePricingPage> createState() => _VendorServicePricingPageState();
}

class _VendorServicePricingPageState extends ConsumerState<VendorServicePricingPage> {
  bool _isLoading = true;
  bool _isSaving = false;
  VendorPricing? _pricing;

  String _pricingType = 'StartingFrom';
  final TextEditingController _startingPriceController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final List<PriceItemEdit> _priceItems = [];

  @override
  void initState() {
    super.initState();
    _loadPricing();
  }

  Future<void> _loadPricing() async {
    setState(() => _isLoading = true);
    
    final pricing = await ServicesController.getVendorServicePricing(widget.vendorServiceId);
    
    if (pricing != null) {
      setState(() {
        _pricing = pricing;
        _pricingType = pricing.pricingType;
        _startingPriceController.text = pricing.startingPrice?.toString() ?? '';
        _notesController.text = pricing.notes ?? '';
        
        if (pricing.priceItems.isNotEmpty) {
          _priceItems.clear();
          for (var item in pricing.priceItems.where((i) => i.isActive)) {
            _priceItems.add(PriceItemEdit(
              id: item.id,
              nameController: TextEditingController(text: item.name),
              amountController: TextEditingController(text: item.amount.toString()),
              sortOrder: item.sortOrder,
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
      if (_priceItems.isEmpty) {
        showSnackBar('Please add at least one price item', SnackBarType.error);
        return;
      }
      
      for (var item in _priceItems) {
        if (item.nameController.text.trim().isEmpty) {
          showSnackBar('Please enter a name for all price items', SnackBarType.error);
          return;
        }
        final amount = double.tryParse(item.amountController.text);
        if (amount == null || amount <= 0) {
          showSnackBar('Please enter valid amounts for all price items', SnackBarType.error);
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
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      priceItems: _pricingType == 'Fixed' 
        ? _priceItems.asMap().entries.map((entry) => {
            if (entry.value.id != null) 'id': entry.value.id!,
            'name': entry.value.nameController.text.trim(),
            'amount': double.parse(entry.value.amountController.text),
            'isActive': true,
            'sortOrder': entry.key,
          }).toList()
        : null,
    );

    setState(() => _isSaving = false);

    if (!mounted) return;

    if (response.data == true) {
      showSnackBar('Pricing updated successfully', SnackBarType.success);
      Navigator.pop(context, true);
    } else {
      showSnackBar(response.error?.message ?? 'Failed to update pricing', SnackBarType.error);
    }
  }

  void _addPriceItem() {
    setState(() {
      _priceItems.add(PriceItemEdit(
        nameController: TextEditingController(),
        amountController: TextEditingController(),
        sortOrder: _priceItems.length,
      ));
    });
  }

  void _removePriceItem(int index) {
    setState(() {
      _priceItems[index].dispose();
      _priceItems.removeAt(index);
    });
  }

  @override
  void dispose() {
    _startingPriceController.dispose();
    _notesController.dispose();
    for (var item in _priceItems) {
      item.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pricing - ${widget.serviceName}'),
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pricing Type Selection
                Text(
                  'Pricing Type',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                12.0.verticalSpace,
                
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _pricingType = 'StartingFrom'),
                        child: Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: _pricingType == 'StartingFrom' 
                              ? epicBlue.withOpacity(0.1) 
                              : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: _pricingType == 'StartingFrom' 
                                ? epicBlue 
                                : Colors.grey.shade300,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.trending_up_rounded,
                                color: _pricingType == 'StartingFrom' 
                                  ? epicBlue 
                                  : Colors.grey.shade600,
                                size: 32.sp,
                              ),
                              8.0.verticalSpace,
                              Text(
                                'Starting From',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: _pricingType == 'StartingFrom' 
                                    ? epicBlue 
                                    : Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    16.0.horizontalSpace,
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _pricingType = 'Fixed'),
                        child: Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: _pricingType == 'Fixed' 
                              ? epicBlue.withOpacity(0.1) 
                              : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: _pricingType == 'Fixed' 
                                ? epicBlue 
                                : Colors.grey.shade300,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.receipt_long_rounded,
                                color: _pricingType == 'Fixed' 
                                  ? epicBlue 
                                  : Colors.grey.shade600,
                                size: 32.sp,
                              ),
                              8.0.verticalSpace,
                              Text(
                                'Fixed Price',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: _pricingType == 'Fixed' 
                                    ? epicBlue 
                                    : Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                
                24.0.verticalSpace,
                
                // Pricing Fields
                if (_pricingType == 'StartingFrom') ...[
                  Text(
                    'Starting Price',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  8.0.verticalSpace,
                  CustomTextFormField(
                    controller: _startingPriceController,
                    keyboardType: TextInputType.number,
                    hintText: 'Enter starting price',
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(left: 12.w, right: 8.w),
                      child: Text(
                        '₦',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Price Items',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _addPriceItem,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Item'),
                      ),
                    ],
                  ),
                  8.0.verticalSpace,
                  
                  if (_priceItems.isEmpty)
                    Container(
                      padding: EdgeInsets.all(32.w),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 48.sp,
                              color: Colors.grey.shade400,
                            ),
                            8.0.verticalSpace,
                            Text(
                              'No price items added yet',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._priceItems.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      return Container(
                        margin: EdgeInsets.only(bottom: 12.h),
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Item ${index + 1}',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  color: Colors.red,
                                  onPressed: () => _removePriceItem(index),
                                ),
                              ],
                            ),
                            8.0.verticalSpace,
                            CustomTextFormField(
                              controller: item.nameController,
                              hintText: 'Item name',
                              labelText: 'Name',
                            ),
                            12.0.verticalSpace,
                            CustomTextFormField(
                              controller: item.amountController,
                              keyboardType: TextInputType.number,
                              hintText: 'Amount',
                              labelText: 'Amount',
                              prefixIcon: Padding(
                                padding: EdgeInsets.only(left: 12.w, right: 8.w),
                                child: Text(
                                  '₦',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
                
                24.0.verticalSpace,
                
                // Notes
                Text(
                  'Notes (Optional)',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                8.0.verticalSpace,
                  CustomTextFormField(
                  maxLines: 3,
                ),
                
                32.0.verticalSpace,
                
                // Save Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _savePricing,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: epicBlue,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: _isSaving
                      ? SizedBox(
                          height: 20.h,
                          width: 20.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          'Save Pricing',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}

class PriceItemEdit {
  final String? id;
  final TextEditingController nameController;
  final TextEditingController amountController;
  final int sortOrder;

  PriceItemEdit({
    this.id,
    required this.nameController,
    required this.amountController,
    required this.sortOrder,
  });

  void dispose() {
    nameController.dispose();
    amountController.dispose();
  }
}

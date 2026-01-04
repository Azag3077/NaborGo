import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/app_buttons.dart';
import '../../../components/text_fields.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../data/enums.dart';
import '../../../data/models/service_price_item_template.dart';
import '../../../data/network/api_services/services.dart';

const _textStyleMedium = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w500,
);

const _textStyleSmall = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w400,
);

/// Widget for managing pricing configuration for a vendor service
class PricingSection extends ConsumerStatefulWidget {
  const PricingSection({
    super.key,
    required this.serviceId,
    required this.pricingType,
    required this.startingPrice,
    required this.priceItemNames,
    required this.priceItemAmounts,
    required this.priceItemIsNegotiables,
    required this.onPricingTypeChanged,
    required this.onStartingPriceChanged,
    required this.onPriceItemsChanged,
    this.needsPhysicalInspection,
  });

  final int? serviceId;
  final VendorServicePricingType? pricingType;
  final double? startingPrice;
  final List<String> priceItemNames;
  final List<double> priceItemAmounts;
  final List<bool> priceItemIsNegotiables;
  final Function(VendorServicePricingType?) onPricingTypeChanged;
  final Function(double?) onStartingPriceChanged;
  final Function(
          List<String> names, List<double> amounts, List<bool> isNegotiables)
      onPriceItemsChanged;
  final bool? needsPhysicalInspection;

  @override
  ConsumerState<PricingSection> createState() => _PricingSectionState();
}

class _PricingSectionState extends ConsumerState<PricingSection> {
  List<ServicePriceItemTemplate> _templates = [];
  bool _isLoadingTemplates = false;
  int _loadedTemplateCount = 0;
  final List<TextEditingController> _nameControllers = [];
  final List<TextEditingController> _amountControllers = [];

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  @override
  void didUpdateWidget(PricingSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.serviceId != widget.serviceId) {
      // Auto-select pricing type based on needsPhysicalInspection
      if (widget.pricingType == null &&
          widget.needsPhysicalInspection != null) {
        final defaultPricingType = widget.needsPhysicalInspection == true
            ? VendorServicePricingType.fixed
            : null;
        if (defaultPricingType != null) {
          widget.onPricingTypeChanged(defaultPricingType);
        }
      }
      // Fetch templates after pricing type is set
      _fetchTemplates();
    }
    // Fetch templates when switching to fixed pricing
    if (oldWidget.pricingType != widget.pricingType &&
        widget.pricingType == VendorServicePricingType.fixed) {
      _fetchTemplates();
    }
    // Only reinitialize controllers if the list length changed
    // Don't reinitialize on every value change to preserve typing
    if (oldWidget.priceItemNames.length != widget.priceItemNames.length) {
      _initializeControllers();
    }
  }

  void _initializeControllers() {
    // Dispose old controllers
    for (var controller in _nameControllers) {
      controller.dispose();
    }
    for (var controller in _amountControllers) {
      controller.dispose();
    }
    _nameControllers.clear();
    _amountControllers.clear();

    // Create new controllers with current data
    for (int i = 0; i < widget.priceItemNames.length; i++) {
      _nameControllers
          .add(TextEditingController(text: widget.priceItemNames[i]));
      _amountControllers.add(
        TextEditingController(
          text: widget.priceItemAmounts[i] > 0
              ? widget.priceItemAmounts[i].toStringAsFixed(0)
              : '',
        ),
      );
    }
  }

  @override
  void dispose() {
    for (var controller in _nameControllers) {
      controller.dispose();
    }
    for (var controller in _amountControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _fetchTemplates() async {
    if (widget.serviceId == null) return;

    setState(() {
      _isLoadingTemplates = true;
    });

    try {
      final templates = await ServicesController.getServicePriceItemTemplates(
          widget.serviceId!);
      if (mounted) {
        setState(() {
          _templates = templates;
          _isLoadingTemplates = false;
        });

        // Automatically load first 3 templates if available and no items exist yet
        // If no templates, add one empty price item by default
        if (widget.priceItemNames.isEmpty) {
          if (templates.isNotEmpty) {
            _loadTemplates(count: 3);
          } else {
            _addPriceItem();
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingTemplates = false;
        });
      }
    }
  }

  void _loadTemplates({int? count}) {
    // Determine how many templates to load
    final templatesToLoad = count != null
        ? _templates.take(count).toList()
        : _templates.skip(_loadedTemplateCount).toList();

    if (templatesToLoad.isEmpty) return;

    final names = List<String>.from(widget.priceItemNames);
    final amounts = List<double>.from(widget.priceItemAmounts);
    final isNegotiables = List<bool>.from(widget.priceItemIsNegotiables);

    for (var template in templatesToLoad) {
      names.add(template.name);
      amounts.add(0);
      isNegotiables.add(false);
      _nameControllers.add(TextEditingController(text: template.name));
      _amountControllers.add(TextEditingController(text: ''));
    }

    setState(() {
      _loadedTemplateCount = count ?? _templates.length;
    });

    widget.onPriceItemsChanged(names, amounts, isNegotiables);
  }

  void _addPriceItem() {
    final names = List<String>.from(widget.priceItemNames);
    final amounts = List<double>.from(widget.priceItemAmounts);
    final isNegotiables = List<bool>.from(widget.priceItemIsNegotiables);

    names.add('');
    amounts.add(0);
    isNegotiables.add(false);

    _nameControllers.add(TextEditingController());
    _amountControllers.add(TextEditingController());

    widget.onPriceItemsChanged(names, amounts, isNegotiables);
  }

  void _removePriceItem(int index) {
    final names = List<String>.from(widget.priceItemNames);
    final amounts = List<double>.from(widget.priceItemAmounts);
    final isNegotiables = List<bool>.from(widget.priceItemIsNegotiables);

    names.removeAt(index);
    amounts.removeAt(index);
    isNegotiables.removeAt(index);

    _nameControllers[index].dispose();
    _amountControllers[index].dispose();
    _nameControllers.removeAt(index);
    _amountControllers.removeAt(index);

    widget.onPriceItemsChanged(names, amounts, isNegotiables);
  }

  void _updatePriceItemName(int index, String value) {
    final names = List<String>.from(widget.priceItemNames);
    names[index] = value;
    widget.onPriceItemsChanged(
        names, widget.priceItemAmounts, widget.priceItemIsNegotiables);
  }

  void _updatePriceItemAmount(int index, String value) {
    final amounts = List<double>.from(widget.priceItemAmounts);
    final newAmount = double.tryParse(value) ?? 0;

    // Only update if the value actually changed to avoid unnecessary rebuilds
    if (amounts[index] != newAmount) {
      amounts[index] = newAmount;
      widget.onPriceItemsChanged(
          widget.priceItemNames, amounts, widget.priceItemIsNegotiables);
    }
  }

  void _toggleNegotiable(int index) {
    final isNegotiables = List<bool>.from(widget.priceItemIsNegotiables);
    isNegotiables[index] = !isNegotiables[index];
    widget.onPriceItemsChanged(
        widget.priceItemNames, widget.priceItemAmounts, isNegotiables);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        16.0.verticalSpace,
        Text(
          'Pricing (Optional)',
          style: _textStyleMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: epicBlue,
          ),
        ),
        8.0.verticalSpace,
        Text(
          'Add pricing information for this service',
          style: _textStyleSmall.copyWith(
            color: Colors.grey[600],
          ),
        ),
        16.0.verticalSpace,

        // Pricing Type Selection
        Row(
          children: [
            Expanded(
              child: _buildPricingTypeButton(
                'Fixed Price',
                VendorServicePricingType.fixed,
                widget.pricingType == VendorServicePricingType.fixed,
              ),
            ),
            12.0.horizontalSpace,
            Expanded(
              child: _buildPricingTypeButton(
                'Starting From',
                VendorServicePricingType.startingFrom,
                widget.pricingType == VendorServicePricingType.startingFrom,
              ),
            ),
          ],
        ),

        if (widget.pricingType != null) ...[
          16.0.verticalSpace,
          if (widget.pricingType == VendorServicePricingType.startingFrom)
            _buildStartingPriceInput()
          else
            _buildFixedPriceItems(),
        ],
      ],
    );
  }

  Widget _buildPricingTypeButton(
      String label, VendorServicePricingType type, bool isSelected) {
    // Disable "Starting From" button if needsPhysicalInspection is true
    final isDisabled = widget.needsPhysicalInspection == true &&
        type == VendorServicePricingType.startingFrom;

    return InkWell(
      onTap: isDisabled
          ? null
          : () {
              if (isSelected) {
                widget.onPricingTypeChanged(null);
              } else {
                widget.onPricingTypeChanged(type);
                if (type == VendorServicePricingType.fixed &&
                    widget.serviceId != null) {
                  _fetchTemplates();
                }
              }
            },
      borderRadius: BorderRadius.circular(8.r),
      child: Opacity(
        opacity: isDisabled ? 0.5 : 1.0,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 12.w),
          decoration: BoxDecoration(
            color: isSelected ? epicBlue.withOpacity(0.1) : Colors.grey[100],
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: isSelected ? epicBlue : Colors.grey[300]!,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? Icons.check_circle : Icons.circle_outlined,
                color: isSelected ? epicBlue : Colors.grey[400],
                size: 18.r,
              ),
              6.0.horizontalSpace,
              Flexible(
                child: Text(
                  label,
                  style: _textStyleSmall.copyWith(
                    color: isSelected ? epicBlue : Colors.grey[700],
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStartingPriceInput() {
    return CustomTextFormField(
      label: 'Starting Price',
      hintText: 'Enter starting price',
      initialValue: widget.startingPrice?.toStringAsFixed(0),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (value) {
        widget.onStartingPriceChanged(double.tryParse(value));
      },
      labelIcon: Icons.currency_exchange,
    );
  }

  Widget _buildFixedPriceItems() {
    final hasMoreTemplates = _loadedTemplateCount < _templates.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Price Items',
              style: _textStyleMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (hasMoreTemplates && !_isLoadingTemplates)
              TextButton.icon(
                onPressed: () => _loadTemplates(),
                icon: Icon(Icons.add_circle_outline, size: 16.r),
                label: Text('Load More Templates'),
                style: TextButton.styleFrom(
                  foregroundColor: epicBlue,
                  textStyle: _textStyleSmall,
                ),
              ),
          ],
        ),
        8.0.verticalSpace,
        if (_isLoadingTemplates)
          Center(
            child: Padding(
              padding: EdgeInsets.all(16.h),
              child: CircularProgressIndicator(color: epicBlue),
            ),
          )
        else ...[
          ...List.generate(
            widget.priceItemNames.length,
            (index) => _buildPriceItemRow(index),
          ),
          4.0.verticalSpace,
          TextButton.icon(
            onPressed: _addPriceItem,
            icon: Icon(Icons.add, size: 20.r),
            label: Text('Add Price Item'),
            style: TextButton.styleFrom(
              foregroundColor: epicBlue,
              padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 16.w),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPriceItemRow(int index) {
    final isNegotiable = widget.priceItemIsNegotiables.length > index
        ? widget.priceItemIsNegotiables[index]
        : false;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1.5,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: epicBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  'Package ${index + 1}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: epicBlue,
                  ),
                ),
              ),
              Spacer(),
              IconButton(
                onPressed: () => _removePriceItem(index),
                icon: Icon(Icons.delete_outline, color: Colors.red),
                iconSize: 20.r,
                padding: EdgeInsets.all(8.r),
                constraints: BoxConstraints(),
              ),
            ],
          ),
          12.0.verticalSpace,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: CustomTextFormField(
                  label: 'Package Name',
                  hintText: 'e.g., Adult Trim, Kids Cut',
                  controller: _nameControllers[index],
                  onChanged: (value) => _updatePriceItemName(index, value),
                  textCapitalization: TextCapitalization.words,
                ),
              ),
              12.0.horizontalSpace,
              Expanded(
                flex: 2,
                child: CustomTextFormField(
                  label: 'Price',
                  hintText: '0',
                  controller: _amountControllers[index],
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (value) => _updatePriceItemAmount(index, value),
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(left: 12.w, right: 4.w),
                    child: Text(
                      '₦',
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  prefixIconConstraints:
                      BoxConstraints(minWidth: 0, minHeight: 0),
                ),
              ),
            ],
          ),
          12.0.verticalSpace,
          InkWell(
            onTap: () => _toggleNegotiable(index),
            borderRadius: BorderRadius.circular(8.r),
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
              decoration: BoxDecoration(
                color: isNegotiable
                    ? epicBlue.withOpacity(0.08)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: isNegotiable ? epicBlue : Colors.grey.shade300,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isNegotiable ? Icons.handshake : Icons.handshake_outlined,
                    color: isNegotiable ? epicBlue : Colors.grey.shade600,
                    size: 20.sp,
                  ),
                  10.0.horizontalSpace,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Price is Negotiable',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color:
                                isNegotiable ? epicBlue : Colors.grey.shade800,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        2.0.verticalSpace,
                        Text(
                          'Customers can request a different price',
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  8.0.horizontalSpace,
                  Transform.scale(
                    scale: 1.1,
                    child: Checkbox(
                      value: isNegotiable,
                      onChanged: (value) => _toggleNegotiable(index),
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
    );
  }
}

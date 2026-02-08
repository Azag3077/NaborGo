import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../../../components/animated_widgets.dart';
import '../../../components/bottom_sheet_layout.dart';
import '../../../components/buttons.dart';
import '../../../components/picked_image_container.dart';
import '../../../components/text_fields.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../data/models/vendor_profile.dart';
import '../../../routers/router.dart';
import '../../post_request/provider.dart';
import '../../vendors/page.dart';

final _isNowProvider = StateProvider.autoDispose<bool>((_) => true);

final _selectedDateStateProvider =
    StateProvider.autoDispose<DateTime?>((_) => null);

final _selectedTimeStateProvider =
    StateProvider.autoDispose<TimeOfDay?>((_) => null);

class _DatePickerSheetContent extends StatelessWidget {
  const _DatePickerSheetContent(this.initialDate);

  final DateTime? initialDate;

  DateTime get _initialDate => initialDate ?? DateTime.now();

  @override
  Widget build(BuildContext context) {
    DateTime datetime = _initialDate;
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;

    return Padding(
      padding:
          EdgeInsets.fromLTRB(16.0.w, 48.0.h, 16.0.w, 24.0.h + bottomPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Text(
            'Pick a date',
            style: TextStyle(
              fontSize: 32.0,
              fontWeight: FontWeight.w600,
            ),
          ),
          16.0.verticalSpace,
          CalendarDatePicker(
            initialDate: _initialDate,
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(30.days),
            onDateChanged: (value) {
              datetime = value.copyWith(
                minute: _initialDate.minute,
                hour: _initialDate.hour,
              );
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              TextButton(
                onPressed: () => pop(context),
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0.r),
                  ),
                  minimumSize: Size(120.0.w, 40.0.h),
                ),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => pop(context, datetime),
                style: FilledButton.styleFrom(
                  foregroundColor: epicBlue,
                  backgroundColor: tileColor,
                  minimumSize: Size(120.0.w, 40.0.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0.r),
                  ),
                ),
                child: const Text('Apply'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimePickerSheetContent extends StatelessWidget {
  const _TimePickerSheetContent(this.initialTime);

  final TimeOfDay initialTime;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          48.0.verticalSpace,
          const Text(
            'Enter time',
            style: TextStyle(
              fontSize: 32.0,
              fontWeight: FontWeight.w600,
            ),
          ),
          16.0.verticalSpace,
          TimePickerTheme(
            data: const TimePickerThemeData(
              padding: EdgeInsets.zero,
              backgroundColor: Colors.transparent,
              helpTextStyle: TextStyle(fontSize: 0),
            ),
            child: TimePickerDialog(
              initialTime: initialTime,
              initialEntryMode: TimePickerEntryMode.input,
            ),
          ),
          24.0.verticalSpace,
        ],
      ),
    );
  }
}

class BookADateBottomSheet extends ConsumerStatefulWidget {
  const BookADateBottomSheet({
    super.key,
    this.data,
    required this.onConfirmOrder,
    this.vendorPricing,
    this.existingOrderData,
    this.isNegotiationMode = false,
    this.isEditingExistingOrder = false,
    this.serviceMayRequireMaterialCost = false,
    this.initialRequireMaterialCost = false,
    this.isVendor = false,
  });

  final Function(DateTime?, String?, List<String>, String?,
      List<Map<String, dynamic>>?, double?, bool?) onConfirmOrder;
  final (DateTime?, String?, List<String>, String?)? data;
  final VendorPricing? vendorPricing;
  final List<Map<String, dynamic>>?
      existingOrderData; // existing price items with quantities
  final bool isNegotiationMode; // true when negotiating existing order
  final bool
      isEditingExistingOrder; // true when editing an existing order (not for pre-selection)
  final bool serviceMayRequireMaterialCost;
  final bool initialRequireMaterialCost;
  final bool isVendor; // true when used by vendor, false for customer

  @override
  ConsumerState<BookADateBottomSheet> createState() =>
      _BookADateBottomSheetState();
}

class _BookADateBottomSheetState extends ConsumerState<BookADateBottomSheet>
    with WidgetsBindingObserver {
  final _commentController = TextEditingController();
  final _addressController = TextEditingController();
  String? _selectedAddress;
  final Map<int, int> _selectedQuantities = {}; // priceItemId -> quantity
  final Map<int, double> _negotiablePrices =
      {}; // priceItemId -> negotiable price
  final Map<int, String?> _negotiablePriceErrors =
      {}; // priceItemId -> error message
  final Map<int, TextEditingController> _negotiablePriceControllers =
      {}; // priceItemId -> text controller
  int?
      _expandedNegotiableItemId; // Track which item's negotiable input is expanded
  final FocusNode _negotiablePriceFocusNode = FocusNode();
  bool _isKeyboardVisible = false;
  late bool _requireMaterialCost;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _commentController.text = widget.data?.$2 ?? '';
    _addressController.text = widget.data?.$4 ?? '';
    _selectedAddress = widget.data?.$4;
    _requireMaterialCost = widget.initialRequireMaterialCost;

    // Pre-populate existing order data
    if (widget.existingOrderData != null) {
      debugPrint(
          'Pre-populating ${widget.existingOrderData!.length} order items');
      for (var item in widget.existingOrderData!) {
        debugPrint('Order item: $item');
        final vendorServicePriceItemId = item['vendorServicePriceItemId'];
        final quantity = item['quantity'];
        final amount = item['amount'];

        // Parse to int, handling both int and double from JSON
        final priceItemId = vendorServicePriceItemId is int
            ? vendorServicePriceItemId
            : (vendorServicePriceItemId as num?)?.toInt();
        final qty = quantity is int ? quantity : (quantity as num?)?.toInt();
        final amt = amount is double ? amount : (amount as num?)?.toDouble();

        debugPrint('Parsed: priceItemId=$priceItemId, qty=$qty, amt=$amt');

        if (priceItemId != null && qty != null) {
          _selectedQuantities[priceItemId] = qty;
          if (amt != null) {
            _negotiablePrices[priceItemId] = amt;
          }
        }
      }
      debugPrint('Selected quantities: $_selectedQuantities');
      debugPrint('Negotiable prices: $_negotiablePrices');
    } else {
      debugPrint('No existing order data to pre-populate');
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final startDate = widget.data?.$1;
      final imagesUrl = widget.data?.$3;
      ref.read(_isNowProvider.notifier).state = startDate == null;
      ref.read(_selectedDateStateProvider.notifier).state = startDate;
      ref.read(postRequestPageProvider.notifier).addImages(imagesUrl);

      if (startDate != null) {
        final startTime = TimeOfDay.fromDateTime(startDate);
        ref.read(_selectedTimeStateProvider.notifier).state = startTime;
      }
    });
  }

  Future<void> _loadCurrentAddress() async {
    try {
      final position = await Geolocator.getCurrentPosition();
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty && mounted) {
        final place = placemarks.first;
        final parts = [
          if (place.street != null && place.street!.isNotEmpty) place.street,
          if (place.subLocality != null && place.subLocality!.isNotEmpty)
            place.subLocality,
          if (place.locality != null && place.locality!.isNotEmpty)
            place.locality,
        ];
        final address = parts.join(', ');
        setState(() {
          _addressController.text = address;
          _selectedAddress = address;
        });
      }
    } catch (e) {
      debugPrint('Error loading current address: $e');
    }
  }

  void _showAddressBottomSheet() async {
    String? tempAddress = _selectedAddress;

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0.r),
        ),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.0.sp),
              decoration: BoxDecoration(
                color: epicBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.0.r),
              ),
              child: Icon(Icons.location_on, color: epicBlue, size: 20.0.sp),
            ),
            12.0.horizontalSpace,
            Text(
              'Location',
              style: TextStyle(
                fontSize: 18.0.spMin,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter the address for this request',
              style: TextStyle(
                fontSize: 13.0.spMin,
                color: Colors.grey.shade600,
              ),
            ),
            12.0.verticalSpace,
            TextField(
              autofocus: true,
              maxLines: 3,
              controller: TextEditingController(text: tempAddress),
              textCapitalization: TextCapitalization.words,
              style: TextStyle(fontSize: 14.0.spMin),
              decoration: InputDecoration(
                hintText: 'e.g., 15 Allen Avenue, Ikeja, Lagos',
                hintStyle: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 14.0.spMin,
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0.r),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0.r),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0.r),
                  borderSide: BorderSide(color: epicBlue, width: 2),
                ),
                contentPadding: EdgeInsets.all(14.0.sp),
              ),
              onChanged: (value) => tempAddress = value,
            ),
            if (_selectedAddress != null) ...[
              12.0.verticalSpace,
              TextButton.icon(
                onPressed: () => Navigator.pop(context, ''),
                icon: Icon(Icons.my_location, size: 18.0.sp),
                label: Text('Use current location instead'),
                style: TextButton.styleFrom(
                  foregroundColor: epicBlue,
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.grey.shade700,
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, tempAddress),
            style: FilledButton.styleFrom(
              backgroundColor: epicBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0.r),
              ),
            ),
            child: Text('Save Location'),
          ),
        ],
      ),
    );

    if (result != null) {
      if (result.isEmpty) {
        setState(() {
          _addressController.clear();
          _selectedAddress = null;
        });
        _loadCurrentAddress();
      } else if (result.trim().isNotEmpty) {
        setState(() {
          _addressController.text = result.trim();
          _selectedAddress = result.trim();
        });
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _commentController.dispose();
    _addressController.dispose();
    _negotiablePriceFocusNode.dispose();
    for (var controller in _negotiablePriceControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    final bottomInset = View.of(context).viewInsets.bottom;
    final isKeyboardVisible = bottomInset > 0;

    // Detect when keyboard is hidden via back button
    if (_isKeyboardVisible &&
        !isKeyboardVisible &&
        _expandedNegotiableItemId != null) {
      // Validate before closing
      final controller = _negotiablePriceControllers[_expandedNegotiableItemId];
      final item = widget.vendorPricing?.priceItems
          .firstWhere((item) => item.id == _expandedNegotiableItemId);

      if (controller != null && item != null) {
        final isValid = _validateAndCloseNegotiableInput(
            item.id, item.amount, controller.text);

        if (isValid) {
          setState(() {
            _expandedNegotiableItemId = null;
          });
        } else {
          // Keep focus if invalid
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _negotiablePriceFocusNode.requestFocus();
          });
        }
      }
    }

    _isKeyboardVisible = isKeyboardVisible;
  }

  // Validate negotiable price input and return true if valid or empty
  bool _validateAndCloseNegotiableInput(
      int itemId, double itemAmount, String value) {
    final price = double.tryParse(value);

    if (value.isEmpty) {
      // Allow closing if empty
      setState(() {
        _negotiablePriceErrors.remove(itemId);
      });
      return true;
    }

    if (price == null) {
      setState(() {
        _negotiablePriceErrors[itemId] = 'Invalid price';
      });
      return false;
    }

    if (price < 1000) {
      setState(() {
        _negotiablePriceErrors[itemId] = 'Minimum price is ₦1,000';
        _negotiablePrices.remove(itemId);
      });
      return false;
    }

    if (price >= itemAmount) {
      setState(() {
        _negotiablePriceErrors[itemId] =
            'Must be less than ₦${itemAmount.toStringAsFixed(0)}';
        _negotiablePrices.remove(itemId);
      });
      return false;
    }

    // Valid price
    setState(() {
      _negotiablePriceErrors.remove(itemId);
    });
    return true;
  }

  Future<void> _onPickDate(WidgetRef ref) async {
    final datetime = ref.read(_selectedDateStateProvider);

    final result = await showModalBottomSheet<DateTime?>(
      context: ref.context,
      isScrollControlled: true,
      barrierColor: Colors.transparent,
      builder: (_) => _DatePickerSheetContent(datetime),
    );
    if (result == null || !ref.context.mounted) return;

    ref.read(_selectedDateStateProvider.notifier).state = result;
  }

  Future<void> _onPickTime(WidgetRef ref) async {
    final time = ref.read(_selectedTimeStateProvider);

    final result = await showModalBottomSheet<TimeOfDay?>(
      context: ref.context,
      isScrollControlled: true,
      builder: (_) => _TimePickerSheetContent(time ?? TimeOfDay.now()),
    );
    if (result == null || !ref.context.mounted) return;

    ref.read(_selectedTimeStateProvider.notifier).state = result;
  }

  Future<void> _onContinue(WidgetRef ref) async {
    String? comment;
    final text = _commentController.text.trim();
    if (text.isNotEmpty) comment = text;

    final selectedDatetime = ref.read(_selectedDateStateProvider);
    final time = ref.read(_selectedTimeStateProvider);

    final datetime = selectedDatetime?.copyWith(
      hour: time?.hour,
      minute: time?.minute,
    );

    final state = ref.read(postRequestPageProvider);

    // Get selected location address if user changed it, otherwise null (will use current location)
    final selectedAddress = ref.read(selectedLocationAddressProvider);

    // Build price items list from selected quantities with negotiable prices
    // Only include price items when negotiating or creating new order (not when editing order)
    // widget.data == null means creating new order, not editing
    List<Map<String, dynamic>>? priceItems;
    if (_selectedQuantities.isNotEmpty &&
        (widget.isNegotiationMode || widget.data == null)) {
      priceItems = _selectedQuantities.entries.map((e) {
        // Get the existing order item data
        final existingItem = widget.existingOrderData?.firstWhere(
          (item) => item['vendorServicePriceItemId'] == e.key,
          orElse: () => {},
        );

        // Get default amount from vendor pricing if no negotiated price
        double? defaultAmount;
        if (!_negotiablePrices.containsKey(e.key) &&
            widget.vendorPricing != null) {
          final priceItem = widget.vendorPricing!.priceItems
              .firstWhere((item) => item.id == e.key);
          defaultAmount = priceItem.amount;
        }

        return {
          // Include existing id if updating
          if (existingItem != null && existingItem.containsKey('id'))
            'Id': existingItem['id'],
          'VendorServicePriceItemId': e.key,
          'Quantity': e.value,
          // Use negotiated price, or default amount from vendor pricing
          'NegotiableAmount': _negotiablePrices[e.key] ?? defaultAmount,
        };
      }).toList();
    }

    widget.onConfirmOrder(datetime, comment, state.filePaths.toList(),
        selectedAddress, priceItems, null, widget.isNegotiationMode ? _requireMaterialCost : null);
  }

  void _showAttachmentOptions(BuildContext context, dynamic notifier) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0.r)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 24.0.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Add Attachment',
              style: TextStyle(
                fontSize: 18.0.spMin,
                fontWeight: FontWeight.w600,
              ),
            ),
            24.0.verticalSpace,
            _buildOptionTile(
              context: context,
              icon: Icons.camera_alt_outlined,
              title: 'Take a Photo',
              subtitle: 'Open camera',
              onTap: () {
                Navigator.pop(context);
                notifier.takePicture().ignore();
              },
            ),
            12.0.verticalSpace,
            _buildOptionTile(
              context: context,
              icon: Icons.image_outlined,
              title: 'Choose from Gallery',
              subtitle: 'Select existing photos',
              onTap: () {
                Navigator.pop(context);
                notifier.openFilePicker();
              },
            ),
            24.0.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0.r),
      child: Container(
        padding: EdgeInsets.all(16.0.sp),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12.0.r),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.0.sp),
              decoration: BoxDecoration(
                color: epicBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10.0.r),
              ),
              child: Icon(icon, size: 24.0.sp, color: epicBlue),
            ),
            16.0.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.0.spMin,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  4.0.verticalSpace,
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13.0.spMin,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16.0.sp,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton({
    required String text,
    required bool isActive,
    required VoidCallback onPressed,
  }) {
    return MaterialButton(
      onPressed: onPressed,
      padding: EdgeInsets.symmetric(
        horizontal: 20.0.w,
        vertical: 10.0.h,
      ),
      elevation: 0,
      highlightElevation: 0,
      color: isActive ? Colors.white : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0.r),
        side: isActive
            ? BorderSide(
                color: epicBlue,
                width: 1.7.w,
              )
            : BorderSide(
                color: Colors.grey.shade300,
                width: 1.4.w,
              ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isActive ? epicBlue : Colors.grey,
          fontSize: 14.0.spMin,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNow = ref.watch(_isNowProvider);
    final selectedDate = ref.watch(_selectedDateStateProvider);
    final selectedTime = ref.watch(_selectedTimeStateProvider);

    final state = ref.watch(postRequestPageProvider);
    final notifier = ref.read(postRequestPageProvider.notifier);

    return BottomSheetLayout(
      constraints: const BoxConstraints(),
      title: widget.isNegotiationMode
          ? 'Negotiate Price'
          : (widget.data == null
              ? 'When do you need this service?'
              : 'Edit Order'),
      titleStyle: Theme.of(context).textTheme.titleSmall,
      titlePadding: EdgeInsets.only(top: 0.0.h),
      contentPadding: EdgeInsets.symmetric(horizontal: 18.0.w),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Hide schedule section in negotiation mode
          if (!widget.isNegotiationMode) ...[
            Row(
              spacing: 12.0.w,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                _buildTabButton(
                  text: 'Now',
                  isActive: isNow,
                  onPressed: () =>
                      ref.read(_isNowProvider.notifier).state = true,
                ),
                _buildTabButton(
                  text: 'Schedule for later',
                  isActive: !isNow,
                  onPressed: () =>
                      ref.read(_isNowProvider.notifier).state = false,
                ),
              ],
            ),
            16.0.verticalSpace,
          ],

          // Hide comment and attachment fields in negotiation mode
          if (!widget.isNegotiationMode) ...[
            CustomTextFormField(
              label: Work4MeText.additionalComments,
              hintText: Work4MeText.additionalComments,
              radius: 12.0.r,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              controller: _commentController,
            ),
            10.0.verticalSpace,
            InkWell(
              onTap: () => _showAttachmentOptions(context, notifier),
              borderRadius: BorderRadius.circular(12.0.r),
              child: Container(
                padding:
                    EdgeInsets.symmetric(vertical: 12.0.h, horizontal: 14.0.w),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12.0.r),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.0.sp),
                      decoration: BoxDecoration(
                        color: epicBlue.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.attach_file,
                        size: 20.0.sp,
                        color: epicBlue,
                      ),
                    ),
                    12.0.horizontalSpace,
                    Expanded(
                      child: Text(
                        state.filePaths.isEmpty
                            ? 'Attach images (Optional)'
                            : '${state.filePaths.length} image${state.filePaths.length > 1 ? 's' : ''} attached',
                        style: TextStyle(
                          fontSize: 14.0.spMin,
                          fontWeight: FontWeight.w500,
                          color: state.filePaths.isEmpty
                              ? Colors.grey.shade600
                              : Colors.black87,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 14.0.sp,
                      color: Colors.grey.shade400,
                    ),
                  ],
                ),
              ),
            ),
            10.0.verticalSpace,
            ...state.filePaths.map((path) {
              return FileDetailsContainer(
                image: path,
                onRemoveImage: (img) => notifier.removeImage(img),
              );
            }),
          ],

          // Price Items Selection (for Fixed Pricing)
          // Only show when negotiating or creating new order, not when editing
          // widget.data == null means creating new order, not editing
          if (widget.vendorPricing?.isFixed == true &&
              (widget.isNegotiationMode || widget.data == null)) ...[
            16.0.verticalSpace,
            // Only show "Select Services" label for non-vendors (customers)
            if (!(widget.isNegotiationMode && widget.isVendor)) ...[
              Text(
                'Select Services',
                style: TextStyle(
                  fontSize: 15.0.spMin,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF111827),
                ),
              ),
              8.0.verticalSpace,
            ],
            ...widget.vendorPricing!.priceItems
                .where((item) {
                  // Only show active items
                  if (!item.isActive) return false;
                  // For vendors in negotiation mode, only show selected items (quantity > 0)
                  if (widget.isNegotiationMode && widget.isVendor) {
                    return (_selectedQuantities[item.id] ?? 0) > 0;
                  }
                  return true;
                })
                .map((item) {
              final quantity = _selectedQuantities[item.id] ?? 0;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (quantity > 0) {
                      // If already selected, unselect (set to 0)
                      // Don't allow removing the last item when negotiating
                      if (widget.isNegotiationMode &&
                          _selectedQuantities.length == 1) {
                        return; // Can't remove last item
                      }
                      _selectedQuantities.remove(item.id);
                    } else {
                      // If not selected, select with quantity 1
                      _selectedQuantities[item.id] = 1;
                    }
                  });
                },
                child: Container(
                  margin: EdgeInsets.only(bottom: 8.0.h),
                  padding: EdgeInsets.all(12.0.w),
                  decoration: BoxDecoration(
                    color: quantity > 0
                        ? epicBlue.withOpacity(0.05)
                        : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12.0.r),
                    border: Border.all(
                      color: quantity > 0 ? epicBlue : Colors.grey.shade300,
                      width: quantity > 0 ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      item.name,
                                      style: TextStyle(
                                        fontSize: 14.0.spMin,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    if (item.isNegotiable) ...[
                                      6.0.horizontalSpace,
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 8.w,
                                          vertical: 3.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: epicBlue.withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(4.r),
                                          border: Border.all(
                                            color: epicBlue.withOpacity(0.4),
                                            width: 1,
                                          ),
                                        ),
                                        child: Text(
                                          'Negotiable',
                                          style: TextStyle(
                                            fontSize: 10.sp,
                                            fontWeight: FontWeight.w600,
                                            color: epicBlue,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                4.0.verticalSpace,
                                // Show negotiable price if entered, otherwise show original price
                                _negotiablePrices.containsKey(item.id)
                                    ? Row(
                                        children: [
                                          Text(
                                            '₦${item.amount.toStringAsFixed(0)}',
                                            style: TextStyle(
                                              fontSize: 13.0.spMin,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.grey.shade500,
                                              decoration:
                                                  TextDecoration.lineThrough,
                                            ),
                                          ),
                                          8.0.horizontalSpace,
                                          Text(
                                            '₦${_negotiablePrices[item.id]!.toStringAsFixed(0)}',
                                            style: TextStyle(
                                              fontSize: 15.0.spMin,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF10B981),
                                            ),
                                          ),
                                        ],
                                      )
                                    : Text(
                                        '₦${item.amount.toStringAsFixed(0)}',
                                        style: TextStyle(
                                          fontSize: 15.0.spMin,
                                          fontWeight: FontWeight.w700,
                                          color: epicBlue,
                                        ),
                                      ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                onPressed: quantity > 0
                                    ? () {
                                        setState(() {
                                          if (quantity == 1) {
                                            // Don't allow removing the last item when negotiating
                                            if (widget.isNegotiationMode &&
                                                _selectedQuantities.length ==
                                                    1) {
                                              return; // Can't remove last item
                                            }
                                            _selectedQuantities.remove(item.id);
                                          } else {
                                            _selectedQuantities[item.id] =
                                                quantity - 1;
                                          }
                                        });
                                      }
                                    : null,
                                icon: Icon(
                                  Icons.remove_circle_outline,
                                  color: quantity > 0
                                      ? epicBlue
                                      : Colors.grey.shade400,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                              Container(
                                constraints: BoxConstraints(minWidth: 32.w),
                                alignment: Alignment.center,
                                child: Text(
                                  quantity.toString(),
                                  style: TextStyle(
                                    fontSize: 16.0.spMin,
                                    fontWeight: FontWeight.w700,
                                    color: quantity > 0
                                        ? epicBlue
                                        : Colors.grey.shade600,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: (widget.isNegotiationMode && widget.isVendor)
                                    ? null // Vendors cannot increase quantity during negotiation
                                    : () {
                                        setState(() {
                                          _selectedQuantities[item.id] = quantity + 1;
                                        });
                                      },
                                icon: Icon(
                                  Icons.add_circle_outline,
                                  color: (widget.isNegotiationMode && widget.isVendor)
                                      ? Colors.grey.shade400
                                      : epicBlue,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ),
                        ],
                      ),
                      // Negotiable price input (only if item is negotiable and selected)
                      if (item.isNegotiable && quantity > 0) ...[
                        12.0.verticalSpace,
                        GestureDetector(
                          onTap: _expandedNegotiableItemId == item.id
                              ? null
                              : () {
                                  setState(() {
                                    _expandedNegotiableItemId = item.id;
                                  });
                                },
                          child: Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: epicBlue.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                color: epicBlue.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      _expandedNegotiableItemId == item.id
                                          ? Icons.edit_note
                                          : Icons.add_circle_outline,
                                      size: 18.sp,
                                      color: epicBlue,
                                    ),
                                    8.0.horizontalSpace,
                                    Expanded(
                                      child: Text(
                                        _expandedNegotiableItemId == item.id
                                            ? 'Propose your price'
                                            : 'Tap to propose your price',
                                        style: TextStyle(
                                          fontSize: 12.5.spMin,
                                          fontWeight: FontWeight.w600,
                                          color: epicBlue,
                                        ),
                                      ),
                                    ),
                                    if (_expandedNegotiableItemId == item.id)
                                      IconButton(
                                        onPressed: () {
                                          final controller =
                                              _negotiablePriceControllers[
                                                  item.id];
                                          if (controller != null &&
                                              _validateAndCloseNegotiableInput(
                                                  item.id,
                                                  item.amount,
                                                  controller.text)) {
                                            FocusScope.of(context).unfocus();
                                            setState(() {
                                              _expandedNegotiableItemId = null;
                                            });
                                          }
                                        },
                                        icon: Icon(
                                          Icons.check_circle,
                                          color: const Color(0xFF10B981),
                                          size: 22.sp,
                                        ),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        tooltip: 'Done',
                                      ),
                                  ],
                                ),
                                if (_expandedNegotiableItemId == item.id) ...[
                                  8.0.verticalSpace,
                                  TextField(
                                    controller:
                                        _negotiablePriceControllers.putIfAbsent(
                                      item.id,
                                      () => TextEditingController(),
                                    ),
                                    focusNode: _negotiablePriceFocusNode,
                                    autofocus: true,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true),
                                    textInputAction: TextInputAction.done,
                                    style: TextStyle(
                                      fontSize: 14.spMin,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    onSubmitted: (value) {
                                      if (_validateAndCloseNegotiableInput(
                                          item.id, item.amount, value)) {
                                        FocusScope.of(context).unfocus();
                                        setState(() {
                                          _expandedNegotiableItemId = null;
                                        });
                                      }
                                    },
                                    onEditingComplete: () {
                                      final controller =
                                          _negotiablePriceControllers[item.id];
                                      if (controller != null &&
                                          _validateAndCloseNegotiableInput(
                                              item.id,
                                              item.amount,
                                              controller.text)) {
                                        FocusScope.of(context).unfocus();
                                        setState(() {
                                          _expandedNegotiableItemId = null;
                                        });
                                      }
                                    },
                                    onTapOutside: (event) {
                                      final controller =
                                          _negotiablePriceControllers[item.id];
                                      if (controller != null) {
                                        final isValid =
                                            _validateAndCloseNegotiableInput(
                                                item.id,
                                                item.amount,
                                                controller.text);

                                        if (isValid) {
                                          FocusScope.of(context).unfocus();
                                          setState(() {
                                            _expandedNegotiableItemId = null;
                                          });
                                        } else {
                                          // Keep focus if invalid
                                          _negotiablePriceFocusNode
                                              .requestFocus();
                                        }
                                      }
                                    },
                                    decoration: InputDecoration(
                                      hintText: 'Enter your price',
                                      hintStyle: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 13.spMin,
                                      ),
                                      prefixText: '₦ ',
                                      prefixStyle: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                      ),
                                      errorText:
                                          _negotiablePriceErrors[item.id],
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(8.r),
                                        borderSide: BorderSide(
                                            color: Colors.grey.shade300),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(8.r),
                                        borderSide: BorderSide(
                                            color: Colors.grey.shade300),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(8.r),
                                        borderSide: BorderSide(
                                            color: epicBlue, width: 1.5),
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(8.r),
                                        borderSide: const BorderSide(
                                            color: Colors.red, width: 1.5),
                                      ),
                                      focusedErrorBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(8.r),
                                        borderSide: const BorderSide(
                                            color: Colors.red, width: 1.5),
                                      ),
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                        vertical: 12.h,
                                      ),
                                    ),
                                    onChanged: (value) {
                                      final price = double.tryParse(value);
                                      setState(() {
                                        if (value.isEmpty) {
                                          _negotiablePrices.remove(item.id);
                                        } else if (price != null &&
                                            price >= 1000 &&
                                            price < item.amount) {
                                          _negotiablePrices[item.id] = price;
                                        }
                                      });
                                    },
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ],

          
          // Material Cost Checkbox (for negotiation mode - vendor only)
          if (widget.isNegotiationMode && widget.isVendor && widget.serviceMayRequireMaterialCost) ...[
            16.0.verticalSpace,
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
          
          ///
          if (!widget.isNegotiationMode) ...[
            CustomAnimatedSwitcher(
              value: !isNow,
              child: Padding(
                padding: EdgeInsets.only(top: 10.0.h),
                child: Row(
                  spacing: 10.0.w,
                  children: <Widget>[
                    Expanded(
                      child: CustomButton(
                        prefixIcon: Icon(
                          Icons.calendar_month,
                          color: textFieldBorderColor,
                        ),
                        hintText: 'Choose date',
                        text: selectedDate?.toStr(),
                        onPressed: () => _onPickDate(ref),
                      ),
                    ),
                    Expanded(
                      child: CustomButton(
                        prefixIcon: Icon(
                          Icons.access_time,
                          color: textFieldBorderColor,
                        ),
                        hintText: 'Choose time',
                        text: selectedTime == null
                            ? null
                            : DateTime.now()
                                .copyWith(
                                    hour: selectedTime.hour,
                                    minute: selectedTime.minute)
                                .fmtOnlyTime,
                        onPressed: () => _onPickTime(ref),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            16.0.verticalSpace,
          ],
          if (widget.isNegotiationMode) 16.0.verticalSpace,
          CustomFilledButton(
            text: widget.isNegotiationMode
                ? 'Submit Counter Offer'
                : (widget.isEditingExistingOrder
                    ? 'Update'
                    : Work4MeText.continueStr),
            isDisabled: !widget.isNegotiationMode &&
                !isNow &&
                (selectedDate == null || selectedTime == null),
            onPressed: () => _onContinue(ref),
          )
        ],
      ),
    );
  }
}

class SuccessfulBottomSheet extends ConsumerWidget {
  const SuccessfulBottomSheet({
    super.key,
    this.subtitle,
    required this.title,
    required this.actionButtonText,
    this.showBackButton = false,
    this.image,
    this.imageWidget,
    this.titleStyle,
    this.subtitleWidget,
  });

  final String title;
  final String? subtitle;
  final String actionButtonText;
  final String? image;
  final bool showBackButton;
  final Widget? imageWidget;
  final Widget? subtitleWidget;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopScope(
      canPop: false,
      child: BottomSheetLayout(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            (imageWidget ?? Image.asset(image ?? ImageAssetNames.successful))
                .animate(delay: 300.ms)
                .fadeIn(duration: 600.ms)
                .scale(duration: 600.ms, curve: Curves.easeOutBack),
            Text(
              title,
              textAlign: TextAlign.center,
              style: titleStyle ??
                  TextStyle(
                    color: const Color(0XFF1F1F1F),
                    fontSize: 24.spMin,
                    fontWeight: FontWeight.bold,
                    fontFamily: Work4MeAssetsPath.work4MeFont,
                  ),
            )
                .animate(delay: 300.ms)
                .slideY(begin: 0.3, duration: 500.ms)
                .fadeIn(duration: 500.ms),
            if (subtitleWidget != null || subtitle != null) ...[
              6.0.verticalSpace,
              (subtitleWidget ??
                      Text(
                        subtitle!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16.0.spMin,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF504D52),
                        ),
                      ))
                  .animate(delay: 300.ms)
                  .slideY(begin: 0.3, duration: 500.ms)
                  .fadeIn(duration: 500.ms)
            ],
            24.0.verticalSpace,
            CustomFilledButton(
              text: actionButtonText,
              onPressed: () => pop(context, 0),
            ),
            16.0.verticalSpace,
            if (showBackButton)
              OutlinedButton(
                onPressed: () => pop(context, 1),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12.0.h),
                  foregroundColor: epicBlue,
                  side: BorderSide(color: epicBlue, width: 1.4.w),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0.r),
                  ),
                ),
                child: const Center(child: Text('Back to home')),
              ),
          ],
        ),
      ),
    );
  }
}

enum AttachMode {
  camera('Take a picture'),
  gallery('Upload form gallery');

  final String text;

  const AttachMode(this.text);

  bool get isCamera => this == camera;

  bool get isGalley => this == gallery;
}

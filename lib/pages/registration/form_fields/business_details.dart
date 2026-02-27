import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/text_fields.dart';
import '../../../../constants/text_constants.dart';
import '../../../../utils/validators.dart';
import '../../../components/app_buttons.dart';
import '../../../components/text_field_with_improve_with_ai.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/animation.dart';
import '../../../../utils/providers.dart';
import '../../../data/enums.dart';
import '../../../data/models/service.dart';
import '../../vendor_profile/components/media_picker.dart';
import '../../vendor_profile/components/media_picker/provider.dart';
import '../components/pricing_section.dart';
import '../components/services_bottom_sheet.dart';
import '../providers/base.dart';
import '../providers/vendor.dart';

class FormFieldsPage extends ConsumerWidget {
  const FormFieldsPage({super.key, this.isFinalStep = false});

  final bool isFinalStep;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(vendorRegistrationProvider);
    final vendorNotifier = ref.read(vendorRegistrationProvider.notifier);
    final notifier = ref.read(registrationPageProvider.notifier);
    final statesAsync = ref.watch(statesFutureProvider);

    // Require each service to have minimum 3 photos individually
    const minPhotosPerService = 3;

    // Check if any service with an ID selected doesn't have enough photos
    // We need to check the actual mediaPickerStateProvider for each service
    bool hasInvalidService = false;
    for (var service in state.services) {
      if (service.id != null) {
        final pickerId = 'service-${service.uid}';
        final mediaState = ref.watch(mediaPickerStateProvider(pickerId));
        if (mediaState.filePaths.length < minPhotosPerService) {
          hasInvalidService = true;
          break;
        }
      }
    }

    final disableActionButton = state.businessName.isEmpty ||
        state.services.toList().any((s) => s.name == null) ||
        state.businessAddress.isEmpty ||
        state.city == null ||
        state.state == null ||
        hasInvalidService;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: 16.0.w,
          vertical: 24.0.h,
        ),
        children: <Widget>[
          // Header with instructions
          Text(
            'Business Information',
            style: TextStyle(
              fontSize: 24.0.spMin,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1A1A1A),
            ),
          ),
          8.0.verticalSpace,
          Text(
            'Tell us about your business so customers can find and book your services',
            style: TextStyle(
              fontSize: 14.0.spMin,
              color: Colors.grey[600],
              height: 1.4,
            ),
          ),
          24.0.verticalSpace,

          // Business Details Section
          _buildSectionHeader(
            icon: Icons.store,
            title: 'Business Details',
            subtitle: 'Basic information about your business',
          ),
          16.0.verticalSpace,
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                CustomTextFormField(
                  labelIcon: Icons.business,
                  label: Work4MeText.businessName,
                  hintText: Work4MeText.businessNameHintText,
                  initialValue: state.businessName,
                  onChanged: vendorNotifier.onBusinessNameChanged,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 100,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your business name';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          24.0.verticalSpace,

          // Location Section
          _buildSectionHeader(
            icon: Icons.location_on,
            title: 'Business Location',
            subtitle: 'Where customers can find you',
          ),
          16.0.verticalSpace,
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                ChevronButton(
                  labelIcon: Icons.map,
                  label: Work4MeText.state,
                  hintText: Work4MeText.stateHintText,
                  text: state.state,
                  validator: Validator.validateName,
                  leading: statesAsync.when(
                    data: (_) => null,
                    loading: () => SizedBox.square(
                      dimension: 20.0.w,
                      child: Padding(
                        padding: EdgeInsets.only(left: 2.0.w),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.0.w,
                          color: epicBlue,
                        ),
                      ),
                    ),
                    error: (_, __) => null,
                  ),
                  onPressed: () => vendorNotifier.onTapState(context),
                ),
                ChevronButton(
                  labelIcon: Icons.location_city,
                  label: Work4MeText.city,
                  hintText: Work4MeText.cityHintText,
                  text: state.city,
                  validator: Validator.validateName,
                  onPressed: state.state == null
                      ? null
                      : () => vendorNotifier.onTapLocalGovernment(context),
                  leading: ref.watch(localGovernmentsFutureProvider).when(
                        data: (_) => null,
                        loading: () => SizedBox.square(
                          dimension: 20.0.w,
                          child: Padding(
                            padding: EdgeInsets.only(left: 2.0.w),
                            child: CircularProgressIndicator(
                              strokeWidth: 2.0.w,
                              color: epicBlue,
                            ),
                          ),
                        ),
                        error: (_, __) => null,
                      ),
                ),
                CustomTextFormField(
                  labelIcon: Icons.place,
                  label: Work4MeText.businessAddress,
                  hintText: Work4MeText.businessAddressHintText,
                  initialValue: state.businessAddress,
                  onChanged: vendorNotifier.onAddressChanged,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.done,
                  textCapitalization: TextCapitalization.sentences,
                  autofillHints: const [AutofillHints.addressCityAndState],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your business address';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          24.0.verticalSpace,

          // Services Section
          _buildSectionHeader(
            icon: Icons.work,
            title: 'Your Services',
            subtitle:
                'Add up to 2 services you offer (minimum 3 photos per service)',
          ),
          16.0.verticalSpace,

          // Services list - each service is rendered as a separate card for clarity
          ...state.services.asMap().entries.map((entry) {
            // Use a stable key per service so Flutter doesn't reuse stateful
            // widgets across list changes which can cause pickerId mixups.
            final stableId = entry.value.uid;
            return Padding(
              padding: EdgeInsets.only(bottom: 16.0.h),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: epicBlue.withOpacity(0.2),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(16.w),
                child: ServicePicker(
                  key: ValueKey(stableId),
                  count: entry.key + 1,
                  service: entry.value,
                  onServiceSelected: (id, name, needsPhysicalInspection) =>
                      vendorNotifier.updateService(
                    index: entry.key,
                    id: id,
                    name: name,
                    needsPhysicalInspection: needsPhysicalInspection,
                  ),
                  onDescriptionChanged: (value) => vendorNotifier.updateService(
                      index: entry.key, description: value),
                  onRemoveField: state.services.length == 1
                      ? null
                      : () => vendorNotifier.removeService(entry.key),
                  onMediaChanged: (images) => vendorNotifier.updateService(
                      index: entry.key, images: images),
                  onPricingChanged: ({
                    VendorServicePricingType? pricingType,
                    double? startingPrice,
                    List<String>? priceItemNames,
                    List<double>? priceItemAmounts,
                    List<bool>? priceItemIsNegotiables,
                  }) {
                    vendorNotifier.updateService(
                      index: entry.key,
                      pricingType: pricingType,
                      startingPrice: startingPrice,
                      priceItemNames: priceItemNames,
                      priceItemAmounts: priceItemAmounts,
                      priceItemIsNegotiables: priceItemIsNegotiables,
                    );
                  },
                ),
              ),
            );
          }).toList(),
          if (state.services.length < 2)
            Container(
              decoration: BoxDecoration(
                color: epicBlue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: epicBlue.withOpacity(0.3),
                  width: 1.5,
                  style: BorderStyle.solid,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: vendorNotifier.addService,
                  borderRadius: BorderRadius.circular(12.r),
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_circle_outline,
                            color: epicBlue, size: 24.r),
                        12.0.horizontalSpace,
                        Text(
                          'Add another service (optional)',
                          style: TextStyle(
                            color: epicBlue,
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
          16.0.verticalSpace,
          // Show validation hints for services that need more photos
          ...state.services.asMap().entries.map((entry) {
            final service = entry.value;
            if (service.id == null) return const SizedBox.shrink();

            final pickerId = 'service-${service.uid}';
            final mediaState = ref.watch(mediaPickerStateProvider(pickerId));
            final currentCount = mediaState.filePaths.length;

            if (currentCount >= minPhotosPerService)
              return const SizedBox.shrink();

            final serviceNum = entry.key + 1;
            final serviceName = service.name ?? 'Service $serviceNum';

            return Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: Colors.orange.shade300,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.orange.shade700,
                      size: 20.r,
                    ),
                    12.0.horizontalSpace,
                    Expanded(
                      child: Text(
                        '$serviceName needs at least $minPhotosPerService photos (${currentCount}/$minPhotosPerService)',
                        style: TextStyle(
                          color: Colors.orange.shade900,
                          fontSize: 13.0.spMin,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
          24.0.verticalSpace,
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 16.0.h),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                spreadRadius: 0,
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: FilledButton(
            onPressed: disableActionButton
                ? null
                : () {
                    if (isFinalStep) {
                      vendorNotifier.createVendorRegister(context);
                    } else {
                      notifier.moveToNext();
                    }
                  },
            style: FilledButton.styleFrom(
              backgroundColor: epicBlue,
              disabledBackgroundColor: Colors.grey[300],
              padding: EdgeInsets.symmetric(vertical: 16.0.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              elevation: 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isFinalStep ? 'Finish' : 'Continue',
                  style: TextStyle(
                    fontSize: 16.0.spMin,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
                icon,
                color: epicBlue,
                size: 20.r,
              ),
            ),
            12.0.horizontalSpace,
            Text(
              title,
              style: TextStyle(
                fontSize: 18.0.spMin,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1A1A1A),
              ),
            ),
          ],
        ),
        8.0.verticalSpace,
        Padding(
          padding: EdgeInsets.only(left: 44.w),
          child: Text(
            subtitle,
            style: TextStyle(
              fontSize: 13.0.spMin,
              color: Colors.grey[600],
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}

class ServicePicker extends StatefulWidget {
  const ServicePicker({
    super.key,
    this.service,
    this.onRemoveField,
    required this.count,
    required this.onDescriptionChanged,
    required this.onServiceSelected,
    this.onMediaChanged,
    required this.onPricingChanged,
  });

  final int count;
  final SelectedService? service;
  final ValueChanged<Set<String>>? onMediaChanged;
  final VoidCallback? onRemoveField;
  final ValueChanged<String> onDescriptionChanged;
  final Function(int id, String name, bool? needsPhysicalInspection)
      onServiceSelected;
  final Function({
    VendorServicePricingType? pricingType,
    double? startingPrice,
    List<String>? priceItemNames,
    List<double>? priceItemAmounts,
    List<bool>? priceItemIsNegotiables,
  }) onPricingChanged;

  @override
  State<ServicePicker> createState() => _ServicePickerState();
}

class _ServicePickerState extends State<ServicePicker> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.text = widget.service?.description?.trim() ?? '';
  }

  @override
  void didUpdateWidget(covariant ServicePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    final description = widget.service?.description;
    if (oldWidget.service?.description != description) {
      _controller.text = description ?? '';
    }
  }

  Future<void> _onTapServiceType(BuildContext context) async {
    final result = await showModalBottomSheet<Service?>(
      context: context,
      elevation: 0,
      useSafeArea: true,
      enableDrag: false,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => ServicesBottomSheet(widget.service?.name),
    );

    if (!context.mounted || result is! Service) return;
    widget.onServiceSelected(
        result.id, result.name, result.needsPhysicalInspection);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Row(
              children: [
                Container(
                  width: 32.w,
                  height: 32.h,
                  decoration: BoxDecoration(
                    color: epicBlue,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${widget.count}',
                    style: TextStyle(
                      fontSize: 16.0.spMin,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                12.0.horizontalSpace,
                Text(
                  'Service ${widget.count}',
                  style: TextStyle(
                    fontSize: 18.0.spMin,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
            if (widget.onRemoveField != null)
              IconButton(
                onPressed: widget.onRemoveField,
                icon: Icon(
                  Icons.delete_outline,
                  color: Colors.red.shade400,
                  size: 22.r,
                ),
                tooltip: 'Remove service',
              ),
          ],
        ),
        16.0.verticalSpace,

        // Step 1: Service Type
        _buildStepLabel('Step 1', 'Choose your service type'),
        8.0.verticalSpace,
        ChevronButton(
          text: widget.service?.name,
          labelIcon: Icons.construction_sharp,
          label: Work4MeText.serviceCategory,
          hintText: Work4MeText.serviceCategoryHintText,
          validator: Validator.validateName,
          onPressed: () => _onTapServiceType(context),
        ),
        16.0.verticalSpace,

        // Step 2: Description
        _buildStepLabel('Step 2', 'Describe what you offer'),
        8.0.verticalSpace,
        TextFieldWithImproveWithAi(
          type: ImproveType.vendorProfile,
          labelIcon: Icons.text_snippet,
          label: 'Description',
          hintText: 'Describe you service to attract customers...',
          onChanged: widget.onDescriptionChanged,
          controller: _controller,
          maxLines: 3,
          minLines: 2,
          maxLength: 300,
          alignLabelWithHint: true,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please describe your service';
            }
            if (value.trim().length < 20) {
              return 'Description must be at least 20 characters';
            }
            return null;
          },
        ),
        16.0.verticalSpace,

        // Step 3: Add Photos/Videos
        _buildStepLabel('Step 3', 'Show your work with photos or videos'),
        8.0.verticalSpace,
        Consumer(
          builder: (context, ref, child) {
            final pickerId = 'service-${widget.service?.uid ?? widget.count}';
            final mediaState = ref.watch(mediaPickerStateProvider(pickerId));
            final fileCount = mediaState.filePaths.length;
            final minPhotosPerService = 2;
            final hasError =
                widget.service?.id != null && fileCount < minPhotosPerService;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MediaPickerButton(
                  pickerId: pickerId,
                  onChanged: widget.onMediaChanged,
                  // Preserve previously-selected images so the picker shows them
                  // when the user returns to this screen.
                  initialImages: widget.service?.images ?? {},
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
                    decoration: BoxDecoration(
                      color:
                          hasError ? Colors.red.shade50 : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: hasError
                            ? Colors.red.shade300
                            : Colors.grey.shade300,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.add_photo_alternate_outlined,
                          size: 24.0.sp,
                          color: hasError ? Colors.red.shade700 : epicBlue,
                        ),
                        12.0.horizontalSpace,
                        Text(
                          fileCount == 0
                              ? 'Tap to add photos/videos'
                              : '$fileCount file(s) added',
                          style: TextStyle(
                            color: hasError ? Colors.red.shade700 : epicBlue,
                            fontWeight: FontWeight.w600,
                            fontSize: 15.0.spMin,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (hasError) ...[
                  8.0.verticalSpace,
                  Padding(
                    padding: EdgeInsets.only(left: 12.w),
                    child: Text(
                      'Please add at least $minPhotosPerService photos/videos',
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 12.0.spMin,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),

        // Pricing Section
        if (widget.service?.id != null)
          PricingSection(
            serviceId: widget.service!.id,
            pricingType: widget.service?.pricingType,
            startingPrice: widget.service?.startingPrice,
            priceItemNames: widget.service?.priceItemNames ?? [],
            priceItemAmounts: widget.service?.priceItemAmounts ?? [],
            priceItemIsNegotiables:
                widget.service?.priceItemIsNegotiables ?? [],
            needsPhysicalInspection: widget.service?.needsPhysicalInspection,
            onPricingTypeChanged: (type) {
              widget.onPricingChanged(
                pricingType: type,
                startingPrice: type == VendorServicePricingType.startingFrom
                    ? widget.service?.startingPrice
                    : null,
                priceItemNames: type == VendorServicePricingType.fixed
                    ? widget.service?.priceItemNames ?? []
                    : [],
                priceItemAmounts: type == VendorServicePricingType.fixed
                    ? widget.service?.priceItemAmounts ?? []
                    : [],
                priceItemIsNegotiables: type == VendorServicePricingType.fixed
                    ? widget.service?.priceItemIsNegotiables ?? []
                    : [],
              );
            },
            onStartingPriceChanged: (price) {
              widget.onPricingChanged(startingPrice: price);
            },
            onPriceItemsChanged: (names, amounts, isNegotiables) {
              widget.onPricingChanged(
                priceItemNames: names,
                priceItemAmounts: amounts,
                priceItemIsNegotiables: isNegotiables,
              );
            },
          ),
      ],
    );
  }

  Widget _buildStepLabel(String step, String description) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: epicBlue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4.r),
          ),
          child: Text(
            step,
            style: TextStyle(
              fontSize: 11.0.spMin,
              fontWeight: FontWeight.bold,
              color: epicBlue,
            ),
          ),
        ),
        8.0.horizontalSpace,
        Expanded(
          child: Text(
            description,
            style: TextStyle(
              fontSize: 13.0.spMin,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class SelectedService {
  SelectedService({
    required this.uid,
    this.id,
    this.name,
    this.description,
    this.images = const {},
    this.pricingType,
    this.startingPrice,
    this.priceItemNames = const [],
    this.priceItemAmounts = const [],
    this.priceItemIsNegotiables = const [],
    this.needsPhysicalInspection,
  });

  final String uid;
  final int? id;
  final String? name;
  final String? description;
  final Set<String> images;
  final VendorServicePricingType? pricingType;
  final double? startingPrice;
  final List<String> priceItemNames;
  final List<double> priceItemAmounts;
  final List<bool> priceItemIsNegotiables;
  final bool? needsPhysicalInspection;

  SelectedService copyWith({
    String? uid,
    int? id,
    String? name,
    String? description,
    Set<String>? images,
    VendorServicePricingType? pricingType,
    double? startingPrice,
    List<String>? priceItemNames,
    List<double>? priceItemAmounts,
    List<bool>? priceItemIsNegotiables,
    bool? needsPhysicalInspection,
  }) {
    return SelectedService(
      uid: uid ?? this.uid,
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      images: images ?? this.images,
      pricingType: pricingType ?? this.pricingType,
      startingPrice: startingPrice ?? this.startingPrice,
      priceItemNames: priceItemNames ?? this.priceItemNames,
      priceItemAmounts: priceItemAmounts ?? this.priceItemAmounts,
      priceItemIsNegotiables:
          priceItemIsNegotiables ?? this.priceItemIsNegotiables,
      needsPhysicalInspection:
          needsPhysicalInspection ?? this.needsPhysicalInspection,
    );
  }
}

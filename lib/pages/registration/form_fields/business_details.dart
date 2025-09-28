import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/text_fields.dart';
import '../../../../constants/text_constants.dart';
import '../../../../utils/validators.dart';
import '../../../components/app_buttons.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/animation.dart';
import '../../../data/models/service.dart';
import '../../../data/network/api_services/user.dart';
import '../../../utils/snack_bar.dart';
import '../../vendor_profile/components/media_picker.dart';
import '../components/services_bottom_sheet.dart';
import '../providers/base.dart';
import '../providers/vendor.dart';

class FormFieldsPage extends ConsumerWidget {
  const FormFieldsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(vendorRegistrationProvider);
    final vendorNotifier = ref.read(vendorRegistrationProvider.notifier);
    final notifier = ref.read(registrationPageProvider.notifier);

    final disableActionButton = state.businessName.isEmpty ||
        state.services.toList().any((s) => s.name == null) ||
        state.businessAddress.isEmpty ||
        state.city == null ||
        state.state == null;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: 16.0.w,
          vertical: 24.0.h,
        ),
        children: <Widget>[
          CustomTextFormField(
            labelIcon: Icons.business,
            label: Work4MeText.businessName,
            hintText: Work4MeText.businessNameHintText,
            initialValue: state.businessName,
            onChanged: vendorNotifier.onBusinessNameChanged,
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
          ),
          ChevronButton(
            labelIcon: Icons.map,
            label: Work4MeText.state,
            hintText: Work4MeText.stateHintText,
            text: state.state,
            validator: Validator.validateName,
            onPressed: () => vendorNotifier.onTapState(context),
          ),
          ChevronButton(
            labelIcon: Icons.location_city,
            label: Work4MeText.city,
            hintText: Work4MeText.cityHintText,
            text: state.city,
            validator: Validator.validateName,
            onPressed: () => vendorNotifier.onTapLocalGovernment(context),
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
          ),
          const Divider(),
          ...state.services.asMap().entries.map((entry) {
            return ServicePicker(
              count: entry.key + 1,
              service: entry.value,
              onServiceSelected: (id, name) => vendorNotifier.updateService(
                  index: entry.key, id: id, name: name),
              onDescriptionChanged: (value) => vendorNotifier.updateService(
                  index: entry.key, description: value),
              onRemoveField: state.services.length == 1
                  ? null
                  : () => vendorNotifier.removeService(entry.key),
            );
          }),
          if (state.services.length < 2)
            TextButton.icon(
              onPressed: vendorNotifier.addService,
              style: TextButton.styleFrom(
                foregroundColor: epicBlue,
              ),
              icon: Icon(Icons.add, color: epicBlue),
              label: const Text('Add another service'),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 0),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: borderColor,
                spreadRadius: 2,
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: EdgeInsets.fromLTRB(16.0.w, 12.0.h, 16.0.w, 16.0.h),
          child: AppButton.filled(
            onPressed: disableActionButton ? null : notifier.moveToNext,
            padding: EdgeInsets.symmetric(vertical: 14.0.h),
            text: 'Continue',
          ),
        ),
      ).animateBaseButton(),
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
  });

  final int count;
  final SelectedService? service;
  final VoidCallback? onRemoveField;
  final ValueChanged<String> onDescriptionChanged;
  final Function(int id, String name) onServiceSelected;

  @override
  State<ServicePicker> createState() => _ServicePickerState();
}

class _ServicePickerState extends State<ServicePicker> {
  final _controller = TextEditingController();
  bool _isImproving = false;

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

  Future<void> _onImproveWithAI() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return showSnackBar('Please provide a description');

    _isImproving = true;

    final result =
        await UserApiService.improveWithAI(text: text, type: 'VendorProfile');

    _isImproving = false;

    if (!context.mounted || result.hasError) return;

    _controller.text = result.data!;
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
    widget.onServiceSelected(result.id, result.name);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              'Service ${widget.count}',
              style: TextStyle(
                fontSize: 17.0.spMin,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF4A4A4A),
              ),
            ),
            TextButton(
              onPressed: widget.onRemoveField,
              style: TextButton.styleFrom(
                foregroundColor: epicBlue,
              ),
              child: const Text('Remove'),
            ),
          ],
        ),
        ChevronButton(
          text: widget.service?.name,
          labelIcon: Icons.construction_sharp,
          label: Work4MeText.serviceCategory,
          hintText: Work4MeText.serviceCategoryHintText,
          validator: Validator.validateName,
          onPressed: () => _onTapServiceType(context),
        ),
        Stack(
          alignment: Alignment.bottomRight,
          children: <Widget>[
            CustomTextFormField(
              labelIcon: Icons.text_snippet,
              label: 'Description',
              hintText: 'Describe you service to attract customers...',
              onChanged: widget.onDescriptionChanged,
              controller: _controller,
              textCapitalization: TextCapitalization.sentences,
              margin: EdgeInsets.zero,
              maxLines: 4,
            ),
            Positioned(
              right: 7.0.w,
              bottom: -7.5.w,
              child: FilledButton.icon(
                onPressed: _isImproving ? null : _onImproveWithAI,
                style: FilledButton.styleFrom(
                  foregroundColor: epicBlue,
                  backgroundColor:
                      Color.alphaBlend(epicBlue.withAlpha(20), Colors.white),
                  minimumSize: Size.zero,
                  padding: EdgeInsets.symmetric(
                    horizontal: 8.0.w,
                    vertical: 4.0.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusDirectional.circular(4.0),
                  ),
                  textStyle: TextStyle(fontSize: 12.0.spMin),
                ),
                icon: Icon(
                  CupertinoIcons.wand_stars,
                  color: Colors.amberAccent.shade700,
                  size: 14.0.sp,
                ),
                label: const Text('Tap to improve with AI'),
              ),
            ),
          ],
        ),
        12.0.verticalSpace,
        MediaPickerButton(
          child: Row(
            spacing: 8.0.w,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                Icons.add,
                size: 20.0.sp,
                color: Colors.grey.shade600,
              ),
              Text(
                'Add media',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                  fontSize: 14.0.spMin,
                ),
              ),
            ],
          ),
        ),
        const Divider(),
      ],
    );
  }
}

class SelectedService {
  const SelectedService({
    this.id,
    this.name,
    this.description,
    this.images = const {},
  });

  final int? id;
  final String? name;
  final String? description;
  final Set<String> images;

  SelectedService copyWith({
    int? id,
    String? name,
    String? description,
    Set<String>? images,
  }) {
    return SelectedService(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      images: images ?? this.images,
    );
  }
}

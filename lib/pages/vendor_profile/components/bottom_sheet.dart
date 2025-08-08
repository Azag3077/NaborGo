import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/animated_widgets.dart';
import '../../../components/bottom_sheet_layout.dart';
import '../../../components/buttons.dart';
import '../../../components/picked_image_container.dart';
import '../../../components/text_fields.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../routers/router.dart';
import '../../post_request/provider.dart';
import 'buttons.dart';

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

    return Padding(
      padding: EdgeInsets.fromLTRB(16.0.w, 48.0.h, 16.0.w, 24.0.h),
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
    return Column(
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
    );
  }
}

class BookADateBottomSheet extends ConsumerStatefulWidget {
  const BookADateBottomSheet({
    super.key,
    this.data,
    required this.onConfirmOrder,
  });

  final Function(DateTime?, String?, List<String>) onConfirmOrder;
  final (DateTime?, String?, List<String>)? data;

  @override
  ConsumerState<BookADateBottomSheet> createState() =>
      _BookADateBottomSheetState();
}

class _BookADateBottomSheetState extends ConsumerState<BookADateBottomSheet> {
  final _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _commentController.text = widget.data?.$2 ?? '';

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

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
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
    widget.onConfirmOrder(datetime, comment, state.filePaths.toList());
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
      title:
          widget.data == null ? 'When do you need this service?' : 'Edit Order',
      titleStyle: Theme.of(context).textTheme.titleSmall,
      titlePadding: EdgeInsets.only(top: 0.0.h),
      contentPadding: EdgeInsets.symmetric(horizontal: 18.0.w),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            spacing: 12.0.w,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _buildTabButton(
                text: 'Now',
                isActive: isNow,
                onPressed: () => ref.read(_isNowProvider.notifier).state = true,
              ),
              _buildTabButton(
                text: 'Schedule for later',
                isActive: !isNow,
                onPressed: () =>
                    ref.read(_isNowProvider.notifier).state = false,
              ),
            ],
          ),
          24.0.verticalSpace,

          CustomTextFormField(
            label: Work4MeText.additionalComments,
            hintText: Work4MeText.additionalComments,
            radius: 12.0.r,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            controller: _commentController,
          ),
          16.0.verticalSpace,
          SelectionOutlinedButton<AttachMode>(
            prefixIcon: const Icon(
              Icons.attach_file,
              color: Color(0XFF717171),
            ),
            hintText: 'Attach images (Optional)',
            itemBuilder: (item) {
              return Row(
                spacing: 8.0.w,
                children: <Widget>[
                  Icon(
                    item.isCamera
                        ? Icons.camera_alt_outlined
                        : Icons.image_outlined,
                    color: Colors.blueGrey.shade600,
                  ),
                  Flexible(
                    child: Text(
                      item.text,
                      style: TextStyle(
                        color: Colors.blueGrey.shade600,
                      ),
                    ),
                  ),
                ],
              );
            },
            items: AttachMode.values,
            onSelected: (mode) {
              if (mode.isCamera) return notifier.takePicture().ignore();
              notifier.openFilePicker();
            },
          ),

          ...state.filePaths.map((path) {
            return FileDetailsContainer(
              image: path,
              onRemoveImage: (img) => notifier.removeImage(img),
            );
          }),

          ///
          CustomAnimatedSwitcher(
            value: !isNow,
            child: Padding(
              padding: EdgeInsets.only(top: 16.0.h),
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
          32.0.verticalSpace,
          CustomFilledButton(
            text: Work4MeText.continueStr,
            isDisabled:
                !isNow && (selectedDate == null || selectedTime == null),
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

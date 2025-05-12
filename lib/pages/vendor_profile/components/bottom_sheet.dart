import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/animated_widgets.dart';
import '../../../components/bottom_sheet_layout.dart';
import '../../../components/buttons.dart';
import '../../../components/text_fields.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../routers/router.dart';
import '../../post_request/components/container.dart';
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

class _ConfirmBookingSheetContent extends StatelessWidget {
  const _ConfirmBookingSheetContent({
    required this.datetime,
    required this.text,
  });

  final DateTime datetime;
  final String text;

  Widget _buildContainer({
    required IconData icon,
    required String label,
    required String text,
  }) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 16.0.h,
          vertical: 16.0.h,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F0F1),
          borderRadius: BorderRadius.circular(16.0.r),
        ),
        child: Column(
          spacing: 16.0.h,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              spacing: 4.0.w,
              children: <Widget>[
                Icon(icon),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16.0.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Text(
              text,
              style: TextStyle(
                fontSize: 16.0.sp,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF66707A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.0.w, 32.0.h, 16.0.w, 24.0.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'Confirm your booking',
            style: TextStyle(
              fontSize: 32.0.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          32.0.verticalSpace,
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Booking details',
              style: TextStyle(
                fontSize: 16.0.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF171725),
              ),
            ),
          ),
          16.0.verticalSpace,
          Row(
            spacing: 12.0.w,
            children: <Widget>[
              _buildContainer(
                icon: Icons.calendar_month,
                label: 'Date',
                text: datetime.toStr(),
              ),
              _buildContainer(
                icon: Icons.access_time,
                label: 'Time',
                text: datetime.toStr(),
              ),
            ],
          ),
          16.0.verticalSpace,
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: 16.0.w,
              vertical: 12.0.h,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.0.r),
              border: Border.all(
                color: const Color(0xFFBDBCBF),
              ),
            ),
            child: Text(
              text.isEmpty ? 'No comment' : text,
              style: TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: 14.0.sp,
              ),
            ),
          ),
          48.0.verticalSpace,
          CustomFilledButton(
            text: 'Confirm booking',
            onPressed: () => pop(context, true),
          ),
        ],
      ),
    );
  }
}

class BookADateBottomSheet extends ConsumerWidget {
  const BookADateBottomSheet({
    super.key,
    required this.onConfirmOrder,
  });

  final Function(DateTime, String) onConfirmOrder;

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

  Future<void> _onContinue(WidgetRef ref, String text) async {
    print(['Aag', text]);
    final selectedDatetime = ref.read(_selectedDateStateProvider);
    final time = ref.read(_selectedTimeStateProvider);

    final datetime =
        selectedDatetime!.copyWith(hour: time?.hour, minute: time?.minute);

    final result = await showModalBottomSheet<bool?>(
      context: ref.context,
      isScrollControlled: true,
      barrierColor: Colors.transparent,
      builder: (_) => _ConfirmBookingSheetContent(
        datetime: datetime,
        text: text,
      ),
    );

    if (result == true) onConfirmOrder(datetime, text);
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
          fontSize: 14.0.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isNow = ref.watch(_isNowProvider);
    final selectedDate = ref.watch(_selectedDateStateProvider);
    final selectedTime = ref.watch(_selectedTimeStateProvider);
    String text = '';

    final state = ref.watch(postRequestPageProvider);
    final notifier = ref.read(postRequestPageProvider.notifier);

    return BottomSheetLayout(
      constraints: const BoxConstraints(),
      title: 'When do you need this service?',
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

          Padding(
            padding: EdgeInsets.only(left: 2.0.w, bottom: 4.0.h),
            child: Text(
              Work4MeText.additionalComments,
              style: TextStyle(
                fontSize: 16.0.sp,
                color: const Color(0xFF121A2C),
              ),
            ),
          ),
          CustomTextField(
            hintText: Work4MeText.additionalComments,
            radius: 12.0.r,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (value) {
              print([value, text]);
              text = value;
            },
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.sp,
              vertical: 14.0.sp,
            ),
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
                      item.fullname,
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
            onPressed: () => _onContinue(ref, text),
          )
        ],
      ),
    );
  }
}

class SuccessfulBottomSheet extends ConsumerWidget {
  const SuccessfulBottomSheet({
    super.key,
    required this.orderId,
    required this.onBackToHome,
  });

  final String orderId;
  final VoidCallback onBackToHome;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopScope(
      canPop: false,
      child: BottomSheetLayout(
        pryButtonText: Work4MeText.backToHome,
        onPryButton: onBackToHome,
        fillPryButton: true,
        showCancelButton: false,
        content: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0.h),
                child: Image.asset(ImageAssetNames.successful),
              ),
              Text(
                Work4MeText.bookingSuccessful,
                style: Work4MeTextStyle.h6SemiBold,
              ),
              Text(
                'Order ID: $orderId',
                style: TextStyle(
                  fontSize: 16.0.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF504D52),
                ),
              ),
              24.0.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }
}

enum AttachMode {
  camera('Take a picture'),
  gallery('Upload form gallery');

  final String fullname;

  const AttachMode(this.fullname);

  bool get isCamera => this == camera;

  bool get isGalley => this == gallery;
}

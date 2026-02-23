import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../components/text_field_with_improve_with_ai.dart';
import '../../../constants/color_constants.dart';
import '../../vendor_profile/components/media_picker.dart';
import '../../../routers/router.dart';

final _hasChangedProvider = StateProvider.autoDispose((_) => false);
final _isLoadingProvider = StateProvider.autoDispose((_) => false);

class EditServiceDescriptionDialog extends ConsumerStatefulWidget {
  const EditServiceDescriptionDialog({
    super.key,
    this.description,
    required this.onSave,
  });

  final String? description;
  final Future<bool> Function(String description) onSave;

  @override
  ConsumerState<EditServiceDescriptionDialog> createState() =>
      _EditServiceDescriptionDialogState();
}

class _EditServiceDescriptionDialogState
    extends ConsumerState<EditServiceDescriptionDialog> {
  String _text = '';

  @override
  void initState() {
    super.initState();
    _text = widget.description?.trim() ?? '';
  }

  void _onChanged(String value) {
    _text = value.trim();
    final defaultText = widget.description?.trim() ?? '';

    ref.read(_hasChangedProvider.notifier).state = defaultText != _text;
  }

  Future<void> _onSave() async {
    ref.read(_isLoadingProvider.notifier).state = true;
    final result = await widget.onSave(_text);
    ref.read(_isLoadingProvider.notifier).state = false;

    if (mounted && result) pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final hasChanged = ref.watch(_hasChangedProvider);
    final isLoading = ref.watch(_isLoadingProvider);

    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0.r),
      ),
      contentPadding: EdgeInsets.zero,
      content: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Icon with background
              Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: epicBlueSecondary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.edit_note_rounded,
                  size: 28.sp,
                  color: epicBlue,
                ),
              ),

              SizedBox(height: 16.h),

              // Title
              Text(
                'Update Service Description',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18.0.spMin,
                  color: const Color(0xFF0E0E0E),
                ),
              ),

              SizedBox(height: 6.h),

              // Subtitle
              Text(
                'Update your service description to better attract customers',
                style: TextStyle(
                  fontSize: 12.0.spMin,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),

              SizedBox(height: 16.h),

              // Text field
              TextFieldWithImproveWithAi(
                type: ImproveType.vendorProfile,
                labelIcon: Icons.text_snippet,
                label: 'Description',
                hintText: 'Describe your service to attract customers...',
                initialValue: widget.description?.trim(),
                onChanged: _onChanged,
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: isLoading ? null : () => pop(context),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  side: BorderSide(
                    color:
                        isLoading ? Colors.grey.shade400 : Colors.grey.shade300,
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  gradient: hasChanged && !isLoading
                      ? LinearGradient(
                          colors: [epicBlue, const Color(0xFF0B5AB8)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        )
                      : null,
                  color: !hasChanged || isLoading ? Colors.grey.shade300 : null,
                  boxShadow: hasChanged && !isLoading
                      ? [
                          BoxShadow(
                            color: epicBlue.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: hasChanged && !isLoading ? _onSave : null,
                    borderRadius: BorderRadius.circular(12.r),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      alignment: Alignment.center,
                      child: isLoading
                          ? SizedBox(
                              height: 20.h,
                              width: 20.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.0,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  hasChanged
                                      ? Colors.white
                                      : Colors.grey.shade600,
                                ),
                              ),
                            )
                          : Text(
                              'Save',
                              style: TextStyle(
                                color: hasChanged
                                    ? Colors.white
                                    : Colors.grey.shade600,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class EditServiceMediaDialog extends ConsumerStatefulWidget {
  const EditServiceMediaDialog({
    super.key,
    required this.serviceName,
    required this.initialFiles,
    required this.onSave,
  });

  final String serviceName;
  final Set<String> initialFiles;
  final Future<bool> Function(Set<String> files) onSave;

  @override
  ConsumerState<EditServiceMediaDialog> createState() =>
      _EditServiceMediaDialogState();
}

class _EditServiceMediaDialogState
    extends ConsumerState<EditServiceMediaDialog> {
  late Set<String> _files;
  late final String _pickerId;

  @override
  void initState() {
    super.initState();
    _files = {...widget.initialFiles};
    _pickerId =
        'edit-media-${widget.serviceName}-${DateTime.now().microsecondsSinceEpoch}';
  }

  Future<void> _onSave() async {
    // Validation: minimum 3 files required
    if (_files.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please add at least 3 photos for your service'),
          backgroundColor: Colors.red.shade600,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    ref.read(_isLoadingProvider.notifier).state = true;
    final result = await widget.onSave(_files);
    ref.read(_isLoadingProvider.notifier).state = false;

    if (mounted && result) pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(_isLoadingProvider);

    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0.r),
      ),
      contentPadding: EdgeInsets.zero,
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: epicBlueSecondary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.photo_library_outlined,
                    size: 28.sp,
                    color: epicBlue,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Update Service Media',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18.0.spMin,
                  color: const Color(0xFF0E0E0E),
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                widget.serviceName,
                style: TextStyle(
                  fontSize: 12.0.spMin,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Service Photos',
                    style: TextStyle(
                      fontSize: 14.spMin,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${_files.length}/6',
                        style: TextStyle(
                          fontSize: 13.spMin,
                          fontWeight: FontWeight.w600,
                          color: _files.isEmpty
                              ? Colors.grey.shade600
                              : _files.length < 3
                                  ? Colors.red.shade600
                                  : epicBlue,
                        ),
                      ),
                      if (_files.length < 3)
                        Padding(
                          padding: EdgeInsets.only(top: 4.h),
                          child: Text(
                            'Min 3 required',
                            style: TextStyle(
                              fontSize: 11.spMin,
                              color: Colors.red.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              MediaPickerButton(
                pickerId: _pickerId,
                maxLength: 6,
                initialImages: widget.initialFiles,
                preferredCameraDevice: CameraDevice.rear,
                displayImage: true,
                onChanged: (files) {
                  setState(() => _files = files);
                },
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: _files.isEmpty 
                          ? Colors.grey.shade300 
                          : epicBlue.withOpacity(0.3),
                      width: 1.5,
                    ),
                    color: _files.isEmpty
                        ? Colors.grey.shade50
                        : epicBlueSecondary,
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        padding: EdgeInsets.all(8.sp),
                        decoration: BoxDecoration(
                          color: epicBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Icon(
                          Icons.add_photo_alternate_outlined,
                          color: epicBlue,
                          size: 22.sp,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _files.isEmpty 
                                  ? 'Add Service Photos' 
                                  : 'Manage Photos',
                              style: TextStyle(
                                fontSize: 14.spMin,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              _files.isEmpty
                                  ? 'Tap to add photos from camera or gallery'
                                  : 'Tap to add or remove photos',
                              style: TextStyle(
                                fontSize: 12.spMin,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16.sp,
                        color: Colors.grey.shade400,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
      actions: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: isLoading ? null : () => pop(context),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  side: BorderSide(
                    color:
                        isLoading ? Colors.grey.shade400 : Colors.grey.shade300,
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  gradient: (isLoading || _files.length < 3)
                      ? null
                      : LinearGradient(
                          colors: [epicBlue, const Color(0xFF0B5AB8)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                  color: (isLoading || _files.length < 3)
                      ? Colors.grey.shade300
                      : null,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: (isLoading || _files.length < 3) ? null : _onSave,
                    borderRadius: BorderRadius.circular(12.r),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      alignment: Alignment.center,
                      child: isLoading
                          ? SizedBox(
                              height: 20.h,
                              width: 20.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2.0,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              _files.length < 3
                                  ? 'Need ${3 - _files.length} more'
                                  : 'Save',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

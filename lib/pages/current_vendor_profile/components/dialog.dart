import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/text_field_with_improve_with_ai.dart';
import '../../../constants/color_constants.dart';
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
                    color: isLoading ? Colors.grey.shade400 : Colors.grey.shade300,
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
                                  hasChanged ? Colors.white : Colors.grey.shade600,
                                ),
                              ),
                            )
                          : Text(
                              'Save',
                              style: TextStyle(
                                color: hasChanged ? Colors.white : Colors.grey.shade600,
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

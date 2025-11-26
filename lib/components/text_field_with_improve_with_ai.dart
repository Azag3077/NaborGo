import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
// removed Riverpod import - this component now manages its own local state
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../data/network/api_services/user.dart';
import 'text_fields.dart';

enum ImproveType {
  vendorProfile,
  customerPost,
  generic,
}

class TextFieldWithImproveWithAi extends StatefulWidget {
  const TextFieldWithImproveWithAi({
    super.key,
    this.controller,
    this.initialValue,
    this.maxLength,
    this.maxLines = 4,
    this.minLines,
    this.validator,
    this.onChanged,
    this.labelIcon,
    this.label,
    this.alignLabelWithHint = false,
    required this.hintText,
    required this.type,
  });

  final String hintText;
  final String? initialValue;
  final IconData? labelIcon;
  final String? label;
  final bool alignLabelWithHint;
  final int? maxLength;
  final int? maxLines;
  final int? minLines;
  final ImproveType type;
  final FormFieldValidator<String>? validator;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  @override
  State<TextFieldWithImproveWithAi> createState() =>
      _TextInputWithImproveWithAiState();
}

class _TextInputWithImproveWithAiState
    extends State<TextFieldWithImproveWithAi> {
  late final TextEditingController _controller;
  // Local improving state so each widget instance manages its own loading
  // and doesn't affect other instances of this component.
  bool _isImproving = false;
  CancelToken? _cancelToken;

  @override
  void initState() {
    super.initState();

    _controller = widget.controller ??
        TextEditingController(text: widget.initialValue ?? '');
  }

  @override
  void dispose() {
    // Cancel any ongoing AI improvement request
    _cancelToken?.cancel('Widget disposed');
    
    if (widget.controller == null) {
      _controller.dispose();
    }

    super.dispose();
  }

  Future<void> _onImproveWithAI() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    // Cancel any previous request
    _cancelToken?.cancel('New request started');
    _cancelToken = CancelToken();

    setState(() => _isImproving = true);
    final result = await UserApiService.improveWithAI(
      text: text,
      type: widget.type.name,
      cancelToken: _cancelToken,
    );
    if (mounted) setState(() => _isImproving = false);

    if (!context.mounted || result.hasError) return;

    _controller.text = result.data!;
    widget.onChanged?.call(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final isImproving = _isImproving;

    return PopScope(
      canPop: !isImproving,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && isImproving) {
          // Cancel the ongoing AI improvement request
          _cancelToken?.cancel('User pressed back button');
          setState(() => _isImproving = false);
        }
      },
      child: IgnorePointer(
        ignoring: isImproving,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            CustomTextFormField(
              hintText: widget.hintText,
              labelIcon: widget.labelIcon,
              label: widget.label,
              alignLabelWithHint: widget.alignLabelWithHint,
              controller: _controller,
              margin: EdgeInsets.zero,
              textCapitalization: TextCapitalization.sentences,
              contentPadding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 40.0.h),
              onChanged: widget.onChanged,
              maxLength: widget.maxLength,
              maxLines: widget.maxLines,
              minLines: widget.minLines,
              validator: widget.validator,
            ),
            Positioned(
              right: 12.w,
              bottom: widget.maxLength == null ? 8.h : 30.h,
              child: isImproving
                  ? Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 12.w,
                            height: 12.h,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.amber.shade700,
                              ),
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            'Improving...',
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    )
                  : InkWell(
                      onTap: _onImproveWithAI,
                      borderRadius: BorderRadius.circular(6.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 5.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              CupertinoIcons.wand_stars,
                              color: Colors.amber.shade700,
                              size: 14.sp,
                            ),
                            SizedBox(width: 5.w),
                            Text(
                              'Tap to improve with AI',
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w500,
                                color: epicBlue,
                              ),
                            ),
                          ],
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

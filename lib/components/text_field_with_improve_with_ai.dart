import 'dart:async';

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
  Timer? _debounceTimer;
  String? _originalText; // Store original text before AI improvement
  bool _showRevertButton = false;
  bool _isUpdatingFromAI = false; // Flag to prevent listener loops
  bool _hasImprovedOnce = false; // Track if AI has already improved once

  @override
  void initState() {
    super.initState();

    _controller = widget.controller ??
        TextEditingController(text: widget.initialValue ?? '');
    
    // Listen to text changes for auto-improvement
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    // Cancel any ongoing AI improvement request
    _cancelToken?.cancel('Widget disposed');
    _debounceTimer?.cancel();
    _controller.removeListener(_onTextChanged);
    
    if (widget.controller == null) {
      _controller.dispose();
    }

    super.dispose();
  }

  void _onTextChanged() {
    // Don't trigger auto-improve if we're updating from AI or reverting
    if (_isUpdatingFromAI || !mounted) return;
    
    // Cancel previous timer
    _debounceTimer?.cancel();
    
    // Hide revert button when user starts typing again
    if (_showRevertButton && mounted) {
      setState(() => _showRevertButton = false);
    }
    
    // Only auto-improve if AI hasn't already improved once
    if (_hasImprovedOnce) return;
    
    // Start new timer for auto-improvement (wait 2 seconds after user stops typing)
    _debounceTimer = Timer(const Duration(seconds: 2), () {
      if (mounted && _controller.text.trim().isNotEmpty && !_isImproving && !_hasImprovedOnce) {
        _autoImproveWithAI();
      }
    });
  }

  Future<void> _autoImproveWithAI() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    // Store original text before improvement
    _originalText = text;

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

    // Only update if the improved text is different
    final improvedText = result.data!.trim();
    if (improvedText != text) {
      // Set flag to prevent listener from triggering
      _isUpdatingFromAI = true;
      _controller.text = improvedText;
      _isUpdatingFromAI = false;
      
      widget.onChanged?.call(_controller.text);
      
      // Mark that AI has improved once and show revert button
      if (mounted) {
        setState(() {
          _showRevertButton = true;
          _hasImprovedOnce = true;
        });
      }
    }
  }

  Future<void> _manualImproveWithAI() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    // Store original text before improvement
    _originalText = text;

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

    // Only update if the improved text is different
    final improvedText = result.data!.trim();
    if (improvedText != text) {
      // Set flag to prevent listener from triggering
      _isUpdatingFromAI = true;
      _controller.text = improvedText;
      _isUpdatingFromAI = false;
      
      widget.onChanged?.call(_controller.text);
      
      // Show revert button (don't update _hasImprovedOnce here as it's manual)
      if (mounted) {
        setState(() => _showRevertButton = true);
      }
    }
  }

  void _revertToOriginal() {
    if (_originalText != null && mounted) {
      // Set flag to prevent listener from triggering
      _isUpdatingFromAI = true;
      _controller.text = _originalText!;
      _isUpdatingFromAI = false;
      
      widget.onChanged?.call(_controller.text);
      if (mounted) {
        setState(() {
          _showRevertButton = false;
          _originalText = null;
          _hasImprovedOnce = false; // Reset so auto-improve can work again
        });
      }
    }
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
            
            // Bottom right indicator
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
                  : _hasImprovedOnce
                      ? InkWell(
                          onTap: _manualImproveWithAI,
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
                                  color: epicBlue,
                                  size: 14.sp,
                                ),
                                SizedBox(width: 5.w),
                                Text(
                                  'Tap to improve again',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w500,
                                    color: epicBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Container(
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
                                'Auto-improves',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
            ),
            
            // Revert button (top right)
            if (_showRevertButton)
              Positioned(
                top: 8.h,
                right: 8.w,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _revertToOriginal,
                    borderRadius: BorderRadius.circular(8.r),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: Colors.orange.shade200,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.undo_rounded,
                            color: Colors.orange.shade700,
                            size: 14.sp,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'Undo AI',
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.orange.shade700,
                            ),
                          ),
                        ],
                      ),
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

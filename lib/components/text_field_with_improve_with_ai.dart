import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../data/network/api_services/user.dart';
import '../utils/snack_bar.dart';
import 'text_fields.dart';

enum ImproveType {
  vendorProfile,
  customerPost,
  generic,
}

final _isImprovingStateProvider = StateProvider.autoDispose<bool>((_) => false);

class TextFieldWithImproveWithAi extends ConsumerStatefulWidget {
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
    required this.hintText,
    required this.type,
  });

  final String hintText;
  final String? initialValue;
  final IconData? labelIcon;
  final String? label;
  final int? maxLength;
  final int? maxLines;
  final int? minLines;
  final ImproveType type;
  final FormFieldValidator<String>? validator;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  @override
  ConsumerState<TextFieldWithImproveWithAi> createState() =>
      _TextInputWithImproveWithAiState();
}

class _TextInputWithImproveWithAiState
    extends ConsumerState<TextFieldWithImproveWithAi> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();

    _controller = widget.controller ??
        TextEditingController(text: widget.initialValue ?? '');
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }

    super.dispose();
  }

  Future<void> _onImproveWithAI() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return showSnackBar('Please provide a description');

    ref.read(_isImprovingStateProvider.notifier).state = true;
    final result = await UserApiService.improveWithAI(
      text: text,
      type: widget.type.name,
    );
    ref.read(_isImprovingStateProvider.notifier).state = false;

    if (!context.mounted || result.hasError) return;

    _controller.text = result.data!;
    widget.onChanged?.call(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final isImproving = ref.watch(_isImprovingStateProvider);

    return IgnorePointer(
      ignoring: isImproving,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: <Widget>[
          CustomTextFormField(
            hintText: widget.hintText,
            labelIcon: widget.labelIcon,
            label: widget.label,
            controller: _controller,
            margin: EdgeInsets.zero,
            textCapitalization: TextCapitalization.sentences,
            contentPadding: const EdgeInsets.fromLTRB(16.0, 4.0, 16.0, 24.0),
            onChanged: widget.onChanged,
            maxLength: widget.maxLength,
            maxLines: widget.maxLines,
            minLines: widget.minLines,
            validator: widget.validator,
          ),
          Positioned(
            right: 7.0.w,
            bottom: widget.maxLength == null ? -6.5.w : 15.5.w,
            child: isImproving
                ? Padding(
                    padding: const EdgeInsets.only(
                      bottom: 14.0,
                      right: 4.0,
                    ),
                    child: SizedBox.square(
                      dimension: 10.0.spMin,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.5.spMin,
                      ),
                    ),
                  )
                : FilledButton.icon(
                    onPressed: isImproving ? null : _onImproveWithAI,
                    style: FilledButton.styleFrom(
                      foregroundColor: epicBlue,
                      backgroundColor: Color.alphaBlend(
                          epicBlue.withAlpha(20), Colors.white),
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
    );
  }
}

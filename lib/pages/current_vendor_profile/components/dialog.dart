import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/app_buttons.dart';
import '../../../components/text_fields.dart';
import '../../../constants/color_constants.dart';
import '../../../routers/router.dart';
import '../../../utils/snack_bar.dart';

final _canPopProvider = StateProvider.autoDispose((_) => true);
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
  final _controller = TextEditingController();
  bool _isImproving = false;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.description?.trim() ?? '';
    _controller.addListener(_controllerListener);
  }

  @override
  void dispose() {
    _controller.removeListener(_controllerListener);
    super.dispose();
  }

  void _controllerListener() {
    final text = _controller.text.trim();

    ref.read(_canPopProvider.notifier).state = text == widget.description;
  }

  void _onImproveWithAI() {
    final text = _controller.text.trim();
    if (text.isEmpty) return showSnackBar('Please provide a description');

    _isImproving = true;
    _isImproving = false;
  }

  Future<void> _onSave() async {
    final text = _controller.text.trim();
    ref.read(_isLoadingProvider.notifier).state = true;
    final result = await widget.onSave(text);
    ref.read(_isLoadingProvider.notifier).state = false;

    if (mounted && result) pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final canPop = ref.watch(_canPopProvider);
    final isLoading = ref.watch(_isLoadingProvider);

    return AlertDialog(
      backgroundColor: Colors.white,
      title: const Text('Update description'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Stack(
            alignment: Alignment.bottomRight,
            children: <Widget>[
              CustomTextFormField(
                labelIcon: Icons.text_snippet,
                label: 'Description',
                hintText: 'Describe you service to attract customers...',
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
        ],
      ),
      actions: <Widget>[
        AppButton.filled(
          text: 'Save',
          isLoading: isLoading,
          onPressed: canPop ? null : _onSave,
        ),
      ],
    );
  }
}

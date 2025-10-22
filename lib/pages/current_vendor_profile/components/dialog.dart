import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/app_buttons.dart';
import '../../../components/text_field_with_improve_with_ai.dart';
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
      title: const Text('Update description'),
      content: TextFieldWithImproveWithAi(
        type: ImproveType.vendorProfile,
        labelIcon: Icons.text_snippet,
        label: 'Description',
        hintText: 'Describe you service to attract customers...',
        initialValue: widget.description?.trim(),
        onChanged: _onChanged,
      ),
      actions: <Widget>[
        AppButton.filled(
          text: 'Save',
          isLoading: isLoading,
          onPressed: hasChanged ? _onSave : null,
        ),
      ],
    );
  }
}

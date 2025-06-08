import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../main.dart';

class EmojiPickerLayout extends StatelessWidget {
  const EmojiPickerLayout({
    super.key,
    required this.textEditingController,
    required this.scrollController,
    required this.emojiShowing,
    required this.onPop,
  });

  final TextEditingController textEditingController;
  final ScrollController scrollController;
  final bool emojiShowing;
  final VoidCallback onPop;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !emojiShowing,
      onPopInvokedWithResult: (_, __) => onPop(),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 200),
        child: EmojiPicker(
          scrollController: scrollController,
          textEditingController: textEditingController,
          config: Config(
            height: emojiShowing ? KeyboardService.keyboardHeight : 0,
            emojiViewConfig: EmojiViewConfig(
              columns: 8,
              // Issue: https://github.com/flutter/flutter/issues/28894
              emojiSizeMax: 28 *
                  (defaultTargetPlatform == TargetPlatform.iOS ? 1.2 : 1.0),
            ),
            categoryViewConfig: const CategoryViewConfig(),
            bottomActionBarConfig: const BottomActionBarConfig(
              enabled: false,
            ),
            searchViewConfig: const SearchViewConfig(),
          ),
        ),
      ),
    );
  }
}

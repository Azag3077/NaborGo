import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

enum ReadMoreTriggerMode { none, readMore, wholeText }

class ReadMoreText extends StatefulWidget {
  const ReadMoreText(
    this.text, {
    super.key,
    this.style,
    this.maxLines = 3,
    this.triggerMode = ReadMoreTriggerMode.readMore,
  });

  final String text;
  final int? maxLines;
  final TextStyle? style;
  final ReadMoreTriggerMode triggerMode;

  @override
  State<ReadMoreText> createState() => _ReadMoreTextState();
}

class _ReadMoreTextState extends State<ReadMoreText> {
  final _isExpandedValueNotifier = ValueNotifier<bool>(false);

  TextStyle get _textStyle =>
      DefaultTextStyle.of(context).style.merge(widget.style);

  TextPainter _getTextPainter(double maxWidth, [String? text]) {
    return TextPainter(
      maxLines: widget.maxLines,
      text: TextSpan(text: text ?? widget.text, style: _textStyle),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
  }

  void _onTap(bool value) => _isExpandedValueNotifier.value = value;

  @override
  Widget build(BuildContext context) {
    const readMoreText = '...Read more';

    return ValueListenableBuilder<bool>(
        valueListenable: _isExpandedValueNotifier,
        builder: (context, bool isExpanded, _) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final textPainter = _getTextPainter(constraints.maxWidth);

              if (!isExpanded && textPainter.didExceedMaxLines) {
                // Truncate the text and append '... Read more'
                int low = 0;
                int high = widget.text.length;
                String truncatedText = widget.text;

                while (low < high) {
                  final mid = (low + high) ~/ 2;
                  final substring = widget.text.substring(0, mid);
                  final candidate = substring.trimRight() + readMoreText;
                  final candidatePainter =
                      _getTextPainter(constraints.maxWidth, candidate);
                  if (candidatePainter.didExceedMaxLines) {
                    high = mid;
                  } else {
                    truncatedText = candidate;
                    low = mid + 1;
                  }
                }

                final a = truncatedText.length - readMoreText.length;
                return GestureDetector(
                  onTap: widget.triggerMode == ReadMoreTriggerMode.wholeText
                      ? () => _onTap(true)
                      : null,
                  child: Text.rich(
                    TextSpan(
                      text: truncatedText.substring(0, a),
                      style: _textStyle,
                      children: <InlineSpan>[
                        TextSpan(
                          text: readMoreText,
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: _textStyle.fontSize! * .8,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = widget.triggerMode ==
                                    ReadMoreTriggerMode.readMore
                                ? () => _onTap(true)
                                : null,
                        ),
                      ],
                    ),
                    maxLines: widget.maxLines,
                    overflow: TextOverflow.clip,
                  ),
                );
              }

              return GestureDetector(
                onTap: widget.triggerMode == ReadMoreTriggerMode.wholeText
                    ? () => _onTap(false)
                    : null,
                child: Text(
                  widget.text,
                  style: _textStyle,
                  maxLines: null, // No limit when expanded
                  overflow: TextOverflow.visible,
                ),
              );
            },
          );
        });
  }
}

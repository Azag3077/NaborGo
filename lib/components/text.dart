import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../constants/text_style_constants.dart';
import '../data/network/constants.dart';
import '../routers/app_routes.dart';
import 'in_app_web_view.dart';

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
    const ellipses = '...';
    const readMoreText = ' Read more';

    return ValueListenableBuilder<bool>(
      valueListenable: _isExpandedValueNotifier,
      builder: (context, bool isExpanded, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final textPainter = _getTextPainter(constraints.maxWidth);

            if (!isExpanded && textPainter.didExceedMaxLines) {
              /// Truncate the text and append '... Read more'
              int low = 0;
              int high = widget.text.length;
              String truncatedText = widget.text;

              while (low < high) {
                final mid = (low + high) ~/ 2;
                final substring = widget.text.substring(0, mid);
                final candidate =
                    substring.trimRight() + ellipses + readMoreText;
                final candidatePainter =
                    _getTextPainter(constraints.maxWidth, candidate);
                if (candidatePainter.didExceedMaxLines) {
                  high = mid;
                } else {
                  truncatedText = candidate;
                  low = mid + 1;
                }
              }

              final a =
                  truncatedText.length - ellipses.length - readMoreText.length;
              return GestureDetector(
                onTap: widget.triggerMode == ReadMoreTriggerMode.wholeText
                    ? () => _onTap(true)
                    : null,
                child: Text.rich(
                  TextSpan(
                    text: truncatedText.substring(0, a) + ellipses,
                    style: _textStyle,
                    children: <InlineSpan>[
                      TextSpan(
                        text: readMoreText,
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: _textStyle.fontSize! * .8,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap =
                              widget.triggerMode == ReadMoreTriggerMode.readMore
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
      },
    );
  }
}

class PrivacyPolicyText extends StatelessWidget {
  const PrivacyPolicyText({super.key, this.termsUrl});

  /// Optional specific terms URL (e.g., customerTermsUrl or vendorTermsUrl)
  /// If not provided, defaults to generic termsOfUseUrl
  final String? termsUrl;

  void _onPressed(
    BuildContext context, [
    String? url,
    String title = 'Terms of Use',
  ]) =>
      pushNamed(
        context,
        InAppWebViewPage.routeName,
        arguments: InAppWebViewPageArgs(
          url: url ?? termsUrl ?? termsOfUseUrl,
          title: title,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.0.w, vertical: 6.0.h),
        child: TextButton(
          onPressed: () => _onPressed(context),
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text.rich(
            TextSpan(
              text: 'By using NaborGo, you agree to the ',
              style: Work4MeTextStyle.caption1Regular.copyWith(
                fontSize: 10.0.spMin, // reduced font size
                color: const Color(0xFF9CA3AF),
              ),
              children: <InlineSpan>[
                ClickableTextSpan(
                  text: 'Terms',
                  onTap: () => _onPressed(context),
                  style: Work4MeTextStyle.caption1Regular.copyWith(
                    fontSize: 10.0.spMin, // reduced font size
                    fontWeight: FontWeight.w600,
                    color: epicBlue,
                  ),
                ),
                const TextSpan(text: ' and '),
                ClickableTextSpan(
                  text: 'Privacy Policy',
                  onTap: () => _onPressed(
                    context,
                    privacyPolicyUrl,
                    'Privacy Policy',
                  ),
                  style: Work4MeTextStyle.caption1Regular.copyWith(
                    fontSize: 10.0.spMin, // reduced font size
                    fontWeight: FontWeight.w600,
                    color: epicBlue,
                  ),
                ),
                const TextSpan(text: '.'),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class ClickableTextSpan extends WidgetSpan {
  ClickableTextSpan({
    required String text,
    VoidCallback? onTap,
    TextStyle? style,
    Alignment alignment = Alignment.center,
  }) : super(
          alignment: PlaceholderAlignment.middle,
          child: _ClickableTextSpan(
            text: text,
            onTap: onTap,
            style: style,
            alignment: alignment,
          ),
        );
}

class _ClickableTextSpan extends StatelessWidget {
  const _ClickableTextSpan({
    required this.text,
    this.onTap,
    this.style,
    this.alignment,
  });

  final String text;
  final VoidCallback? onTap;
  final TextStyle? style;
  final Alignment? alignment;

  TextStyle get _style =>
      style ??
      TextStyle(
        height: 1.2,
        color: epicBlue,
        fontSize: 13.0.spMin,
        fontWeight: FontWeight.w500,
      );

  @override
  Widget build(BuildContext context) {
    return IntrinsicWidth(
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 4.0.w,
            vertical: 2.0.h,
          ),
          child: Column(
            children: <Widget>[
              Text(text, style: _style),
              Divider(height: 0, color: _style.color),
            ],
          ),
        ),
      ),
    );
  }
}

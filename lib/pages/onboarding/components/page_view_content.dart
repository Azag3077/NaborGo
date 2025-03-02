import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PageViewContent extends StatelessWidget {
  const PageViewContent({
    super.key,
    required this.imageBackgroundColor,
    required this.image,
    required this.title,
    required this.subtitle,
    required this.imageHeight,
  });

  final Color imageBackgroundColor;
  final String image;
  final String title;
  final String subtitle;
  final double imageHeight;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        SizedBox(
          height: imageHeight,
          child: Image.asset(image),
        ),
        50.0.verticalSpace,
        CustomRichText(title),
        24.0.verticalSpace,
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16.0.sp,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class CustomRichText extends StatelessWidget {
  const CustomRichText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    List<TextSpan> spans = [];
    final regex = RegExp(r'\*(.*?)\*');

    int lastMatchEnd = 0;
    for (final match in regex.allMatches(text)) {
      if (match.start > lastMatchEnd) {
        spans.add(TextSpan(text: text.substring(lastMatchEnd, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(1),
          style: TextStyle(color: const Color(0xFFF29303)),
        ),
      );
      lastMatchEnd = match.end;
    }
    // Add remaining text
    if (lastMatchEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastMatchEnd)));
    }

    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 28.0.sp,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        children: spans,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PageViewContent extends StatelessWidget {
  const PageViewContent({
    super.key,
    required this.title,
    required this.subtitle,
    required this.imageHeight,
  });

  final String title;
  final String subtitle;
  final double imageHeight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.0.w),
      child: Column(
        children: <Widget>[
          SizedBox(height: imageHeight),
          48.0.verticalSpace,
          CustomRichText(title),
          24.0.verticalSpace,
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16.0.spMin,
              color: Colors.white,
            ),
          ),
        ],
      ),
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
          style: const TextStyle(color: Color(0xFFF29303)),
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
          fontSize: 28.0.spMin,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        children: spans,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/image.dart';
import '../../../screens/media_display/page.dart';

class ImageGallery extends StatelessWidget {
  const ImageGallery(this.imageUrls, {super.key});

  final List<String> imageUrls;

  void _onMediaTap(BuildContext context, int index) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.transparent,
        pageBuilder: (context, animation, secondaryAnimation) {
          return PhotoPreviewPage(
            imageUrls: imageUrls,
            initialIndex: index,
          );
        },
        transitionDuration: const Duration(milliseconds: 800),
        reverseTransitionDuration: const Duration(milliseconds: 600),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: imageUrls.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8.0.h,
        crossAxisSpacing: 8.0.w,
      ),
      itemBuilder: (_, index) {
        final url = imageUrls.elementAt(index);
        return GestureDetector(
          onTap: () => _onMediaTap(context, index),
          child: Hero(
            tag: url,
            child: ImageLoader1(
              url,
              radius: 8.0.r,
              fit: BoxFit.cover,
            ),
          ),
        );
      },
    );
  }
}

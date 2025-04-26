import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/place_holders.dart';
import '../../../routers/app_routes.dart';
import '../../../screens/media_display/models/media.dart';
import '../../../screens/media_display/page.dart';

class ImageGallery extends StatelessWidget {
  const ImageGallery(this.imageUrls, {super.key});

  final List<String> imageUrls;

  void _onMediaTap(BuildContext context, int index) {
    final media = imageUrls.elementAt(index);

    final medias =
        imageUrls.map((m) => Media(title: m.split('/').last, path: m));
    pushNamed(
      context,
      AppRoutes.mediaDisplay.routeName,
      arguments: MediaDisplayPageArgs(
        heroTag: media,
        medias: medias.toList(),
        initialPageIndex: index,
      ),
    );

    FocusManager.instance.primaryFocus?.unfocus();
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
        return GestureDetector(
          onTap: () => _onMediaTap(context, index),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8.0.r),
            child: ImageLoader(
              imageUrls.elementAt(index),
              fit: BoxFit.cover,
            ),
          ),
        );
      },
    );
  }
}

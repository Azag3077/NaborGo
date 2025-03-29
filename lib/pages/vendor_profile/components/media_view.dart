import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/place_holders.dart';

class MediaView extends StatelessWidget {
  const MediaView(this.media, {super.key});

  final List<String> media;

  @override
  Widget build(BuildContext context) {
    if (media.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(16.0.sp),
          child: Column(
            children: <Widget>[
              SizedBox(height: 16.0.h),
              Icon(
                Icons.blinds_closed,
                color: Colors.grey.shade300,
                size: 72.0,
              ),
              const Text('No media to display'),
            ],
          ),
        ),
      );
    }

    return CustomScrollView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      slivers: <Widget>[
        SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 16.0.w,
            mainAxisSpacing: 16.0.h,
          ),
          delegate: SliverChildBuilderDelegate(
            childCount: media.length,
            (context, index) {
              final imageUrl = media.elementAt(index);

              return ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: ImageLoader(
                  imageUrl,
                  fit: BoxFit.cover,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MediaTab extends StatelessWidget {
  const MediaTab(this.medias, {super.key});

  final List<String> medias;

  @override
  Widget build(BuildContext context) {
    if (medias.isEmpty) {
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
    return const Placeholder();
  }
}

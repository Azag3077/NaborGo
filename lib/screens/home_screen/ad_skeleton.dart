import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../data/models/ad.dart';

// Lightweight skeleton shimmer replacement for the ad area
class AdSkeleton extends StatelessWidget {
  const AdSkeleton({super.key, required this.height});

  final double height;

  @override
  Widget build(final BuildContext context) {
    return Container(
      height: height,
      margin: EdgeInsets.symmetric(horizontal: 6.0.w),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16.0.r),
      ),
    );
  }
}

class AdCard extends StatelessWidget {
  const AdCard({
    super.key,
    required this.ad,
    required this.onTap,
  });

  final AdDto ad;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) {
    final Color bg = _parseHexColor(ad.backgroundColor) ?? epicBlue;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.only(left: 18.0.w),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16.0.r),
          image: DecorationImage(
            image: ExtendedNetworkImageProvider(
              ad.imageUri,
              cache: true,
            ),
            alignment: Alignment.centerRight,
            fit: BoxFit.contain,
          ),
        ),
        child: SizedBox(
          height: 140.0.h,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                ad.title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  fontSize: 12.0.spMin,
                  height: 1,
                ),
              ),

              // Subtitle line
              if ((ad.subtitle ?? '').isNotEmpty)
                Text(
                  ad.subtitle!,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontFamily: r'Georama',
                    color: Colors.white,
                    fontSize: 16.0.spMin,
                    height: 1,
                  ),
                ),

              // Optional logo
              if (ad.showLogo)
                Padding(
                  padding: EdgeInsets.only(top: 4.0.h, bottom: 2.0.h),
                  child: Image.asset(
                    Work4MeAssetsPath.logo,
                    height: 32.0.h,
                    color: Colors.white,
                  ),
                ),

              // Caption (supportive text)
              if ((ad.caption ?? '').isNotEmpty)
                Text(
                  ad.caption!,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    fontSize: 12.0.spMin,
                    height: 1,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Convert #RRGGBB or #AARRGGBB to Color
Color? _parseHexColor(final String? hex) {
  if (hex == null || hex.isEmpty) return null;
  final String raw = hex.replaceAll('#', '');
  if (raw.length == 6) {
    return Color(int.parse('FF$raw', radix: 16));
  } else if (raw.length == 8) {
    return Color(int.parse(raw, radix: 16));
  }
  return null;
}

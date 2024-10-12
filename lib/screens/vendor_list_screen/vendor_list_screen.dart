import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../models/review.dart';
import '../../models/service.dart';
import '../../routers/app_routes.dart';
import '../home_screen/components/home_service_card.dart';
import 'vendor_list_provider.dart';

class VendorListScreen extends ConsumerWidget {
  const VendorListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(vendorListScreenNotifierProvider);
    ref.read(vendorListScreenNotifierProvider.notifier);
    ModalRoute.of(context)!.settings.arguments as String;

    // Dummy data
    const about =
        'Glitz Make Up Studio is a lorem ipsum text that goes for long. '
        'Glitz Make Up Studio is a lorem ipsum text that goes for long. '
        'Glitz Make Up Studio is a lorem ipsum text that goes for long. '
        '\n\nAddress: Glitz Make Up Studio is a lorem ipsum text that.';

    final reviews = List.generate(
      5,
      (index) => Review(
        id: 'Review-$index',
        userId: 'userId',
        fullname: 'Armen Sargsyan',
        comment:
            'Great job done. Great job done. Great job done. Great job done. Great job done. Great job done. Great job done. Great job done.',
        rating: 4,
      ),
    );

    final services = List.generate(
      3,
      (index) => [
        Service(
          id: 'service1-$index',
          userId: 'userId1-$index',
          imageUrl: Work4MeAssetsPath.order,
          title: 'Glitz Makeup Studio',
          about: about,
          price: 25000,
          averageRating: 4.7,
          reviewCount: 7932,
          reviews: reviews,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        Service(
          id: 'service2-$index',
          userId: 'userId2-$index',
          imageUrl: Work4MeAssetsPath.thePainter,
          title: 'Akeem d Painter',
          about: about,
          price: 32000,
          averageRating: 4.9,
          reviewCount: 332,
          reviews: reviews,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      ],
    ).expand((element) => element);

    return Scaffold(
      appBar: AppBar(title: const Text(Work4MeText.vendorList)),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: EdgeInsets.all(8.0.sp),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.0.r),
                color: epicBlue.withOpacity(.08),
              ),
              child: Text(
                Work4MeText.vendorListSubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: epicBlue),
              ),
            ),
            SizedBox(height: 10.0.h),
            ListView.separated(
              itemCount: services.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              separatorBuilder: (_, __) => SizedBox(height: 12.0.h),
              itemBuilder: (BuildContext context, int index) {
                final service = services.elementAt(index);
                return HomeServiceCard(
                  service: service,
                  onPressed: () => pushNamed(
                    context,
                    AppRoutes.vendorProfile.routeName,
                    arguments: service,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

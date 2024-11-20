import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/error_widget.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../models/review.dart';
import '../../models/service.dart';
import '../../routers/app_routes.dart';
import '../home_screen/components/home_service_card.dart';
import 'vendor_list_provider.dart';

class VendorListScreen extends ConsumerWidget {
  const VendorListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serviceId = ModalRoute.of(context)!.settings.arguments as int;
    final state = ref.watch(vendorListFutureNotifierProvider(serviceId));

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
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.0.w),
        child: state.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object error, StackTrace stackTrace) {
            return FutureErrorWidget(
              error: error,
              stackTrace: stackTrace,
              actionCallback: () =>
                  ref.refresh(vendorListFutureNotifierProvider(serviceId)),
            );
          },
          data: (data) {
            if (data.vendorServices.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0.sp),
                  child: Column(
                    children: <Widget>[
                      const SizedBox(height: 64.0),
                      Icon(
                        Icons.blinds_closed,
                        color: Colors.grey.shade300,
                        size: 96.0,
                      ),
                      Text(
                        'Nothing found',
                        style: Work4MeTextStyle.subHeadLine,
                      ),
                      const Text(
                        'We found no near by vendor for this service. '
                        'Please check back later.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }
            return CustomScrollView(
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Container(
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
                ),
                SliverToBoxAdapter(child: SizedBox(height: 10.0.h)),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    childCount: services.length,
                    (context, index) {
                      final service = services.elementAt(index);
                      return Padding(
                        padding: EdgeInsets.only(top: index == 0 ? 0 : 12.0.h),
                        child: HomeServiceCard(
                          service: service,
                          onPressed: () => pushNamed(
                            context,
                            AppRoutes.vendorProfile.routeName,
                            arguments: service,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

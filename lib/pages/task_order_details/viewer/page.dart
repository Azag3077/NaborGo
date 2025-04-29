import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../core/extensions/num.dart';
import '../../../data/models/feed.dart';
import '../../../screens/chat/components/profile_image.dart';
import '../../../screens/image_viewer/provider.dart';
import '../components/gallery.dart';
import 'provider.dart';

class ViewerTaskOrderDetailPage extends ConsumerWidget {
  const ViewerTaskOrderDetailPage(this.details, {super.key});

  final TaskDetails details;

  Widget _buildTitleText(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.0.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 16.0.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.0.h),
      child: Row(
        children: <Widget>[
          Icon(
            icon,
            size: 20.0.sp,
            color: Colors.blueGrey,
          ),
          SizedBox(width: 10.0.w),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 14.0.sp,
              color: Colors.blueGrey.shade700,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14.0.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(viewerTaskOrderDetailPageProvider);
    final distance = details.distanceAwayInMetres?.formatDistance();

    return Scaffold(
      appBar: AppBar(title: const Text('Task Details')),
      body: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: 16.0.w,
                vertical: 16.0.h,
              ),
              children: <Widget>[
                _buildTitleText('Poster Details'),
                Container(
                  padding: EdgeInsets.all(12.0.sp),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.grey.shade100,
                        blurRadius: 3.0,
                        spreadRadius: 1.0,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    spacing: 8.0.w,
                    children: <Widget>[
                      ProfileImage(
                        imageUrl: details.customerPhotoFileUri,
                        dimension: 56.0.w,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              details.customerName,
                              style: TextStyle(
                                fontSize: 18.0.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF0E0E0E),
                              ),
                            ),
                            Text(
                              'Posted: '
                              '${details.createdOn.timeAgo1()}'
                              '${distance != null ? ' | $distance' : ''}',
                              style: TextStyle(
                                fontSize: 12.0.sp,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF848484),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10.0,
                          vertical: 4.0,
                        ),
                        decoration: BoxDecoration(
                          color: tileIconBgColor,
                          borderRadius: BorderRadius.circular(23.0),
                        ),
                        child: Text(
                          'Active',
                          style: TextStyle(
                            color: epicBlue,
                            fontWeight: FontWeight.w400,
                            fontSize: 12.0.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Divider(height: 32.0.h),

                /// 📋 Request Details
                _buildTitleText('Request Details'),
                Text(
                  details.title,
                  style: TextStyle(
                    fontSize: 14.0.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (details.content != null)
                  Text(
                    details.content!,
                    style: TextStyle(
                      fontSize: 14.0.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                SizedBox(height: 8.0.h),

                if (details.address != null)
                  _buildInfoTile(
                    Icons.location_on_outlined,
                    'Address',
                    details.address!,
                  ),
                if (distance != null)
                  _buildInfoTile(Icons.map_outlined, 'Distance', distance),
                if (details.price != null)
                  _buildInfoTile(
                    Icons.monetization_on_outlined,
                    'Price',
                    details.price!.toPrice(),
                  ),

                // 🖼 Attached Images
                if (details.fileUris.isNotEmpty) ...[
                  const Divider(),
                  SizedBox(height: 8.0.h),
                  _buildTitleText('Attached Images'),
                  SizedBox(height: 2.0.h),
                  ImageGallery(details.fileUris),
                ],

                /// ✅ Task Status (If accepted)
                // if (isAccepted && acceptedDate != null && status != null) ...[
                //   SizedBox(height: 24.0.sp),
                //   const Divider(),
                //   _buildTitleText('Task Status'),
                //   SizedBox(height: 2.0.h),
                //   _buildInfoTile(Icons.date_range, 'Accepted On', acceptedDate!),
                //   _buildInfoTile(Icons.info_outline, 'Status', status!),
                // ],

                SizedBox(height: 100.0.h),
              ],
            ),
          ),

          /// ☑️ Accept Button
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: () => notifier.onPostOffer(context, details),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: epicBlue,
                padding: EdgeInsets.symmetric(vertical: 14.0.h),
              ),
              child: const Text('Offer help'),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../data/models/feed.dart';
import '../components/card.dart';
import '../components/gallery.dart';

class OwnerTaskOrderDetailPage extends StatelessWidget {
  const OwnerTaskOrderDetailPage(this.details, {super.key});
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: <Widget>[
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.0.w),
              children: <Widget>[
                /// 📋 Request Details
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    _buildTitleText('Request Details'),
                    IconButton(
                      onPressed: () {},
                      style: IconButton.styleFrom(
                        backgroundColor: tileColor,
                        foregroundColor: epicBlue,
                        minimumSize: Size.zero,
                        iconSize: 16.0.sp,
                      ),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ],
                ),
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

                /// 🖼 Attached Images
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

                if (true) ...[
                  SizedBox(height: 12.0.h),
                  const Divider(),
                  SizedBox(height: 16.0.h),
                  _buildTitleText('Interested helpers (23)'),
                  ListView.separated(
                    itemCount: 23,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    separatorBuilder: (context, int index) =>
                        12.0.verticalSpace,
                    itemBuilder: (context, int index) {
                      return RequestCard(
                        username: 'John Doe',
                        userImage: 'https://i.pravatar.cc/150?img=$index',
                        createdAt:
                            DateTime.now().subtract(const Duration(hours: 3)),
                        address: r'23 Allen Avenue, Ikeja, Lagos',
                        distance: 3.5,
                        price: 235000,
                        description: 'I need someone to deliver a food '
                            r'package from Ikeja to Lekki urgently. Please reach '
                            'out to me first before attempting to start the order.',
                        onReject: () {},
                        onAccept: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Request accepted!')),
                          );
                        },
                      );
                    },
                  ),
                ],

                SizedBox(height: 100.0.h),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

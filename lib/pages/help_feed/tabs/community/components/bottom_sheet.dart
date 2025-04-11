import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/spinner.dart';

class FeedMoreOptionsBottomSheetContent extends StatelessWidget {
  const FeedMoreOptionsBottomSheetContent({
    super.key,
    required this.onReport,
  });

  final VoidCallback onReport;

  Widget _buildListTile({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon),
      title: Text(text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 16.0.w,
        vertical: 24.0.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _buildListTile(
            icon: CupertinoIcons.exclamationmark_octagon,
            text: 'Report as spam',
            onTap: onReport,
          ),
        ],
      ),
    );
  }
}

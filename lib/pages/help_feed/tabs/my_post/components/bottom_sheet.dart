import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/spinner.dart';
import '../../../../../routers/router.dart';

class UserFeedMoreOptionsBottomSheetContent extends StatelessWidget {
  const UserFeedMoreOptionsBottomSheetContent({
    super.key,
    required this.canEdit,
  });

  final bool canEdit;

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
    return BlurryBackground(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 16.0.w,
          vertical: 24.0.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _buildListTile(
              icon: Icons.share_outlined,
              text: 'Share post',
              onTap: () => pop(context, 0),
            ),
            if (canEdit)
            _buildListTile(
              icon: Icons.edit,
              text: 'Edit post',
              onTap: () => pop(context, 1),
            ),
            if (canEdit)
            _buildListTile(
              icon: CupertinoIcons.trash,
              text: 'Delete post',
              onTap: () => pop(context, 2),
            ),
          ],
        ),
      ),
    );
  }
}

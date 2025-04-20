import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/spinner.dart';

class UserFeedMoreOptionsBottomSheetContent extends StatelessWidget {
  const UserFeedMoreOptionsBottomSheetContent({
    super.key,
    required this.onShare,
    required this.onEdit,
    required this.onDelete,
  });

  final VoidCallback onShare;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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
              onTap: onShare,
            ),
            _buildListTile(
              icon: Icons.edit,
              text: 'Edit post',
              onTap: onEdit,
            ),
            _buildListTile(
              icon: CupertinoIcons.trash,
              text: 'Delete post',
              onTap: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

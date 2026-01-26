import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../routers/router.dart';
import '../../../../constants/color_constants.dart';

enum PostAction {
  share,
  edit,
  delete,
  report,
  block,
}

class _ListTile extends StatelessWidget {
  const _ListTile({
    super.key,
    required this.onTap,
    required this.text,
    this.iconData,
    this.fgColor,
    this.icon,
  });

  final VoidCallback onTap;
  final String text;
  final IconData? iconData;
  final Color? fgColor;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: icon ?? Icon(iconData, size: 20.0.sp),
      title: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: fgColor ?? Colors.black.withValues(alpha: .7),
          fontSize: 15.0.spMin,
        ),
      ),
      iconColor: fgColor,
      textColor: fgColor,
      visualDensity: VisualDensity.compact,
    );
  }
}

class PostMoreOptionsBottomSheetContent extends StatelessWidget {
  const PostMoreOptionsBottomSheetContent({
    super.key,
    required this.isOwner,
    required this.showEditOffer,
  });

  final bool isOwner;
  final bool showEditOffer;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (!showEditOffer)
            _ListTile(
              key: const ValueKey(PostAction.share),
              icon: Transform.flip(
                flipX: true,
                child: const Icon(CupertinoIcons.reply, size: 20),
              ),
              text: 'Share post',
              onTap: () => pop(context, PostAction.share),
            ),
          if (isOwner) ...[
            _ListTile(
              key: const ValueKey(PostAction.edit),
              iconData: Icons.drive_file_rename_outline,
              text: 'Edit post',
              onTap: () => pop(context, PostAction.edit),
            ),
            _ListTile(
              key: const ValueKey(PostAction.delete),
              iconData: CupertinoIcons.trash,
              text: 'Delete post',
              fgColor: pryRed,
              onTap: () => pop(context, PostAction.delete),
            ),
          ] else ...[
            if (showEditOffer)
              _ListTile(
                key: const ValueKey(PostAction.edit),
                iconData: Icons.drive_file_rename_outline,
                text: 'Edit offer',
                onTap: () => pop(context, PostAction.edit),
              ),
            _ListTile(
              key: const ValueKey(PostAction.report),
              iconData: CupertinoIcons.exclamationmark_octagon,
              text: 'Report as spam',
              onTap: () => pop(context, PostAction.report),
            ),
            _ListTile(
              key: const ValueKey(PostAction.block),
              iconData: Icons.block,
              text: 'Block',
              fgColor: pryRed,
              onTap: () => pop(context, PostAction.block),
            ),
            if (showEditOffer)
              _ListTile(
                key: const ValueKey(PostAction.delete),
                iconData: CupertinoIcons.trash,
                text: 'Delete offer',
                fgColor: pryRed,
                onTap: () => pop(context, PostAction.delete),
              ),
          ],
          16.0.verticalSpace,
        ],
      ),
    );
  }
}

class ReportAsSpamBottomSheetContent extends StatelessWidget {
  const ReportAsSpamBottomSheetContent({super.key});

  TextStyle get _style => TextStyle(
        color: const Color(0xFF0E0E0E),
        fontWeight: FontWeight.w400,
        fontSize: 16.0.spMin,
      );

  Widget _buildListTile({
    required String text,
    TextStyle? style,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      title: Text(text, style: style ?? _style),
      visualDensity: const VisualDensity(
        horizontal: -4.0,
        vertical: -4.0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'Report Post',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 20.0.spMin,
            ),
          ),
          14.0.verticalSpace,
          Text(
            'Why are you reporting this post?',
            style: _style.copyWith(fontSize: 12.0.spMin),
          ),
          4.0.verticalSpace,
          Text(
            'Your report is anonymous.',
            style: _style.copyWith(
              fontSize: 10.0.spMin,
              color: const Color(0xFF66636A),
            ),
          ),
          16.0.verticalSpace,
          _buildListTile(
            text: 'Scam, fraud or spam',
            onTap: () => pop(context, 0),
          ),
          _buildListTile(
            text: 'This post is misleading',
            onTap: () => pop(context, 1),
          ),
          _buildListTile(
            text: 'Others',
            onTap: () => pop(context, 2),
          ),
          _buildListTile(
            text: 'Undo',
            onTap: () => pop(context, -1),
            style: _style.copyWith(color: const Color(0xFF8D8A90)),
          ),
          16.0.verticalSpace,
        ],
      ),
    );
  }
}

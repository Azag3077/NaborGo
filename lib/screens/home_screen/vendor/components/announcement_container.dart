import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../constants/color_constants.dart';
import '../../../../constants/text_constants.dart';
import '../../../../constants/text_style_constants.dart';
import '../../../../data/models/documents.dart';
import '../../../../pages/order_details/regular/components/banner.dart';
import '../../document_approval_seen_storage.dart';

/// Announcement container now handles three cases:
/// - Account approved (transient banner shown when recent or unseen)
/// - Documents under review (all uploaded, status = Created)
/// - Documents rejected (status = Rejected)
class AnnouncementContainer extends StatefulWidget {
  const AnnouncementContainer({
    super.key,
    this.doc,
    this.isDocumentVerified = false,
    required this.onPressed,
    required this.userId,
  });

  final Document? doc;
  final bool isDocumentVerified;
  final VoidCallback onPressed;
  final String userId;

  @override
  State<AnnouncementContainer> createState() => _AnnouncementContainerState();
}

class _AnnouncementContainerState extends State<AnnouncementContainer> {
  bool _hasSeenApproval = false;
  bool _checkedSeen = false;

  @override
  void initState() {
    super.initState();
    _loadSeenFlag();
  }

  Future<void> _loadSeenFlag() async {
    final seen = await DocumentApprovalSeenStorage.hasSeen(widget.userId);
    if (mounted) {
      setState(() {
        _hasSeenApproval = seen;
        _checkedSeen = true;
      });
    }
  }

  Future<void> _markSeen() async {
    await DocumentApprovalSeenStorage.markSeen(widget.userId);
    if (mounted) {
      setState(() {
        _hasSeenApproval = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.doc;
    final isVerifiedFromProfile = widget.isDocumentVerified;

    // If verified from profile, treat as approved regardless of doc payload.
    if (isVerifiedFromProfile) {
      return const SizedBox.shrink();
    }

    // If doc is null and not verified from profile, user hasn't started verification.
    final bool notStarted = doc == null;

    final bool allUploaded = (doc?.isIdDocUploaded == true) &&
        (doc?.isPhotoFileUploaded == true) &&
        (doc?.isBvnUploaded == true);

    final bool isPendingReview = allUploaded && (doc?.status.isCreated == true);
    final bool isRejected = doc?.status.isRejected == true;
    final bool isApproved = doc?.status.isApproved == true;

    // If approved, show a transient approval banner only when unseen or
    // the updatedOn timestamp is within the last 5 minutes.
    if (isApproved && _checkedSeen) {
      final updatedOn = doc?.updatedOn;
      final bool recentlyUpdated = updatedOn != null &&
          DateTime.now().difference(updatedOn).inMinutes < 5;

      if (!_hasSeenApproval || recentlyUpdated) {
        return AnimatedAlertBanner(
          borderRadius: BorderRadius.circular(12.0.r),
          child: MaterialButton(
            onPressed: () async {
              await _markSeen();
            },
            elevation: 0,
            highlightElevation: 0,
            color: announcementBGColor,
            padding: EdgeInsets.symmetric(
              horizontal: 12.0.w,
              vertical: 8.0.h,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0.r),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Account approved',
                        style: Work4MeTextStyle.body2SemiBold,
                      ),
                      Text(
                        'Your account is approved. You will now be visible to customers and ready to start receiving orders.',
                        style: Work4MeTextStyle.caption2Regular,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.0.w),
                Container(
                  padding: EdgeInsets.all(6.0.sp),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: epicBlue,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    color: Colors.white,
                    size: 20.0.sp,
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }

    // Default pending/rejected/announcement behavior
    return AnimatedAlertBanner(
      borderRadius: BorderRadius.circular(12.0.r),
      child: MaterialButton(
        onPressed: widget.onPressed,
        elevation: 0,
        highlightElevation: 0,
        color: announcementBGColor,
        padding: EdgeInsets.symmetric(
          horizontal: 12.0.w,
          vertical: 8.0.h,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0.r),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    notStarted
                        ? 'Verify your identity'
                        : isRejected
                            ? 'Documents rejected'
                            : isPendingReview
                                ? 'Documents under review'
                                : 'Complete verification',
                    style: Work4MeTextStyle.body2SemiBold,
                  ),
                  Text(
                    notStarted
                        ? 'Complete identity verification to receive orders and get paid. Takes less than 2 minutes.'
                        : isRejected
                            ? 'Some of your documents were rejected. Please re-upload them to continue.'
                            : isPendingReview
                                ? 'Your documents have been uploaded and are being reviewed. We will notify you when the review is complete.'
                                : 'Please complete your document uploads to submit for review.',
                    style: Work4MeTextStyle.caption2Regular,
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.0.w),
            Container(
              padding: EdgeInsets.all(6.0.sp),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: epicBlue,
              ),
              child: Icon(
                Icons.arrow_forward,
                color: Colors.white,
                size: 20.0.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

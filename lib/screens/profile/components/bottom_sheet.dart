import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/bottom_sheet_layout.dart';
import '../../../components/buttons.dart';
import '../../../constants/text_constants.dart';

class ContactBottomSheet extends StatelessWidget {
  const ContactBottomSheet({
    super.key,
    required this.onInAppCall,
    required this.onDialNumber,
  });

  final VoidCallback onInAppCall;
  final VoidCallback onDialNumber;

  @override
  Widget build(BuildContext context) {
    return BottomSheetLayout(
      title: Work4MeText.contactSupport1,
      bottomPadding: 0,
      content: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: <Widget>[
            Expanded(
              child: CustomOutlinedButton(
                text: Work4MeText.inAppCall,
                onPressed: onInAppCall,
              ),
            ),
            SizedBox(width: 16.0.w),
            Expanded(
              child: CustomOutlinedButton(
                text: Work4MeText.dialNumber,
                onPressed: onDialNumber,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

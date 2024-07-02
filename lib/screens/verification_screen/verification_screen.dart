import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:work4me_mobile/constants/asset_path.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.0.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Verification',
                    style: TextStyle(
                        fontSize: 24,
                        fontFamily: Work4MeAssetsPath.work4MeFont),
                  ),
                  Text('Enter your details to get started'),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                minimumSize: Size.fromHeight(48.0.h),
                backgroundColor: Colors.amberAccent,
              ),
              child: const Text('Submit'),
            ),
            SizedBox(height: 32.0.h),
          ],
        ),
      ),
    );
  }
}

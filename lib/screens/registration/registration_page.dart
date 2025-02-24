import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
import '../../components/page_indicator.dart';
import '../../components/text_fields.dart';
import '../../data/enums.dart';
import 'customer/screen.dart';
import 'vendor/screen.dart';

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  static const routeName = 'registration';

  @override
  Widget build(BuildContext context) {
    return const Dummy();
    return Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? child) {
        final role = ModalRoute.of(context)!.settings.arguments as Role;

        if (role == Role.customer) {
          return const CustomerRegistrationScreen();
        }
        return const VendorRegistrationScreen();
      },
    );
  }
}

class Dummy extends StatelessWidget {
  const Dummy({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Add your email'),
            PageIndicator(
              length: 6,
              currentIndex: 0,
              inactiveColor: Color(0xFFD3D2D4),
            ),
          ],
        ),
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: Padding(
        padding: EdgeInsets.all(24.0.sp),
        child: Column(
          children: <Widget>[
            CustomTextFormField(
              hintText: 'Email',
            ),
            CustomFilledButton(
              text: 'Create an account',
              radius: 12.0.r,
            ),
          ],
        ),
      ),
    );
  }
}

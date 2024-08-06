import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../utils/enums.dart';
import '../../utils/providers.dart';
import '../customer_registration_screen/screen.dart';
import 'vendor_registration_screen.dart';

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? child) {
        final userType = ref.read(userTypeStateProvider)!;

        switch (userType) {
          case UserType.customer:
            return CustomerRegistrationScreen();
          case UserType.vendor:
            return const VendorRegistrationScreen();
        }
      },
    );
  }
}

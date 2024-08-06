import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../utils/enums.dart';
import '../../utils/providers.dart';
import 'screens/customer_profile.dart';
import 'screens/vendor_profile.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? child) {
        final userType = ref.read(userTypeStateProvider)!;

        switch (userType) {
          case UserType.customer:
            return const CustomerProfileScreen();
          case UserType.vendor:
            return const VendorProfileScreen();
        }
      },
    );
  }
}

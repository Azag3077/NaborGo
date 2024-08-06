import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../utils/enums.dart';
import '../../utils/providers.dart';
import 'customer_profile.dart';
import 'vendor_profile.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? child) {
        final userType = ref.read(userTypeStateProvider)!;

        print(userType);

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

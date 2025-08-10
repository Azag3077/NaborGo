import 'package:flutter/material.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';
import 'customer/tab_view_page.dart';
import 'vendor/tab_view_page.dart';

/// Single-tab Orders page (no TabBar).
/// Shows one unified list. We feed the "All" tab status into the
/// existing Customer/Vendor tab views so you don’t have to rewrite pagination.
class OrdersPage extends StatelessWidget {
  const OrdersPage({
    super.key,
    required this.isCustomer,
  });

  final bool isCustomer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          Work4MeText.myOrders,
          style: Work4MeTextStyle.h6SemiBold.copyWith(color: blackText),
        ),
      ),
      body: isCustomer
          ? const CustomerOrderTabBarView()
          : const VendorOrderTabBarView(),
    );
  }
}

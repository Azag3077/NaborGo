import 'package:flutter/material.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../data/models/vendor_orders.dart';
import 'tab_view_page.dart';

class VendorOrdersScreen extends StatelessWidget {
  const VendorOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: VendorOrderStatus.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            Work4MeText.myOrders,
            style: Work4MeTextStyle.h6SemiBold.copyWith(color: blackText),
          ),
          bottom: TabBar(
            dividerColor: Colors.transparent,
            tabs: VendorOrderStatus.values
                .map((status) => Tab(text: status.title))
                .toList(),
          ),
        ),
        body: TabBarView(
          children: VendorOrderStatus.values
              .map((status) => VendorOrderTabBarView(status))
              .toList(),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../data/enums.dart';
import 'customer/tab_view_page.dart';
import 'vendor/tab_view_page.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({
    super.key,
    required this.isCustomer,
    required this.initialIndex,
  });

  final bool isCustomer;
  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: OrderTab.values.length,
      initialIndex: initialIndex,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            Work4MeText.myOrders,
            style: Work4MeTextStyle.h6SemiBold.copyWith(color: blackText),
          ),
          bottom: TabBar(
            isScrollable: true,
            dividerColor: Colors.transparent,
            tabAlignment: TabAlignment.center,
            tabs: OrderTab.values
                .map((status) => Tab(text: status.label))
                .toList(),
          ),
        ),
        body: TabBarView(
          children: OrderTab.values
              .map((status) => isCustomer
                  ? CustomerOrderTabBarView(status)
                  : VendorOrderTabBarView(status))
              .toList(),
        ),
      ),
    );
  }
}

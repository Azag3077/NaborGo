import 'package:flutter/material.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../data/enums.dart';
import 'customer/tab_view_page.dart';
import 'vendor/tab_view_page.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage(this.currentUserIsCustomer, {super.key});

  final bool currentUserIsCustomer;

  @override
  Widget build(BuildContext context) {
    final tabs = [
      OrderTab.$Active,
      OrderTab.$Completed,
      OrderTab.$Cancelled,
    ];

    return DefaultTabController(
      length: tabs.length + 1,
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
            tabs: <Widget>[
              const Tab(text: 'All'),
              ...tabs.map((status) => Tab(text: status.label))
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[
            if (currentUserIsCustomer) ...[
              const CustomerOrderTabBarView(null),
              ...tabs.map((status) => CustomerOrderTabBarView(status))
            ] else ...[
              const VendorOrderTabBarView(null),
              ...tabs.map((status) => VendorOrderTabBarView(status))
            ],
          ],
        ),
      ),
    );
  }
}

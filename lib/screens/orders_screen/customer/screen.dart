import 'package:flutter/material.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../data/models/customer_orders.dart';
import 'tab_view_page.dart';

class CustomerOrdersScreen extends StatelessWidget {
  const CustomerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: CustomerOrderStatus.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            Work4MeText.myOrders,
            style: Work4MeTextStyle.h6SemiBold.copyWith(color: blackText),
          ),
          bottom: TabBar(
            dividerColor: Colors.transparent,
            tabs: CustomerOrderStatus.values
                .map((status) => Tab(text: status.title))
                .toList(),
          ),
        ),
        body: TabBarView(
          children: CustomerOrderStatus.values
              .map((status) => CustomerOrderTabBarView(status))
              .toList(),
        ),
      ),
    );
  }
}

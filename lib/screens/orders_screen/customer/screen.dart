import 'package:flutter/material.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../data/enums.dart';
import 'tab_view_page.dart';

class CustomerOrdersScreen extends StatelessWidget {
  const CustomerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tabs = [
      RegularOrderStatus.$Created,
      RegularOrderStatus.$Accepted,
      RegularOrderStatus.$Started,
      RegularOrderStatus.$Completed,
      RegularOrderStatus.$Cancelled,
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
            tabAlignment: TabAlignment.start,
            tabs: <Widget>[
              const Tab(text: 'All'),
              ...tabs.map((status) => Tab(text: status.label))
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[
            const CustomerOrderTabBarView(null),
            ...tabs.map((status) => CustomerOrderTabBarView(status))
          ],
        ),
      ),
    );
  }
}

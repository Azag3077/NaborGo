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
    return DefaultTabController(
      length: OrderStatus.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            Work4MeText.myOrders,
            style: Work4MeTextStyle.h6SemiBold.copyWith(color: blackText),
          ),
          bottom: TabBar(
            dividerColor: Colors.transparent,
            tabs: OrderStatus.values
                .map((status) => Tab(text: status.title))
                .toList(),
          ),
        ),
        body: TabBarView(
          children: OrderStatus.values
              .map((status) => CustomerOrderTabBarView(status))
              .toList(),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../data/models/orders.dart';
import 'tab_bar_views/completed.dart';
import 'tab_bar_views/on_going.dart';
import 'tab_bar_views/pending.dart';

class BookingScreen extends StatelessWidget {
  const BookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: OrderStatus.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            Work4MeText.myBookings,
            style: Work4MeTextStyle.h6SemiBold.copyWith(color: blackText),
          ),
          bottom: TabBar(
            dividerColor: Colors.transparent,
            tabs: OrderStatus.values
                .map((status) => Tab(text: status.title))
                .toList(),
          ),
        ),
        body: const TabBarView(
          children: <Widget>[
            PendingTabBarView(),
            OnGoingTabBarView(),
            CompletedTabBarView(),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../customer/components/home_card.dart';

class CustomerHomeLoadingShimmer extends StatelessWidget {
  const CustomerHomeLoadingShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      physics: NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          QuickRequestLoadingGrid(),
          ServiceLoadingListView(),
        ],
      ),
    );
  }
}

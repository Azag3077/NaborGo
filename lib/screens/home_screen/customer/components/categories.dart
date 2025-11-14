import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../constants/asset_path.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/text_constants.dart';
import '../../../../data/models/service.dart';
import 'home_card.dart';

class CategoriesGrid extends StatelessWidget {
  const CategoriesGrid({
    super.key,
    required this.categories,
    required this.onCategory,
    this.onMore,
  });

  final List<Service> categories;
  final ValueChanged<Service> onCategory;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    return GridView(
      shrinkWrap: true,
      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 40.0.w,
        mainAxisSpacing: 8.0.h,
        childAspectRatio: 0.7,
      ),
      children: <Widget>[
        ...categories.map(
          (service) {
              return QuickRequestCard(
              key: ValueKey<int>(service.id),
              id: service.id,
              iconUrl: service.iconUrl,
              color: service.iconBgColor,
              text: service.agentNoun,
              onPressed: () => onCategory(service),
            );
          },
        ),
        if (onMore != null)
          QuickRequestCard(
            key: const ValueKey<int>(-1),
            iconUrl: Work4MeSvgAssets.more,
            color: serviceColor8,
            text: Work4MeText.service8,
            onPressed: onMore!,
          ),
      ],
    );
  }
}

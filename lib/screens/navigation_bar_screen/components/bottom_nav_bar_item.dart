import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../constants/color_constants.dart';

class CustomBottomNavBarItem extends BottomNavigationBarItem {
  final int? badge;
  final double? dimension;

  CustomBottomNavBarItem({
    required super.label,
    required String icon,
    String? activeIcon,
    this.dimension,
    this.badge,
  }) : super(
          icon: _NavBarItem(
            badge: badge,
            icon: icon,
            color: grey,
            dimension: dimension,
          ),
          activeIcon: _NavBarItem(
            badge: badge,
            color: epicBlue,
            icon: activeIcon ?? icon,
            dimension: dimension,
          ),
        );
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    this.badge,
    required this.icon,
    required this.color,
    this.dimension,
  });

  final int? badge;
  final String icon;
  final Color color;
  final double? dimension;

  @override
  Widget build(BuildContext context) {
    return Badge(
      label: badge == null || badge! <= 0 ? null : Text('$badge'),
      isLabelVisible: badge != null && (badge ?? 0) > 0,
      child: SvgPicture.asset(
        icon,
        width: dimension ?? 24.0.w,
        height: dimension ?? 24.0.w,
        colorFilter: ColorFilter.mode(
          color,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}

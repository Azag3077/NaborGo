import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/badge.dart';
import '../../../constants/color_constants.dart';

class CustomBottomNavBarItem extends BottomNavigationBarItem {
  final int? badge;

  CustomBottomNavBarItem({
    required super.label,
    required String icon,
    String? activeIcon,
    this.badge,
  }) : super(
          icon: _NavBarItem(
            badge: badge,
            icon: icon,
            color: const Color(0xFF9CA3AF),
            isActive: false,
          ),
          activeIcon: _NavBarItem(
            badge: badge,
            color: epicBlue,
            icon: activeIcon ?? icon,
            isActive: true,
          ),
        );
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    this.badge,
    required this.icon,
    required this.color,
    required this.isActive,
  });

  final int? badge;
  final String icon;
  final Color color;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return CustomBadge(
      count: badge,
      child: SvgPicture.asset(
        icon,
        width: 25.0.w,
        height: 25.0.w,
        colorFilter: ColorFilter.mode(
          color,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}

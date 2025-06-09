import 'package:flutter/material.dart';

import '../constants/color_constants.dart';

class CustomSwitch extends StatelessWidget {
  const CustomSwitch({
    super.key,
    required this.value,
    this.onChanged,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Transform.scale(
        scale: 0.7,
        child: Switch(
          value: value,
          activeTrackColor: epicBlue,
          activeColor: whiteText,
          padding: EdgeInsets.zero,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          onChanged: onChanged ?? (_) {},
        ),
      ),
    );
  }
}

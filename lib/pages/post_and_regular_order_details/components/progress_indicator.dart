import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/animated_widgets.dart';
import '../../../constants/color_constants.dart';

class SilentlyReloadingProgressIndicator extends StatelessWidget {
  const SilentlyReloadingProgressIndicator(this.value, {super.key});

  final bool value;

  @override
  Widget build(BuildContext context) {
    return CustomAnimatedSwitcher(
      value: value,
      child: LinearProgressIndicator(
        color: epicBlue,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        minHeight: 2.0.h,
      ),
    );
  }
}

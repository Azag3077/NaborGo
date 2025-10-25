import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PasswordStrengthProgressBar extends StatelessWidget {
  const PasswordStrengthProgressBar(this.text, this.isMatch, {super.key});

  final String text;
  final bool isMatch;

  @override
  Widget build(BuildContext context) {
    final double strength = _score(text); // 0.0 - 1.0
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(top: 10.h),
      child: Row(
        children: <Widget>[
          // Strength bar
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6.r),
              child: LinearProgressIndicator(
                value: strength,
                minHeight: 8.h,
                backgroundColor:
                    Theme.of(context).dividerColor.withOpacity(0.4),
                color: _colorForStrength(scheme, strength),
              ),
            ),
          ),
          8.0.horizontalSpace,
          // Match indicator
          Icon(
            isMatch ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 18.r,
            color:
                isMatch ? scheme.primary : Theme.of(context).dividerColor,
          ),
        ],
      ),
    );
  }

  static double _score(String password) {
    if (password.isEmpty) return 0.0;
    int score = 0;
    if (password.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;
    return (score / 4).clamp(0, 1).toDouble();
  }

  static Color _colorForStrength(ColorScheme scheme, double strength) {
    if (strength < 0.25) return Colors.redAccent;
    if (strength < 0.5) return Colors.orangeAccent;
    if (strength < 0.75) return Colors.amber;
    return scheme.primary;
  }
}

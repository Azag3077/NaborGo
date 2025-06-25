import 'package:flutter/material.dart';

class CustomPopupMenuItem extends PopupMenuItem<String> {
  CustomPopupMenuItem({
    super.key,
    required IconData iconData,
    required String text,
    Color? iconColor,
    Color? textColor,
    super.enabled,
    super.onTap,
  }) : super(
          child: Row(
            children: <Widget>[
              Icon(
                iconData,
                size: 20.0,
                color: iconColor ?? Colors.blueGrey.shade600,
              ),
              const SizedBox(width: 8.0),
              Text(
                text,
                style: TextStyle(
                  color: textColor?.withValues(alpha: enabled ? 1.0 : .4),
                ),
              ),
            ],
          ),
        );
}

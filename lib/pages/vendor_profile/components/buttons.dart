import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../core/extensions/num_duration.dart';

class SelectionOutlinedButton<T> extends StatelessWidget {
  SelectionOutlinedButton({
    super.key,
    this.selected,
    this.prefixIcon,
    required this.hintText,
    this.items = const [],
    required this.onSelected,
    required this.itemBuilder,
  });

  final T? selected;
  final String hintText;
  final Widget? prefixIcon;
  final List<T> items;
  final ValueChanged<T> onSelected;
  final Widget Function(T) itemBuilder;

  final _isOpenedValueNotifier = ValueNotifier<bool>(false);

  void _onOpened() =>
      _isOpenedValueNotifier.value = !_isOpenedValueNotifier.value;

  void _onCanceled() =>
      _isOpenedValueNotifier.value = !_isOpenedValueNotifier.value;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return PopupMenuButton<T>(
          onOpened: _onOpened,
          onCanceled: _onCanceled,
          offset: Offset(0, -172.0.h),
          position: PopupMenuPosition.under,
          // constraints: BoxConstraints(minWidth: constraints.maxWidth),
          color: Colors.white,
          itemBuilder: (BuildContext context) {
            return items.map(
              (item) {
                return PopupMenuItem<T>(
                  key: ValueKey<T>(item),
                  onTap: () => onSelected(item),
                  child: itemBuilder(item),
                );
              },
            ).toList();
          },
          child: ValueListenableBuilder(
            valueListenable: _isOpenedValueNotifier,
            builder: (_, bool isExpanded, __) {
              return Container(
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6.0.r),
                  border: Border.all(
                    color: isExpanded ? epicBlue : Colors.grey.shade300,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  spacing: 8.0.w,
                  children: <Widget>[
                    if (prefixIcon != null) prefixIcon!,
                    if (selected != null)
                      Expanded(child: itemBuilder(selected as T))
                    // Expanded(
                    //   child: Text(
                    //     textBuilder(selected as T),
                    //     style: Theme.of(context).textTheme.bodyMedium,
                    //   ),
                    // )
                    else
                      Expanded(
                        child: Text(
                          hintText,
                          style: TextStyle(
                            color: Colors.grey.shade800,
                            fontWeight: FontWeight.w400,
                            fontSize: 14.0.spMin,
                          ),
                        ),
                      ),
                    const SizedBox(width: 8.0),
                    AnimatedRotation(
                      turns: isExpanded ? 0.0 : -.25,
                      duration: 300.ms,
                      child: Icon(
                        Icons.expand_more,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

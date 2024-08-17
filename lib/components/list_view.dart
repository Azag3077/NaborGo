import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../routers/router.dart';
import 'bottom_sheet_layout.dart';

class ListViewBottomSheet<T> extends ConsumerWidget {
  const ListViewBottomSheet({
    super.key,
    required this.title,
    required this.itemsAsyncValue,
    required this.onSelected,
    this.textBuilder,
    required this.initialValue,
  });

  final String title;

  final FutureProvider<List<T>> itemsAsyncValue;
  final ValueChanged<T> onSelected;
  final String Function(T t)? textBuilder;
  final T? initialValue;

  Widget _buildSpinner() {
    return Container(
      height: 200.0.h,
      padding: EdgeInsets.all(50.0.sp),
      child: Center(
        child: CircularProgressIndicator(
          backgroundColor: epicBlue,
          color: epicBlueSecondary,
          strokeWidth: 3,
        ),
      ),
    );
  }

  Widget _buildNoItemLayout() {
    return Container(
      height: 200.0.h,
      padding: EdgeInsets.all(50.0.sp),
      alignment: Alignment.center,
      child: const Text('No item to select from'),
    );
  }

  Widget _buildError(Object obj, StackTrace stackTrace) {
    return Container(
      height: 200.0.h,
      alignment: Alignment.center,
      padding: EdgeInsets.all(50.0.sp),
      child: const Text(
        'An error occurred while fetching the data. '
        'Please try again',
      ),
    );
  }

  void _onSelected(BuildContext context, T item) {
    onSelected.call(item);
    pop(context);
  }

  Widget _buildItems(List<T> items) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: items.length,
      itemBuilder: (BuildContext context, int index) {
        final item = items.elementAt(index);
        return ListTile(
          onTap: () => _onSelected(context, item),
          title: textBuilder == null
              ? Text(item as String)
              : Text(textBuilder!.call(item)),
          trailing: IgnorePointer(
            child: Radio(
              value: item,
              groupValue: initialValue,
              onChanged: (_) {},
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BottomSheetLayout(
      title: title,
      contentPadding: EdgeInsets.symmetric(horizontal: 8.0.w),
      content: ref.watch(itemsAsyncValue).when(
            data: (items) {
              if (items.isEmpty) {
                return _buildNoItemLayout();
              }
              return _buildItems(items);
            },
            error: _buildError,
            loading: _buildSpinner,
          ),
    );
  }
}

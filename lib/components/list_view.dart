import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../routers/router.dart';
import 'bottom_sheet_layout.dart';
import 'network_error_widget.dart';

class AsyncListViewBottomSheet<T> extends ConsumerWidget {
  const AsyncListViewBottomSheet({
    super.key,
    required this.title,
    required this.provider,
    required this.textBuilder,
    required this.isSelected,
    required this.filterItems,
    this.sort,
  });

  final String title;
  final FutureProvider<List<T>> provider;
  final String Function(T) textBuilder;
  final bool Function(T) isSelected;
  final bool Function(T, String) filterItems;
  final int Function(T a, T b)? sort;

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0.w),
            child: Column(
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 20.0.sp,
                      ),
                    ),
                    CloseButton(
                      onPressed: () => pop(context),
                      style: IconButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        backgroundColor: Colors.grey.shade100,
                        iconSize: 20.0.sp,
                      ),
                    ),
                  ],
                ),
                16.0.verticalSpace,
                TextField(
                  onChanged: (value) =>
                  ref.read(_searchStateProvider.notifier).state = value,
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      CupertinoIcons.search,
                      color: Colors.grey.shade600,
                    ),
                    prefixIconConstraints: BoxConstraints(minWidth: 48.0.w),
                    hintText: 'Search by name...',
                    hintStyle: TextStyle(
                      fontSize: 14.0.sp,
                      fontWeight: FontWeight.normal,
                    ),
                    contentPadding: EdgeInsets.zero,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0.r),
                      borderSide: BorderSide(
                        color: Theme.of(context).highlightColor,
                        width: 1.6.w,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0.r),
                      borderSide: BorderSide(
                        color: Theme.of(context).primaryColor,
                        width: 1.6.w,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: DraggableScrollableSheet(
              snap: true,
              expand: false,
              minChildSize: 0.5,
              shouldCloseOnMinExtent: false,
              builder: (_, ScrollController scrollController) {
                return ref.watch(provider).when(
                  loading: _buildSpinner,
                  error: (error, stackTrace) {
                    return NetworkErrorWidget(
                      error: error,
                      stackTrace: stackTrace,
                      actionCallback: () => ref.refresh(provider),
                    );
                  },
                  data: (data) {
                    final search = ref.watch(_searchStateProvider).trim();
                    final items =
                    data.where((e) => filterItems(e, search)).toList();

                    if (sort != null) items.sort(sort);

                    if (items.isEmpty) return _buildNoItemLayout();

                    return ListView.builder(
                      itemCount: items.length,
                      controller: scrollController,
                      padding: EdgeInsets.symmetric(vertical: 8.0.h),
                      itemBuilder: (BuildContext context, int index) {
                        final item = items.elementAt(index);

                        return ListTile(
                          key: ValueKey(item),
                          onTap: () => pop(context, item),
                          title: Text(textBuilder(item)),
                          visualDensity: VisualDensity.compact,
                          contentPadding:
                          EdgeInsets.symmetric(horizontal: 16.0.w),
                          trailing: IgnorePointer(
                            child: Checkbox(
                              value: isSelected(item),
                              onChanged: (_) {},
                              materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4.0.r),
                              ),
                              activeColor: epicBlue,
                              fillColor: isSelected(item)
                                  ? null
                                  : WidgetStateProperty.all(whiteText),
                              side: BorderSide(
                                width: 2.0.w,
                                color: textFormFieldBorderColor,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
          16.0.verticalSpace,
        ],
      ),
    );
  }
}

final _searchStateProvider = StateProvider.autoDispose<String>((_) => '');

/// Use [AsyncListViewBottomSheet] to avoid precision loss.
@Deprecated('Use [AsyncListViewBottomSheets] to avoid precision loss.')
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

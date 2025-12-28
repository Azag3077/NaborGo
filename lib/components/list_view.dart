import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../routers/router.dart';
import 'network_error_widget.dart';

class AsyncListViewBottomSheet<T> extends ConsumerWidget {
  const AsyncListViewBottomSheet({
    super.key,
    required this.title,
    required this.provider,
    required this.textBuilder,
    this.leadingBuilder,
    required this.isSelected,
    required this.filterItems,
    this.sort,
  });

  final String title;
  final FutureProvider<List<T>> provider;
  final String Function(T) textBuilder;
  final Widget Function(T)? leadingBuilder;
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
          // Drag handle
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.symmetric(vertical: 12.h),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0.w),
            child: Column(
              children: <Widget>[
                // Header with title and close button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 20.0.spMin,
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
                // Modern search field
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
                      fontSize: 14.0.spMin,
                      fontWeight: FontWeight.normal,
                      color: Colors.grey.shade500,
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0.r),
                      borderSide: BorderSide(
                        color: Colors.grey.shade200,
                        width: 1.0.w,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0.r),
                      borderSide: BorderSide(
                        color: Colors.grey.shade200,
                        width: 1.0.w,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0.r),
                      borderSide: BorderSide(
                        color: Theme.of(context).primaryColor,
                        width: 1.6.w,
                      ),
                    ),
                  ),
                ),
                16.0.verticalSpace,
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
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.0.w,
                            vertical: 8.0.h,
                          ),
                          itemBuilder: (BuildContext context, int index) {
                            final item = items.elementAt(index);
                            final selected = isSelected(item);

                            return Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => pop(context, item),
                                  borderRadius: BorderRadius.circular(12.r),
                                  child: Container(
                                    padding: EdgeInsets.all(16.w),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? epicBlue.withValues(alpha: 0.08)
                                          : Colors.grey.shade50,
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(
                                        color: selected
                                            ? epicBlue
                                            : Colors.grey.shade200,
                                        width: selected ? 2.w : 1.w,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        // Leading icon if provided
                                        if (leadingBuilder != null) ...[
                                          leadingBuilder!(item),
                                          12.horizontalSpace,
                                        ],
                                        // Item text
                                        Expanded(
                                          child: Text(
                                            textBuilder(item),
                                            style: TextStyle(
                                              fontSize: 15.0.spMin,
                                              fontWeight: FontWeight.w500,
                                              color: selected
                                                  ? epicBlue
                                                  : Colors.black
                                                      .withValues(alpha: 0.8),
                                            ),
                                          ),
                                        ),
                                        // Check mark if selected
                                        if (selected) ...[
                                          8.horizontalSpace,
                                          Icon(
                                            Icons.check_circle,
                                            color: epicBlue,
                                            size: 24.sp,
                                          ),
                                        ],
                                      ],
                                    ),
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

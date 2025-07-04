import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/network_error_widget.dart';
import '../../../../../components/scrollview.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../data/models/service.dart';
import '../../../../../data/network/api_response.dart';
import '../../../../../data/network/api_services/services.dart';
import '../../../../../providers/pagination.dart';
import '../../../../../routers/router.dart';

final _servicesFutureProvider =
    AsyncNotifierProvider<_AsyncNotifier, PaginatedResponse<Service>>(
        _AsyncNotifier.new);

class _AsyncNotifier extends PaginatedAsyncNotifier<Service> {
  final _pageSize = 20;

  @override
  Future<PaginatedResponse<Service>> fetchData({
    required int page,
    required String search,
    required CancelToken cancelToken,
  }) async {
    return await ServicesController.getAllServices(
      pageSize: _pageSize,
      pageNumber: page,
      searchTerm: search,
    );
  }
}

class ServicesBottomSheet extends ConsumerWidget {
  const ServicesBottomSheet(
    this.initialValue, {
    super.key,
  });

  final String? initialValue;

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
    final servicesAsyncValue = ref.watch(_servicesFutureProvider);
    final notifier = ref.read(_servicesFutureProvider.notifier);

    return SafeArea(
      child: Padding(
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
                        'Select your service',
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
                    onChanged: notifier.onSearchChanged,
                    onTapOutside: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    decoration: InputDecoration(
                      prefixIcon: Icon(
                        CupertinoIcons.search,
                        color: Colors.grey.shade600,
                      ),
                      prefixIconConstraints: BoxConstraints(minWidth: 48.0.w),
                      hintText: 'Search by name or description...',
                      hintStyle: const TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.normal,
                      ),
                      contentPadding: EdgeInsets.zero,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide(
                          color: Theme.of(context).highlightColor,
                          width: 1.6,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide(
                          color: Theme.of(context).primaryColor,
                          width: 1.6,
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
                  return servicesAsyncValue.when(
                    loading: _buildSpinner,
                    error: (error, stackTrace) {
                      return NetworkErrorWidget(
                        error: error,
                        stackTrace: stackTrace,
                        actionCallback: () =>
                            ref.refresh(_servicesFutureProvider),
                      );
                    },
                    data: (data) {
                      if (data.data.isEmpty) return _buildNoItemLayout();

                      return PaginatedScrollView(
                        controller: scrollController,
                        totalCount: data.totalCount,
                        data: data.data,
                        onFetch: notifier.onFetch,
                        onRefresh: notifier.onRefresh,
                        separatorGap: 0,
                        padding: EdgeInsets.symmetric(vertical: 8.0.h),
                        itemBuilder: (BuildContext context, int index) {
                          final service = data.data.elementAt(index);
                          final isSelected = initialValue == service.name;

                          return ListTile(
                            key: ValueKey(service.id),
                            onTap: () => pop(context, service),
                            title: Text(service.name),
                            visualDensity: VisualDensity.compact,
                            contentPadding:
                                EdgeInsets.symmetric(horizontal: 16.0.w),
                            trailing: IgnorePointer(
                              child: Checkbox(
                                value: isSelected,
                                onChanged: (_) {},
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4.0.r),
                                ),
                                activeColor: epicBlue,
                                fillColor: isSelected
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
      ),
    );
  }
}

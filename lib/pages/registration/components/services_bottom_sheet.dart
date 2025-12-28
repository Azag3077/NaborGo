import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/network_error_widget.dart';
import '../../../components/scrollview.dart';
import '../../../constants/color_constants.dart';
import '../../../data/models/service.dart';
import '../../../data/network/api_response.dart';
import '../../../data/network/api_services/services.dart';
import '../../../providers/pagination.dart';
import '../../../routers/router.dart';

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

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Header with drag handle
              Column(
                children: [
                  8.0.verticalSpace,
                  Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  16.0.verticalSpace,
                ],
              ),
              
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          'Select Service',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 20.0.spMin,
                            color: const Color(0xFF1A1A1A),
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
                    12.0.verticalSpace,
                    TextField(
                      onChanged: notifier.onSearchChanged,
                      onTapOutside: (_) =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          CupertinoIcons.search,
                          color: Colors.grey.shade600,
                          size: 20.sp,
                        ),
                        prefixIconConstraints: BoxConstraints(minWidth: 48.0.w),
                        hintText: 'Search services...',
                        hintStyle: TextStyle(
                          fontSize: 14.0.sp,
                          fontWeight: FontWeight.normal,
                          color: Colors.grey.shade500,
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0.r),
                          borderSide: BorderSide(
                            color: Colors.grey.shade200,
                            width: 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0.r),
                          borderSide: BorderSide(
                            color: epicBlue,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    12.0.verticalSpace,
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
                          padding: EdgeInsets.symmetric(vertical: 8.0.h, horizontal: 16.w),
                          itemBuilder: (BuildContext context, int index) {
                            final service = data.data.elementAt(index);
                            final isSelected = initialValue == service.name;

                            return Padding(
                              padding: EdgeInsets.only(bottom: 8.h),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => pop(context, service),
                                  borderRadius: BorderRadius.circular(12.r),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 14.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected 
                                          ? epicBlue.withOpacity(0.08)
                                          : Colors.grey.shade50,
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(
                                        color: isSelected 
                                            ? epicBlue
                                            : Colors.grey.shade200,
                                        width: isSelected ? 2 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 40.w,
                                          height: 40.w,
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? epicBlue
                                                : Colors.grey.shade100,
                                            borderRadius: BorderRadius.circular(10.r),
                                          ),
                                          child: Icon(
                                            Icons.work_outline_rounded,
                                            color: isSelected
                                                ? Colors.white
                                                : Colors.grey.shade600,
                                            size: 20.sp,
                                          ),
                                        ),
                                        16.0.horizontalSpace,
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                service.name,
                                                style: TextStyle(
                                                  fontSize: 15.sp,
                                                  fontWeight: isSelected 
                                                      ? FontWeight.w600 
                                                      : FontWeight.w500,
                                                  color: isSelected
                                                      ? epicBlue
                                                      : const Color(0xFF1A1A1A),
                                                ),
                                              ),
                                              if (service.description?.isNotEmpty ?? false) ...[
                                                4.0.verticalSpace,
                                                Text(
                                                  service.description!,
                                                  style: TextStyle(
                                                    fontSize: 12.sp,
                                                    color: Colors.grey.shade600,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        if (isSelected)
                                          Icon(
                                            Icons.check_circle,
                                            color: epicBlue,
                                            size: 24.sp,
                                          ),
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
        ),
      ),
    );
  }
}

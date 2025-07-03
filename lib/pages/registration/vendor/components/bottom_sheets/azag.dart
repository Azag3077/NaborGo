import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/animated_widgets.dart';
import '../../../../../components/buttons.dart';
import '../../../../../components/network_error_widget.dart';
import '../../../../../components/scrollview.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../data/models/service.dart';
import '../../../../../data/network/api_response.dart';
import '../../../../../data/network/api_services/services.dart';
import '../../../../../providers/pagination.dart';
import '../../../../../routers/router.dart';

final servicesFutureProvider =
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

final _selectedServicesStateProvider =
    StateProvider.autoDispose<Set<Service>>((_) => {});

class ServicesBottomSheet extends ConsumerStatefulWidget {
  const ServicesBottomSheet({
    super.key,
    this.initialValues = const {},
    required this.onNext,
  });

  final Set<Service> initialValues;
  final ValueChanged<Set<Service>> onNext;

  @override
  ConsumerState<ServicesBottomSheet> createState() =>
      _ServicesBottomSheetState();
}

class _ServicesBottomSheetState extends ConsumerState<ServicesBottomSheet> {
  final _chipScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => ref
        .read(_selectedServicesStateProvider.notifier)
        .state = widget.initialValues);
  }

  @override
  void dispose() {
    _chipScrollController.dispose();
    super.dispose();
  }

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

  void _onSelected(Service service) {
    ref.read(_selectedServicesStateProvider.notifier).update((list) {
      final services = {...list};
      if (services.map((e) => e.id).contains(service.id)) {
        services.removeWhere((e) => e.id == service.id);
      } else {
        services.add(service);

        if (_chipScrollController.hasClients) {
          _chipScrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
          );
        }
      }
      return {...services};
    });
  }

  @override
  Widget build(BuildContext context) {
    final servicesAsyncValue = ref.watch(servicesFutureProvider);
    final notifier = ref.read(servicesFutureProvider.notifier);
    final selectedServices = ref.watch(_selectedServicesStateProvider);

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
                CustomAnimatedSwitcher(
                  value: selectedServices.isNotEmpty,
                  child: SizedBox(
                    height: 40.0.h + 16.0.h + 8.0.h,
                    child: ListView(
                      controller: _chipScrollController,
                      padding: EdgeInsets.only(top: 16.0.h, bottom: 8.0.h),
                      scrollDirection: Axis.horizontal,
                      children: selectedServices
                          .toList()
                          .reversed
                          .toList()
                          .asMap()
                          .entries
                          .map((entry) {
                        return Padding(
                          key: ValueKey(entry.value.id),
                          padding: EdgeInsets.only(
                            left: entry.key == 0 ? 0 : 8.0.w,
                          ),
                          child: Chip(
                            label: Text(entry.value.name),
                            onDeleted: () => _onSelected(entry.value),
                          ),
                        );
                      }).toList(),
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
                      actionCallback: () => ref.refresh(servicesFutureProvider),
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
                        final isSelected = selectedServices
                            .map((e) => e.id)
                            .contains(service.id);

                        return ListTile(
                          key: ValueKey(service.id),
                          onTap: () => _onSelected(service),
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
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0.w),
            child: CustomFilledButton(
              text: 'Continue',
              onPressed: () {
                pop(context);
                widget.onNext(selectedServices);
              },
            ),
          ),
          16.0.verticalSpace,
        ],
      ),
    );
  }
}

class BanksBottomSheetContent extends ConsumerWidget {
  const BanksBottomSheetContent(this.selectedBankName, {super.key});

  final String? selectedBankName;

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
    final banksAsyncValue = ref.watch(_allBanksFutureProvider);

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
                      'Select your bank',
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
                return banksAsyncValue.when(
                  loading: _buildSpinner,
                  error: (error, stackTrace) {
                    return NetworkErrorWidget(
                      error: error,
                      stackTrace: stackTrace,
                      actionCallback: () => ref.refresh(servicesFutureProvider),
                    );
                  },
                  data: (data) {
                    final search = ref.watch(_searchStateProvider).trim();
                    final banks = data
                        .where((e) =>
                            e.name.toLowerCase().contains(search.toLowerCase()))
                        .toList();
                    banks.sort((a, b) => a.name.compareTo(b.name));

                    if (banks.isEmpty) return _buildNoItemLayout();

                    return ListView.builder(
                      itemCount: banks.length,
                      controller: scrollController,
                      padding: EdgeInsets.symmetric(vertical: 8.0.h),
                      itemBuilder: (BuildContext context, int index) {
                        final bank = banks.elementAt(index);
                        final isSelected = selectedBankName == bank.name;

                        return ListTile(
                          key: ValueKey(bank.id),
                          onTap: () => pop(context, bank.name),
                          title: Text(bank.name),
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
    );
  }
}

class Bank {
  const Bank({
    required this.id,
    required this.name,
    required this.code,
    required this.slug,
    required this.createdAt,
    required this.updatedAt,
    required this.longCode,
    required this.gateway,
    required this.payWithBank,
    required this.active,
    required this.country,
    required this.currency,
    required this.type,
    required this.isDeleted,
  });

  final int id;
  final String name;
  final String code;
  final String slug;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String longCode;
  final String gateway;
  final bool payWithBank;
  final bool active;
  final String country;
  final String currency;
  final String type;
  final bool isDeleted;

  factory Bank.fromJson(Map<String, dynamic> json) {
    return Bank(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      slug: json['slug'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      longCode: json[r'longcode'],
      gateway: json['gateway'],
      payWithBank: json['pay_with_bank'] == 1,
      active: json['active'] == 1,
      country: json['country'],
      currency: json['currency'],
      type: json['type'],
      isDeleted: json['is_deleted'] == 1,
    );
  }
}

final _searchStateProvider = StateProvider.autoDispose<String>((_) => '');

final _allBanksFutureProvider = FutureProvider<List<Bank>>((_) async {
  final str = await rootBundle.loadString('assets/jsons/banks.json');
  return (jsonDecode(str) as List).map((json) => Bank.fromJson(json)).toList();
});

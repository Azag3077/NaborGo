import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/bottom_sheet_layout.dart';
import '../../../../../components/buttons.dart';
import '../../../../../components/error_widget.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../routers/router.dart';
import '../../../../../services/models/service.dart';
import '../../../../../utils/providers.dart';

final servicesFutureProvider = FutureProvider<ServicesModel>((ref) async {
  final apiServices = await ref.read(apiServiceProvider.future);
  
  return await apiServices.services.getServices();
});


final _selectedServicesStateProvider =
    StateProvider.autoDispose<Set<Service>>((_) => {});

class AzagBottomSheet extends ConsumerStatefulWidget {
  const AzagBottomSheet({
    super.key,
    this.initialValues = const {},
    required this.onNext,
  });

  final Set<Service> initialValues;
  final ValueChanged<Set<Service>> onNext;

  @override
  ConsumerState<AzagBottomSheet> createState() => _AzagBottomSheetState();
}

class _AzagBottomSheetState extends ConsumerState<AzagBottomSheet> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) => ref
        .read(_selectedServicesStateProvider.notifier)
        .state = widget.initialValues);
    super.initState();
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
      if (services.contains(service)) {
        services.remove(service);
      } else {
        services.add(service);
      }
      return {...services};
    });
  }

  @override
  Widget build(BuildContext context) {
    final servicesAsyncValue = ref.watch(servicesFutureProvider);
    final selectedServices = ref.watch(_selectedServicesStateProvider);

    return BottomSheetLayout(
      title: 'Select Service type',
      contentPadding: EdgeInsets.symmetric(horizontal: 8.0.w),
      content: servicesAsyncValue.when(
        loading: _buildSpinner,
        error: (error, stackTrace) {
          return FutureErrorWidget(
            error: error,
            stackTrace: stackTrace,
            actionCallback: () => ref.refresh(servicesFutureProvider),
          );
        },
        data: (data) {
          if (data.services.isEmpty) _buildNoItemLayout();

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Flexible(
                child: ListView.builder(
                  itemCount: data.services.length,
                  itemBuilder: (BuildContext context, int index) {
                    final service = data.services.elementAt(index);
                    return ListTile(
                      onTap: () => _onSelected(service),
                      title: Text(service.name),
                      trailing: IgnorePointer(
                        child: Checkbox(
                          value: selectedServices.contains(service),
                          onChanged: (_) {},
                        ),
                      ),
                    );
                  },
                ),
              ),
              CustomFilledButton(
                text: 'Continue',
                onPressed: () {
                  pop(context);
                  widget.onNext(selectedServices);
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

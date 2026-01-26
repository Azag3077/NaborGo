import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../../components/network_error_widget.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../data/models/service.dart';
import '../../utils/paginated_provider.dart';
import '../../utils/providers.dart';
import 'components/cards.dart';
import 'provider.dart';

// StateProvider to store selected location address (null means use current location)
final selectedLocationAddressProvider = StateProvider<String?>((ref) => null);

// Provider that returns coordinates based on selected address or current location
// Using family to force re-computation when location changes
final selectedLocationCoordinatesProvider = FutureProvider.family
    .autoDispose<(double?, double?), String?>((ref, selectedAddress) async {
  if (selectedAddress != null && selectedAddress.isNotEmpty) {
    // User selected a custom address, geocode it to get coordinates
    try {
      final locations = await locationFromAddress(selectedAddress);
      if (locations.isNotEmpty) {
        final location = locations.first;
        return (location.latitude, location.longitude);
      }
    } catch (e) {
      debugPrint('Error geocoding address: $e');
    }
  }

  // Use current location
  final position = ref.read(positionStateProvider);
  return (position?.latitude, position?.longitude);
});

final currentLocationAddressProvider =
    FutureProvider.autoDispose<String>((ref) async {
  try {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      ),
    );

    final placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    if (placemarks.isEmpty) {
      return 'Current location';
    }

    final place = placemarks.first;
    final parts = <String>[];

    // First priority: street field (full address like "31D Sherifat Adenike Animashaun ST" or "Chevy view")
    if (place.street != null && place.street!.isNotEmpty) {
      parts.add(place.street!);
    }
    // Second priority: thoroughfare (street name)
    else if (place.thoroughfare != null && place.thoroughfare!.isNotEmpty) {
      parts.add(place.thoroughfare!);
    }
    // Third priority: subLocality
    else if (place.subLocality != null && place.subLocality!.isNotEmpty) {
      parts.add(place.subLocality!);
    }

    // Add broader area (locality) as second part
    if (place.locality != null &&
        place.locality!.isNotEmpty &&
        !parts.contains(place.locality)) {
      parts.add(place.locality!);
    }

    // Return format: "Street Name, Lekki"
    return parts.isNotEmpty ? parts.take(2).join(', ') : 'Current location';
  } on LocationServiceDisabledException {
    return 'Current location';
  } on PermissionDeniedException {
    return 'Current location';
  } catch (e, stackTrace) {
    debugPrint('Error getting location: $e');
    debugPrint('Stack trace: $stackTrace');
    return 'Current location';
  }
});

class VendorsPage extends ConsumerWidget {
  const VendorsPage({super.key});

  static const routeName = 'vendor-list';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ModalRoute.of(context)!.settings.arguments as Service;
    final id = service.id;

    final arg = (id, service.agentNoun);
    final stateAsyncValue = ref.watch(vendorsFutureNotifierProvider(arg));
    final notifier = ref.read(vendorsFutureNotifierProvider(arg).notifier);

    // Listen to address changes and trigger refresh (but don't rebuild widget)
    ref.listen<String?>(
      selectedLocationAddressProvider,
      (previous, next) {
        debugPrint(
            'DEBUG: ref.listen fired - previous: "$previous", next: "$next"');
        // Only trigger refresh if address actually changed
        if (previous != next) {
          debugPrint('DEBUG: Address changed, triggering refresh');
          notifier.onRefresh(true);
        }
      },
    );

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          // Reset location when user navigates back
          ref.read(selectedLocationAddressProvider.notifier).state = null;
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text('${service.name} service')),
        body: stateAsyncValue.when(
          loading: () {
            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 32.0.w),
                child: Column(
                  spacing: 8.0.h,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        SizedBox.square(
                          dimension: 88.0.w,
                          child: CircularProgressIndicator(
                            strokeWidth: 6.0.w,
                            backgroundColor: tileColor.withValues(alpha: .8),
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.all(12.0.w),
                          decoration: ShapeDecoration(
                            shape: const CircleBorder(),
                            color: tileColor.withValues(alpha: .5),
                            // color: Theme.of(context).colorScheme.primaryContainer,
                          ),
                          child: Icon(
                            size: 48.0.spMin,
                            Icons.pin_drop_rounded,
                            color: Colors.orange.shade600,
                          ),
                        ),
                      ],
                    ),
                    2.0.verticalSpace,
                    Text(
                      'Looking for ${service.name} service',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16.0.spMin,
                      ),
                    ),
                    Text(
                      'We are searching for nearby ${service.name} service for you...',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.0.spMin,
                        fontWeight: FontWeight.w300,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    88.0.verticalSpace,
                  ],
                ),
              ),
            );
          },
          error: (Object error, StackTrace stackTrace) {
            // Check if error is location-related
            if (error is LocationServiceDisabledException) {
              return _LocationErrorWidget(
                icon: Icons.location_off,
                title: 'Location Services Disabled',
                message:
                    'Please enable location services in your device settings to find nearby ${service.agentNounPlural}.',
                actionLabel: 'Enable Location Services',
                onAction: () async {
                  await Geolocator.openLocationSettings();
                  // Wait a bit for user to potentially enable, then retry
                  await Future.delayed(const Duration(seconds: 1));
                  notifier.onRefresh(true);
                },
              );
            }

            if (error is PermissionDeniedException) {
              return _LocationErrorWidget(
                icon: Icons.location_disabled_outlined,
                title: 'Location Permission Required',
                message:
                    'NaborGo needs location access to show you nearby ${service.agentNounPlural}. Please enable location permission in Settings.',
                actionLabel: 'Open Settings',
                onAction: () async {
                  await Geolocator.openAppSettings();
                },
              );
            }

            // Default error widget for network or other errors
            return NetworkErrorWidget(
              error: error,
              stackTrace: stackTrace,
              actionCallback: () => notifier.onRefresh(true),
            );
          },
          data: (data) {
            if (data.isEmpty) {
              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 480.0.w),
                  child: Padding(
                    padding: EdgeInsets.all(16.0.sp),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      mainAxisSize: MainAxisSize.max,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.blinds_closed,
                          color: Colors.grey.shade300,
                          size: 96.0,
                        ),
                        SizedBox(height: 16.0.h),
                        Text(
                          'Nothing found',
                          style: Work4MeTextStyle.subHeadLine,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8.0.h),
                        const Text(
                          'We found no near by vendor for this service. '
                          'Please check back later.',
                          textAlign: TextAlign.center,
                        ),
                        TextButton(
                          onPressed: () => notifier.onRefresh(true),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            final ptrId = 'vendors-screen-$id';
            final isRefreshing = stateAsyncValue.isRefreshing;
            final isPullToRefresh = ref.watch(didPullToRefreshProvider(ptrId));
            final showBottomLoadingSpinner = isRefreshing && !isPullToRefresh;

            return RefreshIndicator(
              notificationPredicate: notifier.onNotification,
              onRefresh: () => notifier.onPullToRefresh(ptrId),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.0.w,
                  vertical: 8.0.h,
                ),
                child: CustomScrollView(
                  slivers: <Widget>[
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${service.agentNounPlural} near you',
                                  style: const TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              8.0.horizontalSpace,
                              GestureDetector(
                                onTap: () => _showLocationPicker(context, ref),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.0.w,
                                    vertical: 6.0.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: epicBlue.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(16.0.r),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.my_location,
                                        size: 14.0.sp,
                                        color: epicBlue,
                                      ),
                                      4.0.horizontalSpace,
                                      Text(
                                        'Change',
                                        style: TextStyle(
                                          fontSize: 12.0.spMin,
                                          color: epicBlue,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          4.0.verticalSpace,
                          Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                size: 12.0.sp,
                                color: Colors.grey.shade500,
                              ),
                              4.0.horizontalSpace,
                              Expanded(
                                child: Consumer(
                                  builder: (context, ref, _) {
                                    final selectedAddress = ref
                                        .watch(selectedLocationAddressProvider);

                                    // If user has selected a custom location, show it
                                    if (selectedAddress != null) {
                                      return Text(
                                        selectedAddress,
                                        style: TextStyle(
                                          fontSize: 12.0.spMin,
                                          color: Colors.grey.shade600,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      );
                                    }

                                    // Otherwise show current location
                                    final addressAsync = ref
                                        .watch(currentLocationAddressProvider);
                                    return addressAsync.when(
                                      data: (address) => Text(
                                        address,
                                        style: TextStyle(
                                          fontSize: 12.0.spMin,
                                          color: Colors.grey.shade600,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      loading: () => Text(
                                        'Loading...',
                                        style: TextStyle(
                                          fontSize: 12.0.spMin,
                                          color: Colors.grey.shade600,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      error: (_, __) => Text(
                                        'Current location',
                                        style: TextStyle(
                                          fontSize: 12.0.spMin,
                                          color: Colors.grey.shade600,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SliverToBoxAdapter(child: SizedBox(height: 16.0.h)),
                    SliverPadding(
                      padding: EdgeInsets.only(bottom: 30.0.h),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          childCount:
                              data.length + (showBottomLoadingSpinner ? 1 : 0),
                          (context, index) {
                            if (index == data.length &&
                                showBottomLoadingSpinner) {
                              return Padding(
                                padding: EdgeInsets.symmetric(vertical: 16.0.h),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3.0.w,
                                    strokeCap: StrokeCap.round,
                                    backgroundColor: epicBlueSecondary,
                                    color: epicBlue,
                                  ),
                                ),
                              );
                            }

                            final vendorService = data.elementAt(index);

                            return Padding(
                              padding: EdgeInsets.only(
                                top: index == 0 ? 0 : 12.0.h,
                              ),
                              child: VendorServiceCard(
                                vendorService: vendorService,
                                onPressed: () => notifier.onVendorService(
                                  context,
                                  vendorService,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(child: SizedBox(height: 32.0.h)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

void _showLocationPicker(BuildContext context, WidgetRef ref) {
  final controller = TextEditingController();

  // Get service info to invalidate the correct provider
  final service = ModalRoute.of(context)!.settings.arguments as Service;
  final arg = (service.id, service.agentNoun);

  showDialog(
    context: context,
    builder: (context) => Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title with icon
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: epicBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    Icons.location_on,
                    color: epicBlue,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Text(
                  'Change Location',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // Input field
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Enter address or area name',
                hintStyle: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 14.sp,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: Colors.grey.shade400,
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: epicBlue, width: 2),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 14.h,
                ),
              ),
              autofocus: true,
            ),
            SizedBox(height: 16.h),

            // Use current location button
            InkWell(
              onTap: () {
                debugPrint('DEBUG: User clicked "Use Current Location"');
                ref.read(selectedLocationAddressProvider.notifier).state = null;
                debugPrint(
                    'DEBUG: Set selectedLocationAddressProvider to null');
                debugPrint('DEBUG: Invalidating vendorsFutureNotifierProvider');
                ref.invalidate(vendorsFutureNotifierProvider(arg));
                Navigator.pop(context);
              },
              borderRadius: BorderRadius.circular(12.r),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.my_location,
                      size: 20.sp,
                      color: epicBlue,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'Use Current Location',
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: epicBlue,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24.h),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final address = controller.text.trim();
                      debugPrint('DEBUG: User entered address: "$address"');
                      if (address.isNotEmpty) {
                        ref
                            .read(selectedLocationAddressProvider.notifier)
                            .state = address;
                        debugPrint(
                            'DEBUG: Set selectedLocationAddressProvider to: $address');
                        debugPrint(
                            'DEBUG: Invalidating vendorsFutureNotifierProvider');
                        ref.invalidate(vendorsFutureNotifierProvider(arg));
                      }
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: epicBlue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text(
                      'Confirm',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// A widget that displays location-related errors with an action button
class _LocationErrorWidget extends StatelessWidget {
  const _LocationErrorWidget({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.0.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon with decorative circle
            Container(
              padding: EdgeInsets.all(24.0.w),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 64.0.sp,
                color: Colors.orange.shade600,
              ),
            ),
            SizedBox(height: 24.0.h),

            // Title
            Text(
              title,
              style: TextStyle(
                fontSize: 20.0.spMin,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.0.h),

            // Message
            Text(
              message,
              style: TextStyle(
                fontSize: 15.0.spMin,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.0.h),

            // Action button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: epicBlue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16.0.h),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0.r),
                  ),
                ),
                child: Text(
                  actionLabel,
                  style: TextStyle(
                    fontSize: 16.0.spMin,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

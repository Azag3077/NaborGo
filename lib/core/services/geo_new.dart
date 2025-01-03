import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';

import '../../../components/buttons.dart';
import '../../../main.dart';
import '../../../routers/router.dart';

class NotificationHandler with WidgetsBindingObserver {
  NotificationHandler();

  Position? _position;

  final _positionStream = Geolocator.getPositionStream(
    locationSettings: const LocationSettings(distanceFilter: 100),
  );

  // Stream subscription to hold the position stream reference
  StreamSubscription<Position>? _positionStreamSubscription;

  Completer<void>? _resumeCompleter;

  /// Lifecycle event handler to detect when the app is resumed
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    print('Azag is in didChangeAppLifecycleState $state');
    if (state == AppLifecycleState.resumed && _resumeCompleter != null) {
      _resumeCompleter?.complete();
      _resumeCompleter = null;
    }

    // Handle lifecycle event where app goes to background
    if (state == AppLifecycleState.paused) {
      // Cancel the position stream when the app goes into background
      _positionStreamSubscription?.cancel();
    }
  }

  /// Stream user position if permission is granted
  Future<void> getPositionStream(
    ValueChanged<Position?> callback, [
    bool canRecall = true,
  ]) async {
    /// Check the location permission status.
    LocationPermission permission = await Geolocator.checkPermission();
    debugPrint('[Permission Check Result]: $permission');

    /// Permission not granted yet, request for it.
    if (permission == LocationPermission.denied) {
      await Future.delayed(const Duration(seconds: 1));
      permission = await Geolocator.requestPermission();
      debugPrint('[Permission Request Result]: $permission');
    }

    /// Permission has been previously requested but denied forever.
    if (permission == LocationPermission.deniedForever) {
      final context = navigatorKey.currentContext;
      if (context != null && context.mounted) {
        /// Show a dialog that asks the user if they would
        /// now like to grant the app this permission.
        final userDecision = await _showPermissionDialog(context);
        if (userDecision == true) {
          /// Start monitoring lifecycle changes
          _resumeCompleter = Completer<void>();
          WidgetsBinding.instance.addObserver(this);

          await Geolocator.openAppSettings();

          /// Wait for user to return
          await _resumeCompleter?.future;

          // Remove the observer
          WidgetsBinding.instance.removeObserver(this);

          /// Recheck permission
          if (canRecall) {
            return getPositionStream(callback, false);
          }
        }
      }
    }

    /// Permission has been granted. Start yielding.
    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      return _getPositionStream(callback);
    } else {
      return;
    }
  }

  /// Start streaming user position updates
  Future<void> _getPositionStream(ValueChanged<Position?> callback) async {
    /// Temporarily yield the user's last known position.
    debugPrint('Yielding the last known position.');
    _position = await Geolocator.getLastKnownPosition();
    callback(_position);

    /// Start yielding new user position updates.
    await for (final position in _positionStream) {
      final distance = _calculateDistance(position);
      debugPrint('Yielding an updated position. [$distance]');

      if (distance > 70) {
        _position = position;
        callback(_position);
      }
    }

    _positionStreamSubscription = _positionStream.listen((position) {
      final distance = _calculateDistance(position);
      debugPrint('Yielding an updated position. [$distance]');

      if (distance > 70) {
        _position = position;
        callback(_position);
      }
    });
  }

  void getPositionUpdatesIfPermissionIsAllowed(
      ValueChanged<Position?> callback) {}

  Stream<int> streamEverySecond() async* {
    int counter = 0;
    // Stream that emits a value every second
    await for (var _ in Stream.periodic(const Duration(seconds: 1))) {
      yield counter++; // Emit the current counter and increment it
    }
  }

  /// Show dialog to inform the user and navigate to app settings
  Future<bool?> _showPermissionDialog(BuildContext context) {
    return showDialog(
      context: context,
      builder: (ctx) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            title: const Text('Permission Required'),
            content: const Text(
              'This app needs location access to provide certain features, such as real-time navigation. '
              'Please grant location access in the app settings.',
            ),
            actions: <Widget>[
              CustomFilledButton(
                text: 'Yes, Sign me up now',
                onPressed: () => pop(ctx, true),
              ),
              SizedBox(height: 12.0.h),
              CustomOutlinedButton(
                text: 'No, do this later',
                onPressed: () => pop(ctx, false),
              ),
            ],
          ),
        );
      },
    );
  }

  double _calculateDistance(Position position) {
    return Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      _position!.latitude,
      _position!.longitude,
    );
  }

  /// Dispose method to clean up resources
  void dispose() {
    /// Cancel the position stream subscription when the handler is disposed
    _positionStreamSubscription?.cancel();

    /// Remove lifecycle observer
    WidgetsBinding.instance.removeObserver(this);
  }
}

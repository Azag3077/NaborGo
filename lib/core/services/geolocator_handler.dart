import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../../main.dart';

class GeolocatorHandler with WidgetsBindingObserver {
  GeolocatorHandler() {
    WidgetsBinding.instance.addObserver(this);
  }

  Position? _position;

  // Stream subscription to hold the position stream reference
  StreamSubscription<Position>? _positionStreamSubscription;

  // Callback to notify position updates
  ValueChanged<Position?>? _callback;

  // Lower the platform distance filter so we receive more frequent updates.
  // Use a larger distance filter to balance accuracy with battery life
  final _positionStream = Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.medium,
      distanceFilter: 100, // Update every 100 meters to save battery
    ),
  );

  Completer<void>? _resumeCompleter;

  /// Lifecycle event handler to detect when the app is resumed
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_resumeCompleter != null) {
        _resumeCompleter?.complete();
        _resumeCompleter = null;
      }
      
      // Get fresh location when app resumes
      if (_callback != null) {
        debugPrint('[GeolocatorHandler] App resumed - getting fresh location');
        _getCurrentPositionAndNotify(_callback!);
      }
    }

    // Note: We no longer cancel the stream when app goes to background
    // This allows continuous location updates for accurate vendor positioning
    if (state == AppLifecycleState.paused) {
      debugPrint('[GeolocatorHandler] App paused - location stream continues in background');
    }
  }

  /// Stream user position if permission is granted
  Future<void> getPositionStream(
    ValueChanged<Position?> callback, [
    bool canRecall = true,
  ]) async {
    // Store callback for app resume
    _callback = callback;
    
    try {
      /// Check the location permission status.
      LocationPermission permission = await Geolocator.checkPermission();
      debugPrint('[Permission Check Result]: $permission');

      /// Permission not granted yet, request for it.
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        debugPrint('[Permission Request Result]: $permission');
      }

      /// Permission has been previously requested but denied forever.
      if (permission == LocationPermission.deniedForever) {
        // Permission permanently denied. Do not show a dialog here — the
        // app-level permission overlay (PermissionGate) will prompt the
        // user and guide them to app settings. Early return so we don't
        // attempt to start the position stream and risk throwing.
        return;
      }

      /// Permission has been granted. Start yielding.
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        return _getPositionStream(callback);
      }
    } catch (e, st) {
      // Defensive: avoid bubbling platform/permission exceptions to the
      // UI layer. When the system permission prompt is shown the
      // underlying platform APIs can sometimes throw; swallow and
      // log the error and return a null position so callers don't
      // transition into a global error state.
      debugPrint('[GeolocatorHandler] permission flow failed: $e');
      debugPrint(st.toString());
      // best-effort: notify app that we couldn't obtain a position
      if (navigatorKey.currentContext != null) {
        try {
          callback(null);
        } catch (_) {}
      }
      return;
    }
  }

  /// Start streaming user position updates
  Future<void> _getPositionStream(ValueChanged<Position?> callback) async {
    // Cancel existing subscription to avoid duplicates
    await _positionStreamSubscription?.cancel();
    
    /// Temporarily yield the user's last known position.
    try {
      // Try to get a fresh current position first so the server receives an
      // up-to-date location immediately when permissions are granted.
      debugPrint('Attempting to get current position.');
      Position? current;
      try {
        current = await Geolocator.getCurrentPosition(
          timeLimit: const Duration(seconds: 6),
        );
      } catch (_) {
        // Fall back to last known if current position couldn't be acquired
        current = await Geolocator.getLastKnownPosition();
      }

      try {
        // update local cache and notify caller
        if (current != null) _position = current;
        callback(current);
      } catch (_) {}

      _positionStreamSubscription = _positionStream.listen((position) {
        try {
          final distance = _calculateDistance(position);
          debugPrint('Yielding an updated position. [$distance]');

          // Only notify when we have no previous position, or when the
          // user has moved a sensible distance. Use 50m threshold to balance
          // accuracy with battery life and reduce unnecessary API calls.
          if (distance == null || distance > 50) {
            _position = position;
            callback(_position);
          }
        } catch (e, st) {
          debugPrint('[GeolocatorHandler] stream error: $e');
          debugPrint(st.toString());
        }
      }, onError: (Object err) {
        debugPrint('[GeolocatorHandler] position stream emitted error: $err');
      });
    } catch (e, st) {
      debugPrint('[GeolocatorHandler] failed to start position stream: $e');
      debugPrint(st.toString());
      try {
        callback(null);
      } catch (_) {}
    }
  }

  // When permission is permanently denied we rely on the app-level
  // permission overlay to instruct the user. The dialog previously here
  // was removed to avoid duplicate prompts.

  double? _calculateDistance(Position position) {
    if (_position == null) return null;

    return Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      _position!.latitude,
      _position!.longitude,
    );
  }

  /// Get current position and notify callback (used when app resumes)
  Future<void> _getCurrentPositionAndNotify(ValueChanged<Position?> callback) async {
    try {
      final current = await Geolocator.getCurrentPosition(
        timeLimit: const Duration(seconds: 5),
      );
      if (current != null) {
        _position = current;
        callback(current);
        debugPrint('[GeolocatorHandler] Fresh position obtained on resume');
      }
    } catch (e) {
      debugPrint('[GeolocatorHandler] Could not get current position on resume: $e');
    }
  }

  /// Dispose method to clean up resources
  void onDispose() {
    /// Cancel the position stream subscription when the handler is disposed
    _positionStreamSubscription?.cancel();

    /// Remove lifecycle observer
    WidgetsBinding.instance.removeObserver(this);
  }
}

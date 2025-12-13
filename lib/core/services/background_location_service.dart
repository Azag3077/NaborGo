import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_background_service_android/flutter_background_service_android.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';

import '../../data/network/api_services/user.dart';

class BackgroundLocationService {
  static final BackgroundLocationService _instance = BackgroundLocationService._internal();
  factory BackgroundLocationService() => _instance;
  BackgroundLocationService._internal();

  final service = FlutterBackgroundService();
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  
  /// Initialize the background service
  Future<void> initialize() async {
    // Create notification channel first
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'naborgo_location_service',
      'Location Service',
      description: 'Tracks your location for nearby customers',
      importance: Importance.low,
      showBadge: false,
    );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: false,
        isForegroundMode: true,
        notificationChannelId: 'naborgo_location_service',
        initialNotificationTitle: 'NaborGo Location Service',
        initialNotificationContent: 'Tracking location for nearby customers',
        foregroundServiceNotificationId: 888,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
    );
  }

  /// Start the background location service
  Future<void> startService() async {
    debugPrint('[BackgroundLocationService] Starting service...');
    final hasPermission = await _checkLocationPermission();
    if (!hasPermission) {
      debugPrint('[BackgroundLocationService] No location permission');
      return;
    }
    
    final isRunning = await service.isRunning();
    if (!isRunning) {
      await service.startService();
      debugPrint('[BackgroundLocationService] Service started');
    } else {
      debugPrint('[BackgroundLocationService] Service already running');
    }
  }

  /// Stop the background location service
  Future<void> stopService() async {
    debugPrint('[BackgroundLocationService] Stopping service...');
    final isRunning = await service.isRunning();
    if (isRunning) {
      service.invoke('stop');
      debugPrint('[BackgroundLocationService] Service stopped');
    }
  }

  /// Check if location permission is granted
  Future<bool> _checkLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    
    return permission == LocationPermission.whileInUse ||
           permission == LocationPermission.always;
  }

  /// Background service entry point (Android)
  @pragma('vm:entry-point')
  static void onStart(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();

    Position? lastPosition;
    Timer? locationTimer;

    if (service is AndroidServiceInstance) {
      service.on('stop').listen((event) {
        locationTimer?.cancel();
        service.stopSelf();
      });

      service.setAsForegroundService();
    }

    // Update location every 5 minutes
    locationTimer = Timer.periodic(const Duration(minutes: 5), (timer) async {
      try {
        debugPrint('[BackgroundLocationService] Fetching location...');
        
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            distanceFilter: 100,
          ),
        ).timeout(const Duration(seconds: 30));

        final distance = lastPosition != null
            ? Geolocator.distanceBetween(
                lastPosition!.latitude,
                lastPosition!.longitude,
                position.latitude,
                position.longitude,
              )
            : null;

        // Only send if moved more than 50 meters or first time
        if (distance == null || distance > 50) {
          debugPrint('[BackgroundLocationService] Sending location update (${distance?.toStringAsFixed(0)}m moved)');
          await _sendLocationToServer(position);
          lastPosition = position;

            // Update notification
            if (service is AndroidServiceInstance) {
              service.setForegroundNotificationInfo(
                title: 'NaborGo Location Service',
                content: 'Last updated: ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
              );
            }
          } else {
            debugPrint('[BackgroundLocationService] Distance too small: ${distance.toStringAsFixed(0)}m');
          }
      } catch (e) {
        debugPrint('[BackgroundLocationService] Error: $e');
      }
    });

    // Send initial location immediately
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      ).timeout(const Duration(seconds: 30));
      
      await _sendLocationToServer(position);
      lastPosition = position;
      debugPrint('[BackgroundLocationService] Initial location sent');
    } catch (e) {
      debugPrint('[BackgroundLocationService] Initial location error: $e');
    }
  }

  /// iOS background handler
  @pragma('vm:entry-point')
  static Future<bool> onIosBackground(ServiceInstance service) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    return true;
  }

  /// Send location to server
  static Future<void> _sendLocationToServer(Position position) async {
    try {
      await UserApiService.updateCoordinates(position);
      debugPrint('[BackgroundLocationService] Location sent: ${position.latitude}, ${position.longitude}');
    } catch (e) {
      debugPrint('[BackgroundLocationService] Failed to send location: $e');
    }
  }
}

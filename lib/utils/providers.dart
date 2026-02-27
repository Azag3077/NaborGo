import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../data/enums.dart';
import '../data/models/bank.dart';
import '../data/models/nigerian_location.dart';
import '../data/models/order_pending_action.dart';
import '../data/models/user.dart';
import '../data/network/api_services/notifications.dart';
import '../data/network/api_services/orders.dart';

final userProfileProvider = StateProvider<UserProfile?>((_) => null);

final activeUserRoleProvider = StateProvider<Role?>((_) => null);

final positionStateProvider = StateProvider<Position?>((_) => null);

final statesFutureProvider = FutureProvider<List<NigerianState>>((_) async {
  final str = await rootBundle.loadString('assets/jsons/states_lgas.json');
  final Map<String, dynamic> data = jsonDecode(str);
  return data.entries
      .map((entry) => NigerianState.fromJson(entry.key, entry.value))
      .toList()
    ..sort((a, b) => a.name.compareTo(b.name));
});

final localGovernmentsFutureProvider =
    FutureProvider<List<LocalGovernment>>((ref) async {
  final selectedState = ref.watch(selectedStateProvider);
  if (selectedState == null) return [];
  
  return selectedState.lgas
      .map((lga) => LocalGovernment(name: lga, state: selectedState.name))
      .toList();
});

final allBanksFutureProvider = FutureProvider<List<Bank>>((_) async {
  final str = await rootBundle.loadString('assets/jsons/banks.json');
  return (jsonDecode(str) as Map).entries.map(Bank.fromEntry).toList();
});

final selectedStateProvider = StateProvider<NigerianState?>((_) => null);

// Cache for last pending action to prevent banner flickering
final lastPendingActionProvider =
    StateProvider<OrderPendingAction?>((ref) => null);

final pendingActionsProvider =
    FutureProvider.autoDispose<OrderPendingAction?>((ref) async {
  final timestamp = DateTime.now().toIso8601String();
  print('📋 [$timestamp] PendingActionsProvider: FETCHING pending actions...');
  final result = await OrdersController.getPendingAction();
  print('📋 [$timestamp] PendingActionsProvider: Result = ${result?.id ?? "null"} | Status: ${result?.status ?? "N/A"} | ServiceAgent: ${result?.serviceAgentNoun ?? "N/A"}');

  // Cache the result
  if (result != null) {
    ref.read(lastPendingActionProvider.notifier).state = result;
  }

  return result;
});

// Provider to check if user has unread notifications
final hasUnreadNotificationsProvider =
    FutureProvider.autoDispose<bool>((ref) async {
  return await NotificationsController.hasUnreadNotifications();
});

// Provider to get unread notification count for OrderDetails screen
// ScreenIdentifier.OrderDetails = 2
final orderDetailsUnreadCountProvider =
    FutureProvider.autoDispose<int>((ref) async {
  return await NotificationsController.getUnreadCount(screenIdentifier: 2);
});

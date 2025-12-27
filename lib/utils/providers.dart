import 'dart:convert';

import 'package:country_state_city/country_state_city.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../data/models/bank.dart';
import '../data/models/order_pending_action.dart';
import '../data/models/user.dart';
import '../data/network/api_services/notifications.dart';
import '../data/network/api_services/orders.dart';

final userProfileProvider = StateProvider<UserProfile?>((_) => null);

final positionStateProvider = StateProvider<Position?>((_) => null);

final statesFutureProvider =
    FutureProvider<List<State>>((_) async => await getStatesOfCountry('NG'));

final citiesFutureProvider = FutureProvider<List<City>>((ref) async {
  final state = ref.watch(selectedStateProvider);
  if (state == null) return List.empty();
  return await getStateCities(state.countryCode, state.isoCode);
});

final allBanksFutureProvider = FutureProvider<List<Bank>>((_) async {
  final str = await rootBundle.loadString('assets/jsons/banks.json');
  return (jsonDecode(str) as Map).entries.map(Bank.fromEntry).toList();
});

final selectedStateProvider = StateProvider<State?>((_) => null);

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

import 'dart:convert';

import 'package:country_state_city/country_state_city.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../data/models/bank.dart';
import '../data/models/order_pending_action.dart';
import '../data/models/user.dart';
import '../data/network/api_services/orders.dart';
import '../screens/home_screen/pending_action_seen_storage.dart';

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
final lastPendingActionProvider = StateProvider<OrderPendingAction?>((ref) => null);

final pendingActionsProvider =
    FutureProvider.autoDispose<OrderPendingAction?>((ref) async {
  try {
    print('PendingActionsProvider: Fetching pending actions...');
    final result = await OrdersController.getPendingAction();
    print('PendingActionsProvider: Result = ${result?.id ?? "null"}');
    
    // Check if this order has been dismissed (marked as seen in storage)
    if (result != null) {
      print('🔵 About to check if order has been seen. Status: ${result.status}, Status.name: ${result.status.name}');
      final hasSeen = await PendingActionSeenStorage.hasSeen(result.id, result.status);
      print('🔵 hasSeen result: $hasSeen');
      if (hasSeen) {
        print('🔵 Order dismissed, returning null');
        return null;
      }
      
      // Cache the result
      ref.read(lastPendingActionProvider.notifier).state = result;
    }
    
    return result;
  } catch (e, stack) {
    print('❌ Error in pendingActionsProvider: $e');
    print('Stack: $stack');
    rethrow;
  }
});

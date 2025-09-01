import 'dart:convert';

import 'package:country_state_city/country_state_city.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../data/models/bank.dart';
import '../data/models/order_pending_action.dart';
import '../data/models/user.dart';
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

final pendingActionsProvider =
    FutureProvider.autoDispose<OrderPendingAction?>((_) async {
  final sw = Stopwatch()..start();
  final result = await OrdersController.getPendingAction();

  final delay = const Duration(milliseconds: 1500) - sw.elapsed;
  if (!delay.isNegative) await Future.delayed(delay);

  return result;
});

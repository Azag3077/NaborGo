import 'dart:convert';

import 'package:country_state_city/models/models.dart';
import 'package:country_state_city/utils/city_utils.dart';
import 'package:country_state_city/utils/state_utils.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../core/extensions/string.dart';
import '../data/models/bank.dart';
import '../data/models/user.dart';
import 'enums.dart';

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
  return (jsonDecode(str) as List).map((json) => Bank.fromJson(json)).toList();
});

final selectedStateProvider = StateProvider<State?>((_) => null);

final selectedCityProvider = StateProvider.autoDispose<City?>((_) => null);

final documentTypeFutureProvider = FutureProvider<List<String>>(
    (_) => DocumentType.values.map((e) => e.name.camelCaseToWords).toList());

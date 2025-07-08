import 'dart:convert';

import 'package:country_state_city/country_state_city.dart';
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

final countriesFutureProvider =
    FutureProvider<List<Country>>((_) async => await getAllCountries());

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

final selectedCityProvider = StateProvider.autoDispose<City?>((_) => null);

final documentTypeFutureProvider = FutureProvider<List<String>>(
    (_) => DocumentType.values.map((e) => e.name.camelCaseToWords).toList());

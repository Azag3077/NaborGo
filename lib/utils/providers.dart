import 'package:country_state_city/models/models.dart';
import 'package:country_state_city/utils/city_utils.dart';
import 'package:country_state_city/utils/state_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api_services/models/service.dart';
import '../api_services/models/user.dart';
import '../api_services/service.dart';
import '../core/extensions/string.dart';
import 'enums.dart';

// final userTypeStateProvider = StateProvider<UserType?>((_) => null);

final userProfileProvider = StateProvider<UserProfile?>((_) => null);

final servicesFutureProvider = FutureProvider<List<Service>>(
    (_) async => await ApiServices.services.getServices() ?? []);

final statesFutureProvider =
    FutureProvider<List<State>>((_) async => await getStatesOfCountry('NG'));

final citiesFutureProvider = FutureProvider<List<City>>((ref) async {
  final state = ref.watch(selectedStateProvider);
  if (state == null) return List.empty();
  return await getStateCities(state.countryCode, state.isoCode);
});

final selectedStateProvider = StateProvider<State?>((_) => null);

final selectedCityProvider = StateProvider.autoDispose<City?>((_) => null);

final documentTypeFutureProvider = FutureProvider<List<String>>(
    (_) => DocumentType.values.map((e) => e.name.camelCaseToWords).toList());

class NigerianState {
  const NigerianState({
    required this.name,
    required this.lgas,
  });

  final String name;
  final List<String> lgas;

  factory NigerianState.fromJson(String name, List<dynamic> lgas) {
    return NigerianState(
      name: name,
      lgas: lgas.cast<String>(),
    );
  }
}

class LocalGovernment {
  const LocalGovernment({
    required this.name,
    required this.state,
  });

  final String name;
  final String state;
}

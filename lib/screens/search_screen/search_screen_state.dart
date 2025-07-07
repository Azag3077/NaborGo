import '../../data/models/service.dart';

class SearchState {
  final List<Service> services;
  final bool isFetching;
  final bool hasMore;
  final String searchTerm;

  SearchState({
    required this.services,
    this.isFetching = false,
    this.hasMore = true,
    this.searchTerm = '',
  });

  SearchState copyWith({
    List<Service>? services,
    bool? isFetching,
    bool? hasMore,
    String? searchTerm,
  }) {
    return SearchState(
      services: services ?? this.services,
      isFetching: isFetching ?? this.isFetching,
      hasMore: hasMore ?? this.hasMore,
      searchTerm: searchTerm ?? this.searchTerm,
    );
  }
}

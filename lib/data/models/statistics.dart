import '../../utils/date_time_utils.dart';

class VendorStatistics {
  const VendorStatistics({
    required this.counts,
    required this.earnings,
    required this.activities,
  });

  final StatisticsCount counts;
  final StatisticsEarnings earnings;
  final List<StatisticsActivity> activities;

  factory VendorStatistics.fromJson(Map<String, dynamic> json) {
  return VendorStatistics(
    counts: StatisticsCount.fromJson(json['counts']),
    earnings: StatisticsEarnings.fromJson(json['earnings']),
    activities: (json['activities'] as List<dynamic>?)
            ?.map((e) => StatisticsActivity.fromJson(e))
            .toList() 
        ?? [],
    );
  }
}

class StatisticsCount {
  const StatisticsCount({
    required this.pending,
    required this.ongoing,
    required this.completed,
  });

  final int pending;
  final int ongoing;
  final int completed;

  factory StatisticsCount.fromJson(Map<String, dynamic> json) {
    return StatisticsCount(
      pending: json['pending'],
      ongoing: json['ongoing'],
      completed: json['completed'],
    );
  }
}

class StatisticsEarnings {
  const StatisticsEarnings({
    required this.weekly,
    required this.monthly,
    required this.yearly,
  });

  final num weekly;
  final num monthly;
  final num yearly;

  factory StatisticsEarnings.fromJson(Map<String, dynamic> json) {
    return StatisticsEarnings(
      weekly: json['weekly'],
      monthly: json['monthly'],
      yearly: json['yearly'],
    );
  }
}

class StatisticsActivity {
  const StatisticsActivity({
    required this.vendorName,
    required this.completedDate,
  });

  final String vendorName;
  final DateTime completedDate;

  factory StatisticsActivity.fromJson(Map<String, dynamic> json) {
    return StatisticsActivity(
      vendorName: json['vendorName'],
      completedDate: parseUtcSafe(json['completedDate']),
    );
  }
}

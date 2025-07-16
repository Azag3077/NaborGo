class Statistics {
  const Statistics({
    required this.counts,
    required this.earnings,
    required this.activities,
  });

  final StatisticsCount counts;
  final StatisticsEarnings earnings;
  final StatisticsActivities activities;

  factory Statistics.fromJson(Map<String, dynamic> json) {
    return Statistics(
      counts: StatisticsCount.fromJson(json['counts']),
      earnings: StatisticsEarnings.fromJson(json['earnings']),
      activities: StatisticsActivities.fromJson(json['activities']),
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

class StatisticsActivities {
  const StatisticsActivities({
    required this.vendorName,
    required this.completedDate,
  });

  final String vendorName;
  final DateTime completedDate;

  factory StatisticsActivities.fromJson(Map<String, dynamic> json) {
    return StatisticsActivities(
      vendorName: json['vendorName'],
      completedDate: DateTime.parse(json['completedDate'] + 'Z').toUtc(),
    );
  }
}

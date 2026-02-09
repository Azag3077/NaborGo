/// Update requirement level for app versions
enum UpdateRequirement {
  /// No update required - app works normally
  none,

  /// Optional update - show warning but allow usage
  optional,

  /// Force update - block app usage until updated
  force,
}

/// App version status returned from backend
class AppVersionStatus {
  const AppVersionStatus({
    required this.updateRequirement,
    required this.latestVersion,
    required this.minimumVersion,
    this.message,
    required this.storeUrl,
  });

  final UpdateRequirement updateRequirement;
  final String latestVersion;
  final String minimumVersion;
  final String? message;
  final String storeUrl;

  factory AppVersionStatus.fromJson(Map<String, dynamic> json) {
    return AppVersionStatus(
      updateRequirement: _parseUpdateRequirement(json['updateRequirement']),
      latestVersion: json['latestVersion'] ?? '',
      minimumVersion: json['minimumVersion'] ?? '',
      message: json['message'],
      storeUrl: json['storeUrl'] ?? '',
    );
  }

  static UpdateRequirement _parseUpdateRequirement(dynamic value) {
    if (value is String) {
      switch (value.toLowerCase()) {
        case 'none':
          return UpdateRequirement.none;
        case 'optional':
          return UpdateRequirement.optional;
        case 'force':
          return UpdateRequirement.force;
      }
    }
    // Default to none if parsing fails
    return UpdateRequirement.none;
  }

  bool get needsUpdate => updateRequirement != UpdateRequirement.none;
  bool get isForceUpdate => updateRequirement == UpdateRequirement.force;
  bool get isOptionalUpdate => updateRequirement == UpdateRequirement.optional;
}

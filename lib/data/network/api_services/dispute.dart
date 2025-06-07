import '../api_response.dart';
import '../dio_client.dart';

abstract class DisputeController {
  static Future<PaginatedResponseWithExtra<DisputeMessage, DisputeResponse>>
      getDisputeData({
    required String id,
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
  }) async {
    final response = await DioClient.dio.get(
      '/vendor/order-disputes',
      queryParameters: {
        'OrderId': id,
        // 'MessageAfter': id,
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );

    return PaginatedResponseWithExtra.fromJson(
      response.data['messages'],
      DisputeMessage.fromJson,
      DisputeResponse.fromJson,
    );
  }
}

class DisputeResponse {
  const DisputeResponse({
    required this.description,
    required this.createdOn,
    required this.status,
    required this.type,
    required this.outcome,
    required this.fileUris,
  });

  final String? description;
  final DateTime createdOn;
  final DisputeStatus status;
  final DisputeType type;
  final DisputeOutcome outcome;
  final List<String> fileUris;

  factory DisputeResponse.fromJson(Map<String, dynamic> json) {
    return DisputeResponse(
      description: json['description'],
      createdOn: DateTime.parse(json['createdOn'] + 'Z'),
      status: DisputeStatus.parse(json['status']),
      type: DisputeType.parse(json['type']),
      outcome: DisputeOutcome.parse(json['outcome']),
      fileUris: (json['fileUris'] as List?)?.cast<String>() ?? [],
    );
  }
}

class DisputeMessage {
  const DisputeMessage({
    required this.id,
    required this.message,
    required this.createdOn,
    required this.senderUserId,
    required this.fileUris,
  });

  final String id;
  final String message;
  final DateTime createdOn;
  final String senderUserId;
  final List<String> fileUris;

  factory DisputeMessage.fromJson(Map<String, dynamic> json) {
    return DisputeMessage(
      id: json['id'],
      message: json['message'],
      createdOn: DateTime.parse(json['createdOn'] + 'Z'),
      senderUserId: json['senderUserId'],
      fileUris: (json['fileUris'] as List?)?.cast<String>() ?? [],
    );
  }
}

enum DisputeStatus {
  $Pending,
  $UnderInvestigation,
  $Resolved,
  $EscalatedToAuthorities,
  $Dismissed;

  static DisputeStatus parse(String str) =>
      values.singleWhere((e) => e.name == str);
}

enum DisputeOutcome {
  $ResolvedInFavorOfCustomer,
  $ResolvedInFavorOfVendor,
  $ResolvedManually,
  $Dismissed;

  static DisputeOutcome parse(String str) =>
      values.singleWhere((e) => e.name == str);
}

enum DisputeType {
  $ServiceNotDelivered,
  $PoorQuality,
  $Theft,
  $PhysicalAssault,
  $Harassment,
  $VerbalThreat,
  $PropertyDamage,
  $Others;

  String get label => name.replaceFirst('\$', '');

  static DisputeType parse(String str) =>
      values.singleWhere((e) => e.name == str);
}

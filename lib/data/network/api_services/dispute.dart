import '../../models/message.dart';
import '../api_response.dart';
import '../dio_client.dart';

abstract class DisputeController {
  static Future<DisputeResponse> getDisputeData({
    required String id,
    required bool isRegularOrder,
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
  }) async {
    final response = await DioClient.dio.get(
      '/${isRegularOrder ? 'vendor' : 'post'}-service/order-disputes',
      queryParameters: {
        'OrderId': id,
        // 'MessageAfter': id,
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );

    var responseData = DisputeResponse.fromJson(response.data);
    await Future.wait(
        responseData.messages.data.map((message) => message.processFileUri()));
    return responseData;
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
    required this.messages,
  });

  final String? description;
  final DateTime createdOn;
  final DisputeStatus status;
  final DisputeType type;
  final DisputeOutcome? outcome;
  final List<String> fileUris;
  final PaginatedResponse<MessageData> messages;

  factory DisputeResponse.fromJson(Map<String, dynamic> json) {
    return DisputeResponse(
      description: json['description'],
      createdOn: DateTime.parse(json['createdOn'] + 'Z'),
      status: DisputeStatus.parse(json['status']),
      type: DisputeType.parse(json['type']),
      outcome: json['outcome'] == null
          ? null
          : DisputeOutcome.parse(json['outcome']),
      fileUris: (json['fileUris'] as List?)?.cast<String>() ?? [],
      messages:
          PaginatedResponse.fromJson(json['messages'], MessageData.fromJson),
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

  bool get isPending => this == $Pending;

  bool get isUnderInvestigation => this == $UnderInvestigation;

  bool get isResolved => this == $Resolved;

  bool get isEscalatedToAuthorities => this == $EscalatedToAuthorities;

  bool get isDismissed => this == $Dismissed;

  String get label => name.replaceFirst('\$', '');

  static DisputeStatus parse(String str) =>
      values.singleWhere((e) => e.label == str);
}

enum DisputeOutcome {
  $ResolvedInFavorOfCustomer,
  $ResolvedInFavorOfVendor,
  $ResolvedManually,
  $Dismissed;

  bool get isResolvedInFavorOfCustomer => this == $ResolvedInFavorOfCustomer;

  bool get isResolvedInFavorOfVendor => this == $ResolvedInFavorOfVendor;

  bool get isResolvedManually => this == $ResolvedManually;

  bool get isDismissed => this == $Dismissed;

  String get label => name.replaceFirst('\$', '');

  static DisputeOutcome parse(String str) =>
      values.singleWhere((e) => e.label == str);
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
      values.singleWhere((e) => e.label == str);
}

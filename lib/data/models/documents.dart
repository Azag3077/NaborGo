import '../../constants/asset_path.dart';

class Document {
  const Document({
    required this.status,
    required this.isIdDocUploaded,
    required this.isPhotoFileUploaded,
    required this.isBvnUploaded,
    required this.isBankUpdated,
    this.updatedOn,
  });

  final ApprovalStatus status;
  final bool isIdDocUploaded;
  final bool isPhotoFileUploaded;
  final bool isBvnUploaded;
  final bool isBankUpdated;
  final DateTime? updatedOn;

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      status: ApprovalStatus.parse(json['approvalStatus']),
      isIdDocUploaded: json['isIdentificationDocumentUploaded'],
      isPhotoFileUploaded: json['isPhotoFileUploaded'],
      isBvnUploaded: json['isBvnUploaded'],
      isBankUpdated: json['isBankUpdated'] ?? false,
      updatedOn: json['updatedOn'] == null
          ? null
          : DateTime.tryParse(json['updatedOn'].toString()),
    );
  }
}

enum ApprovalStatus {
  $Created,
  $PreApprovedBySystem,
  $Approved,
  $Rejected,
  $PreRejectedBySystem;

  bool get isCreated => this == $Created || this == $PreApprovedBySystem || this == $PreRejectedBySystem;

  bool get isApproved => this == $Approved;

  bool get isRejected => this == $Rejected;

  bool get isPreRejectedBySystem => this == $PreRejectedBySystem;

  String get label => name.replaceFirst('\$', '');

  static ApprovalStatus parse(String str) =>
      values.singleWhere((e) => e.label == str);
}

enum DocumentType {
  nin,
  intlPassport,
  drivingLicense;

  static DocumentType parse(String str) =>
      values.singleWhere((e) => e.name == str);

  bool get isNin => this == nin;

  bool get isIntlPassport => this == intlPassport;

  bool get isDrivingLicense => this == drivingLicense;

  String get text {
    switch (this) {
      case nin:
        return 'NIN';
      case intlPassport:
        return 'International Passport';
      case drivingLicense:
        return 'Driving License';
    }
  }

  String get serverName {
    switch (this) {
      case nin:
        return 'NationalIdentification';
      case intlPassport:
        return 'InternationalPassport';
      case drivingLicense:
        return 'DrivingLicense';
    }
  }

  String get icon {
    switch (this) {
      case nin:
        return ImageAssetNames.nin;
      case intlPassport:
        return ImageAssetNames.intlPassport;
      case drivingLicense:
        return ImageAssetNames.driversLicense;
    }
  }
}

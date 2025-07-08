import '../constants/asset_path.dart';

enum UserType { customer, vendor }

enum Gender { male, female }

enum DocumentType {
  nationalIdentification('NIN', ImageAssetNames.nin),
  intlPassport('International passport', ImageAssetNames.intlPassport),
  drivingLicense('Driving\'s license', ImageAssetNames.driversLicense);

  const DocumentType(this.text, this.icon);

  final String text;
  final String icon;

  bool get isNin => this == nationalIdentification;

  bool get isIntlPassport => this == intlPassport;

  bool get isDrivingLicense => this == drivingLicense;
}

enum UserType { customer, vendor }

enum Gender { male, female }

enum DocumentType {
  internationalPassport,
  nationalIdentification,
  drivingLicense,
  others
}

@Deprecated('TBR')
enum CustomerRegistrationScreenStep {
  emailInput,
  emailVerification,
  basicDetails,
  phoneInput,
  phoneVerification,
  profileImageInput,
}

enum VendorRegistrationScreenStep {
  emailInput,
  emailVerification,
  phoneInput,
  phoneVerification,
  businessDetails,
  bankDetails,
  passwordInput,
}

enum UserType { customer, vendor }

enum Gender { male, female }

enum DocumentType {
  internationalPassport,
  nationalIdentification,
  drivingLicense,
  others
}

enum CustomerRegistrationScreenStep {
  emailInput,
  emailVerification,
  basicDetails,
  phoneInput,
  phoneVerification,
  passwordInput,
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
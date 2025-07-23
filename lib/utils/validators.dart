// import '../extensions/string.dart';

import '../core/extensions/string.dart';

class Validator {
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  static String? validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  static String? validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }
    if (value.trim().isNotEmail) {
      return 'Please enter a valid email';
    }
    return null;
  }

  static String? validateEmailOrPhoneNumber(String? value) {
    value = value?.trim();
    if (value == null || value.isEmpty) {
      return 'This field is required';
    }

    if (value.isDigits) {
      if (value.length != 11) {
        return 'Phone number should be 11 in length';
      }
    } else if (value.isNotEmail) {
      return 'Invalid email address';
    }
    return null;
  }

  static String? validatePhoneNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your phone number';
    }

    if (value.trim().length != 11) {
      return 'Phone number should be 11 in length';
    }
    return null;
  }

  static String? validateBVN(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter bank verification number';
    }

    if (value.trim().length != 11) {
      return 'Bank verification number should be 11 in length';
    }
    return null;
  }

  static String? validateAccountNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your account number';
    }
    if (value.trim().length != 11) {
      return 'Account number should be 11 in length';
    }
    return null;
  }

  static String? otpCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the correct code';
    }
    if (value.trim().length != 6) {
      return 'Incomplete code!';
    }
    return null;
  }

  static String? validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter an amount';
    }
    // if (value.trim().length != 11) {
    //   return 'Phone number should be 11 in length';
    // }
    return null;
  }

  static String? validatePassword1(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a password';
    }
    String msg = 'Password must contain ;';

    if (value.trim().length < 6) msg += '\n - at least 7 characters';
    if (!value.trim().hasDigit) msg += '\n - at least one digit';
    if (!value.trim().hasLowercase) msg += '\n - at least one lowercase';
    if (!value.trim().hasUppercase) msg += '\n - at least one uppercase';
    if (!value.trim().hasSpecialCharacters) {
      msg += '\n - at least one special character';
    }
    if (msg.contains('\n')) return msg;

    return null;
  }

  static String? validatePassword2(String? value1, String value2) {
    if (value1 == null || value1.trim().isEmpty) {
      return 'Please enter a password';
    }
    if (value1.trim() != value2.trim()) {
      return 'Password mismatch';
    }
    return null;
  }

  static String? validateLoginPassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your password';
    }
    return null;
  }

  static String? amount(
    String? value, {
    double? minValue,
    double? maxValue,
    num? prevValue,
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a amount';
    }

    final n = num.tryParse(value.replaceAll(',', ''));

    if (n == null) {
      return 'Invalid amount';
    }

    if (minValue != null && n < minValue) {
      return 'Amount cannot be lesser than $minValue';
    }

    if (maxValue != null && n > maxValue) {
      return 'Amount cannot be greater than $maxValue';
    }

    if (prevValue != null && n == prevValue) {
      return 'Amount cannot be the same with previous value';
    }

    return null;
  }

  static String? bvn(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your BVN';
    }
    if (value.length != 11) {
      return 'BVN should be 11 in length';
    }
    return null;
  }

  static String? accountNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a amount';
    }
    if (value.length != 10) {
      return 'Account number should be 10 in length';
    }
    return null;
  }

  static String? termsAndConditions(bool? value) {
    if (value == true) return null;
    return 'Please accept our terms and conditions.';
  }
}

import 'dart:convert';

void printYellow(String message) {
  const String yellow = '\x1B[33m';
  const String reset = '\x1B[0m';
  print('$yellow$message$reset\nAzag');
}

void azag() {
  final a = {
    'type': 'https://tools.ietf.org/html/rfc9110#section-15.5.1',
    'title': 'One or more validation errors occurred.',
    'status': 400,
    'errors': {
      'Email': [
        'The Email field is required.',
        'The email address is invalid.'
      ],
      'LastName': ['The LastName field is required.'],
      'Password': ['The Password field is required.'],
      'FirstName': ['The FirstName field is required.'],
      'PhoneNumber': [
        'The PhoneNumber field is required.',
        'The phone number is invalid.'
      ]
    },
    'traceId': '00-65f1b56b78ccd7e477d2b3da13f63cf7-bdc6bd8e4bcd5800-00'
  };
  final msg = const JsonEncoder.withIndent(' ').convert(a);

  printYellow(msg);
}

void main() {
  final now = DateTime.now();
  final date = DateTime.parse('2024-10-13T11:27:47Z');
  print(now.isAfter(date));
  print(date.isBefore(now));
  print(DateTime.now().isAfter(date));
}

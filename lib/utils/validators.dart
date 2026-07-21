import 'package:flutter/services.dart';

/// Validates case title: required, non-blank.
String? validateCaseTitle(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Case title is required';
  }
  return null;
}

/// Validates Pakistani mobile number formats.
String? validateClientPhone(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  final phone = value.trim();
  // Pakistani mobile numbers (prefix 03 / +923 / 923):
  //   0300-1234567  03001234567  +923001234567  923001234567
  final pattern = r'^(03\d{2}-\d{7}|03\d{9}|\+?923\d{9})$';
  if (!RegExp(pattern).hasMatch(phone)) {
    return 'Enter a valid Pakistani number (e.g. 03XX-XXXXXXX)';
  }
  return null;
}

/// Validates CNIC format XXXXX-XXXXXXX-X.
String? validateCnic(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  final cnic = value.trim();
  final pattern = r'^\d{5}-\d{7}-\d{1}$';
  if (!RegExp(pattern).hasMatch(cnic)) {
    return 'Use format: 12345-1234567-1';
  }
  return null;
}

/// Auto-formats CNIC as user types: XXXXX-XXXXXXX-X
class CnicInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length > 13) {
      return oldValue;
    }

    String formatted;
    if (digitsOnly.length <= 5) {
      formatted = digitsOnly;
    } else if (digitsOnly.length <= 12) {
      formatted = '${digitsOnly.substring(0, 5)}-${digitsOnly.substring(5)}';
    } else {
      formatted =
          '${digitsOnly.substring(0, 5)}-${digitsOnly.substring(5, 12)}-${digitsOnly.substring(12)}';
    }

    final cursorPos = formatted.length;
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorPos),
    );
  }
}

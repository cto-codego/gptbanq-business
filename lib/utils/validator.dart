import 'package:gptbanqbusiness/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class Validator {
  static String? validateValues({
    required BuildContext context,
    String? value,
    String? title,
    bool isEmail = false,
    bool isPhoneNumber = false,
    bool isPhoneOrEmail = false,
    bool isConfirmPassword = false,
    bool isChangePassword = false,
    bool isSixteenDigits = false,
    String password = '',
    bool isPlace = false,
    bool isResendPassword = false,
    bool isOTPCode = false,
    bool isAccountNumber = false,
    bool isAmount = false,
    double minAmount = 0.0,
    double maxAmount = 1000000000.0,
  }) {
    final t = AppLocalizations.of(context)!;

    if (value == null || value.isEmpty) {
      return t.fieldCanNotBlank;
    } else if (isEmail && value.isNotEmpty) {
      if (!RegExp(
          r"[a-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[a-z0-9!#$%&'*+/=?^_`{|}~-]+)*@(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])?")
          .hasMatch(value.toLowerCase())) {
        return t.invalidEmail;
      }
    } else if (isPhoneOrEmail && value.isNotEmpty) {
      if (!RegExp(
          r"[a-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[a-z0-9!#$%&'*+/=?^_`{|}~-]+)*@(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])?")
          .hasMatch(value)) {
        if ((!RegExp("^[+]*(0|[1-9][0-9]*)\$").hasMatch(value)) ||
            (value.length < 8)) {
          return t.invalidEmailPhone;
        }
      }
    } else if (isConfirmPassword && value.isNotEmpty) {
      if (value != password) return t.passwordNotMatched;
    } else if (isPhoneNumber && value.length < 8) {
      return t.invalidFormat;
    } else if (isSixteenDigits && value.length != 16) {
      return t.exactSixteenDigits;
    } else if (isChangePassword) {
      if (!RegExp(
          "^(?=.*[0-9])(?=.*[!@#\$%^&*()_+=,.<>/{}?;:~'\"])(?=.*[a-z])(?=.*[A-Z])(?=.*[a-zA-Z]).{6,}\$")
          .hasMatch(value)) {
        return t.invalidPassword;
      }
    } else if (isAccountNumber && value.length < 8) {
      return t.invalidAccountNumber;
    } else if (isPlace && value.length > 32) {
      // return t.atMost32;
    } else if (isOTPCode) {
      if ((!RegExp("^([0-9]*)\$").hasMatch(value))) {
        return t.onlyDigits;
      } else if (value.length != 4) {
        return t.wrongLengthOfCode;
      }
    }

    // Amount validation (only when isAmount is true)
    if (isAmount && value.isNotEmpty) {
      String normalizedValue = value.replaceAll(',', '.');

      if (!RegExp(r'^\d+(\.\d{1,6})?$').hasMatch(normalizedValue)) {
        return t.validDecimalNumber;
      }

      double amount = double.parse(normalizedValue);

      if (amount < minAmount) {
        return "${t.minAmountIs} ${minAmount.toString()}.";
      }
      if (amount > maxAmount) {
        return "${t.maxAmountIs} ${maxAmount.toString()}.";
      }
    }

    return null;
  }
}
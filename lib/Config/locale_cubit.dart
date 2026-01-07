import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../utils/user_data_manager.dart';  // Use SecureSt to manage storage

class LocaleCubit extends Cubit<Locale> {
  static const prefKey = 'app_locale_code';  // Key to store language code
  final Locale _defaultLocale = const Locale('en');  // Default language (English)

  LocaleCubit() : super(const Locale('en')) {
    _loadSavedLocale(); // Load the saved language during initialization
  }

  // Load the saved locale from SecureSt (Flutter Secure Storage)
  Future<void> _loadSavedLocale() async {
    try {
      final savedLocale = await UserDataManager().getDefaultLanguage(); // Use the getDefaultLanguage method to retrieve language

      if (savedLocale.isEmpty) {
        emit(_defaultLocale); // If no saved language, use default locale (English)
      } else {
        final locale = Locale(savedLocale); // Convert saved language code to Locale
        emit(locale); // Emit the loaded locale
      }
    } catch (_) {
      emit(_defaultLocale); // In case of an error, fallback to default locale
    }
  }

  // Method to set a new language and save it to SecureSt
  Future<void> setLocale(Locale locale) async {
    emit(locale); // Update the app's language dynamically
    try {
      await UserDataManager().defaultLanguageSave(locale.languageCode); // Save the language code using SecureSt
    } catch (_) {
      // Handle any error during saving the language
    }
  }
}

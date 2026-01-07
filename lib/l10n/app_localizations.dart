import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('ko')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Codegopay'**
  String get appName;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @langSpanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get langSpanish;

  /// No description provided for @langJapanese.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get langJapanese;

  /// No description provided for @langKorean.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get langKorean;

  /// No description provided for @tapToStart.
  ///
  /// In en, this message translates to:
  /// **'Tap to start'**
  String get tapToStart;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to your bank account'**
  String get loginTitle;

  /// No description provided for @loginSubTitle.
  ///
  /// In en, this message translates to:
  /// **'Securely access your bank account to manage finances, view transactions, and transfer funds.'**
  String get loginSubTitle;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get signUpTitle;

  /// No description provided for @signUpSubTitle.
  ///
  /// In en, this message translates to:
  /// **'Please fill in the details to continue'**
  String get signUpSubTitle;

  /// No description provided for @signUpTitleStep1.
  ///
  /// In en, this message translates to:
  /// **'Let’s set up your Personal Information'**
  String get signUpTitleStep1;

  /// No description provided for @signUpSubTitleStep1.
  ///
  /// In en, this message translates to:
  /// **'Securely access your bank account to manage finances, view transactions, and transfer funds.'**
  String get signUpSubTitleStep1;

  /// No description provided for @signUpTitleStep2.
  ///
  /// In en, this message translates to:
  /// **'Set your residence details'**
  String get signUpTitleStep2;

  /// No description provided for @signUpSubTitleStep2.
  ///
  /// In en, this message translates to:
  /// **'Securely access your bank account to manage finances, view transactions, and transfer funds.'**
  String get signUpSubTitleStep2;

  /// No description provided for @signUpTitleStep3.
  ///
  /// In en, this message translates to:
  /// **'Set your tax details'**
  String get signUpTitleStep3;

  /// No description provided for @signUpSubTitleStep3.
  ///
  /// In en, this message translates to:
  /// **'Securely access your bank account to manage finances, view transactions, and transfer funds.'**
  String get signUpSubTitleStep3;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @loginVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your login'**
  String get loginVerifyTitle;

  /// No description provided for @loginVerifySubTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the verification code sent to your email.'**
  String get loginVerifySubTitle;

  /// No description provided for @setOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter 4-digit PIN'**
  String get setOtpTitle;

  /// No description provided for @setOtpSubTitle.
  ///
  /// In en, this message translates to:
  /// **'This PIN code will be used for all confirmation processes.'**
  String get setOtpSubTitle;

  /// No description provided for @touchIdTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable Face/Touch ID'**
  String get touchIdTitle;

  /// No description provided for @touchIdSubTitle1.
  ///
  /// In en, this message translates to:
  /// **'Use your device biometrics to quickly and securely sign in.'**
  String get touchIdSubTitle1;

  /// No description provided for @touchIdSubTitle2.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Settings.'**
  String get touchIdSubTitle2;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip This'**
  String get skip;

  /// No description provided for @kycWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity'**
  String get kycWelcomeTitle;

  /// No description provided for @kycWelcomeSubTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration has been completed successfully. Please finish your KYC verification.'**
  String get kycWelcomeSubTitle;

  /// No description provided for @kycStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity'**
  String get kycStartTitle;

  /// No description provided for @updateDocTitle.
  ///
  /// In en, this message translates to:
  /// **'Document Resubmit'**
  String get updateDocTitle;

  /// No description provided for @kycStartSubTitle.
  ///
  /// In en, this message translates to:
  /// **'We’ll guide you through the steps.'**
  String get kycStartSubTitle;

  /// No description provided for @updateDocSubTitle.
  ///
  /// In en, this message translates to:
  /// **'It will only take about 2 minutes.'**
  String get updateDocSubTitle;

  /// No description provided for @identityDocuments.
  ///
  /// In en, this message translates to:
  /// **'Identity documents'**
  String get identityDocuments;

  /// No description provided for @identityDocumentsSubTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload a government-issued ID.'**
  String get identityDocumentsSubTitle;

  /// No description provided for @addressProof.
  ///
  /// In en, this message translates to:
  /// **'Proof of address'**
  String get addressProof;

  /// No description provided for @uploadAddressProof.
  ///
  /// In en, this message translates to:
  /// **'Upload Proof of Address'**
  String get uploadAddressProof;

  /// No description provided for @uploadAddressProofSubTitle.
  ///
  /// In en, this message translates to:
  /// **'1. Utility Bill (less than 3 months)\n2. Bank Account Statement (less than 3 months)\n3. Certificate of residence (issued by the municipality)'**
  String get uploadAddressProofSubTitle;

  /// No description provided for @addressProofSubTitle.
  ///
  /// In en, this message translates to:
  /// **'Provide a recent document with your address.'**
  String get addressProofSubTitle;

  /// No description provided for @selfies.
  ///
  /// In en, this message translates to:
  /// **'Selfie'**
  String get selfies;

  /// No description provided for @selfiesSubTitle.
  ///
  /// In en, this message translates to:
  /// **'Take a quick selfie for verification.'**
  String get selfiesSubTitle;

  /// No description provided for @idDocTitle.
  ///
  /// In en, this message translates to:
  /// **'Let’s verify your KYC'**
  String get idDocTitle;

  /// No description provided for @idDocSubTitle.
  ///
  /// In en, this message translates to:
  /// **'Securely access your bank account to manage finances, view transactions, and transfer funds.'**
  String get idDocSubTitle;

  /// No description provided for @chooseYourIdentityType.
  ///
  /// In en, this message translates to:
  /// **'Choose your Identity Type'**
  String get chooseYourIdentityType;

  /// No description provided for @uploadIdentityDocuments.
  ///
  /// In en, this message translates to:
  /// **'Upload Identity Documents'**
  String get uploadIdentityDocuments;

  /// No description provided for @uploadIdentityDocumentsDubTitle.
  ///
  /// In en, this message translates to:
  /// **'We accept only ID card, Passport'**
  String get uploadIdentityDocumentsDubTitle;

  /// No description provided for @addressProofTitle.
  ///
  /// In en, this message translates to:
  /// **'Let’s verify your Address'**
  String get addressProofTitle;

  /// No description provided for @addressProofSubTitle1.
  ///
  /// In en, this message translates to:
  /// **'Securely access your bank account to manage finances, view transactions, and transfer funds.'**
  String get addressProofSubTitle1;

  /// No description provided for @biometricTitle.
  ///
  /// In en, this message translates to:
  /// **'Let’s verify your Biometric'**
  String get biometricTitle;

  /// No description provided for @biometricSubTitle.
  ///
  /// In en, this message translates to:
  /// **'In order to complete your registration please verify your biometric'**
  String get biometricSubTitle;

  /// No description provided for @yourQuickPayments.
  ///
  /// In en, this message translates to:
  /// **'Your Quick Payment'**
  String get yourQuickPayments;

  /// No description provided for @addBeneficiary.
  ///
  /// In en, this message translates to:
  /// **'Add Beneficiary'**
  String get addBeneficiary;

  /// No description provided for @createIbanTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Virtual IBAN'**
  String get createIbanTitle;

  /// No description provided for @createIbanSubTitle.
  ///
  /// In en, this message translates to:
  /// **'Easily generate virtual IBANs for seamless international transactions.'**
  String get createIbanSubTitle;

  /// No description provided for @testWallet.
  ///
  /// In en, this message translates to:
  /// **'Test Wallet'**
  String get testWallet;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get selectLanguage;

  /// No description provided for @loginButtonText.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get loginButtonText;

  /// No description provided for @signUpButtonText.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUpButtonText;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @myBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'My Balance'**
  String get myBalanceLabel;

  /// No description provided for @upgradePlanAction.
  ///
  /// In en, this message translates to:
  /// **'Upgrade Plan'**
  String get upgradePlanAction;

  /// No description provided for @myAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'My Address'**
  String get myAddressTitle;

  /// No description provided for @mainAddressChip.
  ///
  /// In en, this message translates to:
  /// **'Main Address'**
  String get mainAddressChip;

  /// No description provided for @ibanAccount.
  ///
  /// In en, this message translates to:
  /// **'IBAN Account'**
  String get ibanAccount;

  /// No description provided for @ibanAccountUpper.
  ///
  /// In en, this message translates to:
  /// **'IBAN ACCOUNT'**
  String get ibanAccountUpper;

  /// No description provided for @detailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsTitle;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get changeLanguage;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @helpAndFaq.
  ///
  /// In en, this message translates to:
  /// **'Help & FAQs'**
  String get helpAndFaq;

  /// No description provided for @logoutButton.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logoutButton;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @feePayTitle.
  ///
  /// In en, this message translates to:
  /// **'Fee Pay'**
  String get feePayTitle;

  /// No description provided for @sorryTitle.
  ///
  /// In en, this message translates to:
  /// **'Sorry!'**
  String get sorryTitle;

  /// No description provided for @notEnoughBalance.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have enough Balance!'**
  String get notEnoughBalance;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @nameField.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameField;

  /// No description provided for @addressField.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressField;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordTitle;

  /// No description provided for @oldPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Old Password'**
  String get oldPasswordTitle;

  /// No description provided for @oldPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your old password'**
  String get oldPasswordHint;

  /// No description provided for @newPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPasswordTitle;

  /// No description provided for @newPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your new password'**
  String get newPasswordHint;

  /// No description provided for @confirmPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordTitle;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your new password'**
  String get confirmPasswordHint;

  /// No description provided for @submitButton.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submitButton;

  /// No description provided for @newPasswordEmptyError.
  ///
  /// In en, this message translates to:
  /// **'New Password cannot be empty'**
  String get newPasswordEmptyError;

  /// No description provided for @newPasswordMinError.
  ///
  /// In en, this message translates to:
  /// **'New Password must be at least 6 characters long'**
  String get newPasswordMinError;

  /// No description provided for @verifyButton.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyButton;

  /// No description provided for @thankYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Thank You!'**
  String get thankYouTitle;

  /// No description provided for @sowTitle.
  ///
  /// In en, this message translates to:
  /// **'Source of Wealth Declaration'**
  String get sowTitle;

  /// No description provided for @occupationTitle.
  ///
  /// In en, this message translates to:
  /// **'Your occupations ?'**
  String get occupationTitle;

  /// No description provided for @occupationHint.
  ///
  /// In en, this message translates to:
  /// **'Write your occupations'**
  String get occupationHint;

  /// No description provided for @sourceOfFundsLabel.
  ///
  /// In en, this message translates to:
  /// **'Source of funds'**
  String get sourceOfFundsLabel;

  /// No description provided for @sourceOfFundsHint.
  ///
  /// In en, this message translates to:
  /// **'Select source of funds'**
  String get sourceOfFundsHint;

  /// No description provided for @uploadImageHint.
  ///
  /// In en, this message translates to:
  /// **'Upload image'**
  String get uploadImageHint;

  /// No description provided for @proofOfIncomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Proof of income'**
  String get proofOfIncomeLabel;

  /// No description provided for @signatureTapTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap to add signature'**
  String get signatureTapTitle;

  /// No description provided for @signatureTapPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Tap to add signature'**
  String get signatureTapPlaceholder;

  /// No description provided for @signatureThanksLabel.
  ///
  /// In en, this message translates to:
  /// **'Thanks for adding your signature'**
  String get signatureThanksLabel;

  /// No description provided for @signatureDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign here'**
  String get signatureDialogTitle;

  /// No description provided for @signatureResetButton.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get signatureResetButton;

  /// No description provided for @signatureSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get signatureSubmitButton;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @submittingText.
  ///
  /// In en, this message translates to:
  /// **'Submitting...'**
  String get submittingText;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A newer version of the app is available. Please update to continue.'**
  String get updateRequiredSubtitle;

  /// No description provided for @installedLabel.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get installedLabel;

  /// No description provided for @availableLabel.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get availableLabel;

  /// No description provided for @whatsNewLabel.
  ///
  /// In en, this message translates to:
  /// **'What’s new'**
  String get whatsNewLabel;

  /// No description provided for @updateNowButton.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNowButton;

  /// No description provided for @cantOpenStoreLink.
  ///
  /// In en, this message translates to:
  /// **'Can’t open the store?'**
  String get cantOpenStoreLink;

  /// No description provided for @serverErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Server Error'**
  String get serverErrorTitle;

  /// No description provided for @serverErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the server.\nPlease try again later.'**
  String get serverErrorDescription;

  /// No description provided for @pleaseCheckNetwork.
  ///
  /// In en, this message translates to:
  /// **'Please check network!'**
  String get pleaseCheckNetwork;

  /// No description provided for @tryAgainButtonText.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgainButtonText;

  /// No description provided for @noNetworkMessage.
  ///
  /// In en, this message translates to:
  /// **'Poor connection or no network available.'**
  String get noNetworkMessage;

  /// No description provided for @locationDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'You have to allow location to use this app.'**
  String get locationDeniedMessage;

  /// No description provided for @maintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'App is under maintenance'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceMessage.
  ///
  /// In en, this message translates to:
  /// **'We\'re working hard to improve the user experience. Stay tuned!'**
  String get maintenanceMessage;

  /// No description provided for @walletTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'Wallet Transfer'**
  String get walletTransferTitle;

  /// No description provided for @transferFrom.
  ///
  /// In en, this message translates to:
  /// **'Transfer from'**
  String get transferFrom;

  /// No description provided for @transferTo.
  ///
  /// In en, this message translates to:
  /// **'Transfer to'**
  String get transferTo;

  /// No description provided for @balanceWithCurrency.
  ///
  /// In en, this message translates to:
  /// **'Balance: {amount} {currency}'**
  String balanceWithCurrency(String amount, String currency);

  /// No description provided for @confirmTransferButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm Transfer'**
  String get confirmTransferButton;

  /// No description provided for @maxTransferMessage.
  ///
  /// In en, this message translates to:
  /// **'You can transfer at most {amount} {currency}.'**
  String maxTransferMessage(String amount, String currency);

  /// No description provided for @balanceCheckError.
  ///
  /// In en, this message translates to:
  /// **'Error checking balances'**
  String get balanceCheckError;

  /// No description provided for @insufficientBalance.
  ///
  /// In en, this message translates to:
  /// **'Insufficient balance'**
  String get insufficientBalance;

  /// No description provided for @successTitle.
  ///
  /// In en, this message translates to:
  /// **'Success!'**
  String get successTitle;

  /// No description provided for @selectCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Currency'**
  String get selectCurrencyTitle;

  /// No description provided for @searchCurrencyHint.
  ///
  /// In en, this message translates to:
  /// **'Search Currency'**
  String get searchCurrencyHint;

  /// No description provided for @transactionDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction details'**
  String get transactionDetailsTitle;

  /// No description provided for @transactionIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction ID'**
  String get transactionIdLabel;

  /// No description provided for @paymentModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Mode'**
  String get paymentModeLabel;

  /// No description provided for @typeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get typeLabel;

  /// No description provided for @paymentReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Reason'**
  String get paymentReasonLabel;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @beneficiaryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary Name'**
  String get beneficiaryNameLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @transactionDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction Date'**
  String get transactionDateLabel;

  /// No description provided for @typeMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message'**
  String get typeMessageHint;

  /// No description provided for @ticketClosedMessage.
  ///
  /// In en, this message translates to:
  /// **'This ticket has been closed'**
  String get ticketClosedMessage;

  /// No description provided for @attachmentImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get attachmentImage;

  /// No description provided for @attachmentPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get attachmentPdf;

  /// No description provided for @attachmentFileLabel.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get attachmentFileLabel;

  /// No description provided for @documentFileLabel.
  ///
  /// In en, this message translates to:
  /// **'Document.pdf'**
  String get documentFileLabel;

  /// No description provided for @uploadingLabel.
  ///
  /// In en, this message translates to:
  /// **'uploading…'**
  String get uploadingLabel;

  /// No description provided for @sendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get sendingLabel;

  /// No description provided for @seenLabel.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get seenLabel;

  /// No description provided for @supportTicketTitle.
  ///
  /// In en, this message translates to:
  /// **'Support Ticket'**
  String get supportTicketTitle;

  /// No description provided for @searchTicketsHint.
  ///
  /// In en, this message translates to:
  /// **'Search tickets'**
  String get searchTicketsHint;

  /// No description provided for @noTicketsText.
  ///
  /// In en, this message translates to:
  /// **'No tickets available right now'**
  String get noTicketsText;

  /// No description provided for @ticketPrefix.
  ///
  /// In en, this message translates to:
  /// **'Ticket -'**
  String get ticketPrefix;

  /// No description provided for @statusUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get statusUrgent;

  /// No description provided for @statusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get statusOpen;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @resubmitIdProof.
  ///
  /// In en, this message translates to:
  /// **'Resubmit your ID proof'**
  String get resubmitIdProof;

  /// No description provided for @resubmitAddressProof.
  ///
  /// In en, this message translates to:
  /// **'Resubmit your address proof'**
  String get resubmitAddressProof;

  /// No description provided for @resubmitSelfie.
  ///
  /// In en, this message translates to:
  /// **'Resubmit your selfie'**
  String get resubmitSelfie;

  /// No description provided for @continueText.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueText;

  /// No description provided for @passportFrontTitle.
  ///
  /// In en, this message translates to:
  /// **'Front page of your Passport'**
  String get passportFrontTitle;

  /// No description provided for @takePassportFrontInstruction.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of the front page of your Passport'**
  String get takePassportFrontInstruction;

  /// No description provided for @retakeButton.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retakeButton;

  /// No description provided for @frontIdTitle.
  ///
  /// In en, this message translates to:
  /// **'Front page of your\nID card/driving license'**
  String get frontIdTitle;

  /// No description provided for @captureIdBannerText.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of the front page of your\nID card/driving license. Please ensure all four corners are clearly visible.'**
  String get captureIdBannerText;

  /// No description provided for @backIdTitle.
  ///
  /// In en, this message translates to:
  /// **'Back page of your\nID card/driving license'**
  String get backIdTitle;

  /// No description provided for @captureIdBackBannerText.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of the back page of your\nID card/driving license. Please ensure all four corners are clearly visible.'**
  String get captureIdBackBannerText;

  /// No description provided for @cameraRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get cameraRetake;

  /// No description provided for @cameraCapture.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get cameraCapture;

  /// No description provided for @cameraConfirm.
  ///
  /// In en, this message translates to:
  /// **'Use photo'**
  String get cameraConfirm;

  /// No description provided for @faceStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get faceStart;

  /// No description provided for @faceStatusInitializing.
  ///
  /// In en, this message translates to:
  /// **'Initializing...'**
  String get faceStatusInitializing;

  /// No description provided for @faceStatusInitFailed.
  ///
  /// In en, this message translates to:
  /// **'Initialization failed'**
  String get faceStatusInitFailed;

  /// No description provided for @faceStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get faceStatusReady;

  /// No description provided for @faceStatusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get faceStatusProcessing;

  /// No description provided for @faceSecondImageMissing.
  ///
  /// In en, this message translates to:
  /// **'Please set the second image before matching!'**
  String get faceSecondImageMissing;

  /// No description provided for @toastSorryTitle.
  ///
  /// In en, this message translates to:
  /// **'Sorry!'**
  String get toastSorryTitle;

  /// No description provided for @selfieCaptureError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t capture your selfie properly. Please try again.'**
  String get selfieCaptureError;

  /// No description provided for @addressProofHeader.
  ///
  /// In en, this message translates to:
  /// **'Proof of Address'**
  String get addressProofHeader;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get commonProcessing;

  /// No description provided for @transferConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer Confirmation'**
  String get transferConfirmationTitle;

  /// No description provided for @detailTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction details'**
  String get detailTransactionTitle;

  /// No description provided for @accountNumberShort.
  ///
  /// In en, this message translates to:
  /// **'A/C'**
  String get accountNumberShort;

  /// No description provided for @swiftBicLabel.
  ///
  /// In en, this message translates to:
  /// **'BIC/SWIFT:'**
  String get swiftBicLabel;

  /// No description provided for @ibanLabel.
  ///
  /// In en, this message translates to:
  /// **'IBAN'**
  String get ibanLabel;

  /// No description provided for @ifscLabel.
  ///
  /// In en, this message translates to:
  /// **'IFSC'**
  String get ifscLabel;

  /// No description provided for @bankCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank Code'**
  String get bankCodeLabel;

  /// No description provided for @branchCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Branch Code'**
  String get branchCodeLabel;

  /// No description provided for @abaLabel.
  ///
  /// In en, this message translates to:
  /// **'ABA'**
  String get abaLabel;

  /// No description provided for @sortCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort Code'**
  String get sortCodeLabel;

  /// No description provided for @clabeLabel.
  ///
  /// In en, this message translates to:
  /// **'CLABE'**
  String get clabeLabel;

  /// No description provided for @cnapsLabel.
  ///
  /// In en, this message translates to:
  /// **'CNAPS'**
  String get cnapsLabel;

  /// No description provided for @bsbCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'BSB Code'**
  String get bsbCodeLabel;

  /// No description provided for @institutionNoLabel.
  ///
  /// In en, this message translates to:
  /// **'Institution No'**
  String get institutionNoLabel;

  /// No description provided for @paymentTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Type'**
  String get paymentTypeLabel;

  /// No description provided for @commissionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Commissions'**
  String get commissionsLabel;

  /// No description provided for @referenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get referenceLabel;

  /// No description provided for @exchangeAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Exchange Amount'**
  String get exchangeAmountLabel;

  /// No description provided for @exchangeRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Exchange Rate'**
  String get exchangeRateLabel;

  /// No description provided for @exchangeFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Exchange Fee'**
  String get exchangeFeeLabel;

  /// No description provided for @yourTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Total'**
  String get yourTotalLabel;

  /// No description provided for @primaryTransferButton.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get primaryTransferButton;

  /// No description provided for @verifyingFaceText.
  ///
  /// In en, this message translates to:
  /// **'Verifying face...'**
  String get verifyingFaceText;

  /// No description provided for @commonSorryBang.
  ///
  /// In en, this message translates to:
  /// **'Sorry!'**
  String get commonSorryBang;

  /// No description provided for @errorStartLiveness.
  ///
  /// In en, this message translates to:
  /// **'Unable to start liveness. Try again.'**
  String get errorStartLiveness;

  /// No description provided for @errorProfileMissing.
  ///
  /// In en, this message translates to:
  /// **'Profile or selfie missing.'**
  String get errorProfileMissing;

  /// No description provided for @successTxnTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction Success'**
  String get successTxnTitle;

  /// No description provided for @failedTxnTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction Failed!'**
  String get failedTxnTitle;

  /// No description provided for @homeButton.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeButton;

  /// No description provided for @dialogHey.
  ///
  /// In en, this message translates to:
  /// **'Hey!'**
  String get dialogHey;

  /// No description provided for @dialogOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get dialogOk;

  /// No description provided for @sendAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Transfer Amount'**
  String get sendAmountLabel;

  /// No description provided for @referenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get referenceTitle;

  /// No description provided for @referenceHint.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get referenceHint;

  /// No description provided for @purposePaymentLabel.
  ///
  /// In en, this message translates to:
  /// **'Purpose of Payment'**
  String get purposePaymentLabel;

  /// No description provided for @purposePaymentHint.
  ///
  /// In en, this message translates to:
  /// **'Select your purpose'**
  String get purposePaymentHint;

  /// No description provided for @selectAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Select Account'**
  String get selectAccountLabel;

  /// No description provided for @sharedCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Shared cost'**
  String get sharedCostLabel;

  /// No description provided for @yesLabel.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yesLabel;

  /// No description provided for @noLabel.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get noLabel;

  /// No description provided for @nextButton.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextButton;

  /// No description provided for @transactionFeesLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction Fees'**
  String get transactionFeesLabel;

  /// No description provided for @commonHeyBang.
  ///
  /// In en, this message translates to:
  /// **'Hey!'**
  String get commonHeyBang;

  /// No description provided for @doneScreenInstruction.
  ///
  /// In en, this message translates to:
  /// **'To complete your payment open your email and proceed with biometric recognition'**
  String get doneScreenInstruction;

  /// No description provided for @commonSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get commonSubmit;

  /// No description provided for @commonThankYouBang.
  ///
  /// In en, this message translates to:
  /// **'Thank You!'**
  String get commonThankYouBang;

  /// No description provided for @beneficiaryListTitle.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary List'**
  String get beneficiaryListTitle;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @noBeneficiaryTitle.
  ///
  /// In en, this message translates to:
  /// **'No Beneficiary'**
  String get noBeneficiaryTitle;

  /// No description provided for @accountTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get accountTypeLabel;

  /// No description provided for @commonSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get commonSend;

  /// No description provided for @tabDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get tabDetails;

  /// No description provided for @tabTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get tabTransactions;

  /// No description provided for @beneficiaryDetailsNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Ranjit Sing'**
  String get beneficiaryDetailsNamePlaceholder;

  /// No description provided for @totalSentLabel.
  ///
  /// In en, this message translates to:
  /// **'Total sent'**
  String get totalSentLabel;

  /// No description provided for @bicSwiftLabel.
  ///
  /// In en, this message translates to:
  /// **'BIC/Swift'**
  String get bicSwiftLabel;

  /// No description provided for @countryRegionLabel.
  ///
  /// In en, this message translates to:
  /// **'Country/region'**
  String get countryRegionLabel;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @addressPlaceholderMultiline.
  ///
  /// In en, this message translates to:
  /// **'Street line 1\nStreet line 2\nCity, ZIP'**
  String get addressPlaceholderMultiline;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard!'**
  String get copiedToClipboard;

  /// No description provided for @sampleBeneficiaryName.
  ///
  /// In en, this message translates to:
  /// **'Azad Hossain'**
  String get sampleBeneficiaryName;

  /// No description provided for @sampleReasonPayment.
  ///
  /// In en, this message translates to:
  /// **'exchange transaction'**
  String get sampleReasonPayment;

  /// No description provided for @tabIndividual.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get tabIndividual;

  /// No description provided for @tabBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get tabBusiness;

  /// No description provided for @ibanHint.
  ///
  /// In en, this message translates to:
  /// **' BE##x####*********'**
  String get ibanHint;

  /// No description provided for @ibanHelper.
  ///
  /// In en, this message translates to:
  /// **'27 alphanumeric characters. The first two characters are alphabetic, followed by two numbers and letter'**
  String get ibanHelper;

  /// No description provided for @firstMiddleNamesLabel.
  ///
  /// In en, this message translates to:
  /// **'First and middle names'**
  String get firstMiddleNamesLabel;

  /// No description provided for @firstMiddleNamesHint.
  ///
  /// In en, this message translates to:
  /// **'First and middle names'**
  String get firstMiddleNamesHint;

  /// No description provided for @lastNamesLabel.
  ///
  /// In en, this message translates to:
  /// **'Last name(s)'**
  String get lastNamesLabel;

  /// No description provided for @lastNameHint.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastNameHint;

  /// No description provided for @companyNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Company name'**
  String get companyNameLabel;

  /// No description provided for @companyNameHint.
  ///
  /// In en, this message translates to:
  /// **'Company name'**
  String get companyNameHint;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailHint;

  /// No description provided for @beneficiaryImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary image'**
  String get beneficiaryImageLabel;

  /// No description provided for @cardPinVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Pin Verification'**
  String get cardPinVerifyTitle;

  /// No description provided for @cardPinVerifySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter the 4-digit code to verify.'**
  String get cardPinVerifySubtitle;

  /// No description provided for @cardPinVerifyMismatch.
  ///
  /// In en, this message translates to:
  /// **'PIN does not match'**
  String get cardPinVerifyMismatch;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s the code?'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code sent to your mail here'**
  String get verifyEmailSubtitle;

  /// No description provided for @commonVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get commonVerify;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @activeTouchId.
  ///
  /// In en, this message translates to:
  /// **'Activate touch ID so you Don’t need\nto confirm your PIN every time you\nwant to send money'**
  String get activeTouchId;

  /// No description provided for @faceIdReadySnack.
  ///
  /// In en, this message translates to:
  /// **'Your Face ID is ready to use'**
  String get faceIdReadySnack;

  /// No description provided for @commonSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get commonSkip;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @stepOneTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s setup your bank account'**
  String get stepOneTitle;

  /// No description provided for @firstNameHint.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstNameHint;

  /// No description provided for @firstNameLabel.
  ///
  /// In en, this message translates to:
  /// **'First Name (as per bank account)'**
  String get firstNameLabel;

  /// No description provided for @lastNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Last Name (as per bank account)'**
  String get lastNameLabel;

  /// No description provided for @dobHint.
  ///
  /// In en, this message translates to:
  /// **'dd-mm-yy'**
  String get dobHint;

  /// No description provided for @dobLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get dobLabel;

  /// No description provided for @addressHint.
  ///
  /// In en, this message translates to:
  /// **'address'**
  String get addressHint;

  /// No description provided for @cityHint.
  ///
  /// In en, this message translates to:
  /// **'city'**
  String get cityHint;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @postalCodeHint.
  ///
  /// In en, this message translates to:
  /// **'postal code'**
  String get postalCodeHint;

  /// No description provided for @postalCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Postal Code'**
  String get postalCodeLabel;

  /// No description provided for @setPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your PIN'**
  String get setPinTitle;

  /// No description provided for @setPinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This PIN will be used to confirm sensitive actions like transfers and sign-ins.'**
  String get setPinSubtitle;

  /// No description provided for @commonSorry.
  ///
  /// In en, this message translates to:
  /// **'Sorry!'**
  String get commonSorry;

  /// No description provided for @shippingEnterAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your shipping address'**
  String get shippingEnterAddressTitle;

  /// No description provided for @shippingAddress.
  ///
  /// In en, this message translates to:
  /// **'Shipping address'**
  String get shippingAddress;

  /// No description provided for @shippingCity.
  ///
  /// In en, this message translates to:
  /// **'Shipping city'**
  String get shippingCity;

  /// No description provided for @shippingPostalCode.
  ///
  /// In en, this message translates to:
  /// **'Shipping Postal code'**
  String get shippingPostalCode;

  /// No description provided for @commonCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get commonCountry;

  /// No description provided for @commonSelectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select Country'**
  String get commonSelectCountry;

  /// No description provided for @planSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select a plan'**
  String get planSelectTitle;

  /// No description provided for @planSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Choose one plan'**
  String get planSelectHint;

  /// No description provided for @plansLinkText.
  ///
  /// In en, this message translates to:
  /// **'Tap this link to view all plans.'**
  String get plansLinkText;

  /// No description provided for @submittedLabel.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get submittedLabel;

  /// No description provided for @completedLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedLabel;

  /// No description provided for @firstNameTitle.
  ///
  /// In en, this message translates to:
  /// **'First name (as per bank account)'**
  String get firstNameTitle;

  /// No description provided for @lastNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Last name (as per bank account)'**
  String get lastNameTitle;

  /// No description provided for @emailAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Email Account'**
  String get emailAccountTitle;

  /// No description provided for @passwordTitle.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordTitle;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @stepCounter.
  ///
  /// In en, this message translates to:
  /// **'Step {current}/{total}'**
  String stepCounter(int current, int total);

  /// No description provided for @nationalityTitle.
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get nationalityTitle;

  /// No description provided for @phoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneTitle;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'Write your phone number'**
  String get phoneHint;

  /// No description provided for @dobTitle.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get dobTitle;

  /// No description provided for @genderTitle.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get genderTitle;

  /// No description provided for @maleLabel.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get maleLabel;

  /// No description provided for @femaleLabel.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get femaleLabel;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @countryTitle.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get countryTitle;

  /// No description provided for @residenceAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Residence Address'**
  String get residenceAddressTitle;

  /// No description provided for @residenceAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Write your residence address'**
  String get residenceAddressHint;

  /// No description provided for @cityTitle.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityTitle;

  /// No description provided for @postalCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Postal code (if you don\'t have one, type N/A)'**
  String get postalCodeTitle;

  /// No description provided for @taxNumberTitle.
  ///
  /// In en, this message translates to:
  /// **'Tax number (If you don\'t have, type N/A)'**
  String get taxNumberTitle;

  /// No description provided for @taxNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Tax Number'**
  String get taxNumberHint;

  /// No description provided for @sourceOfFundsTitle.
  ///
  /// In en, this message translates to:
  /// **'Source of funds'**
  String get sourceOfFundsTitle;

  /// No description provided for @purposeOfAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Purpose of account'**
  String get purposeOfAccountTitle;

  /// No description provided for @purposeOfAccountHint.
  ///
  /// In en, this message translates to:
  /// **'Why are you opening this account?'**
  String get purposeOfAccountHint;

  /// No description provided for @loginVerifyMessagePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter the verification code sent to your email.'**
  String get loginVerifyMessagePlaceholder;

  /// No description provided for @cameraUsePhoto.
  ///
  /// In en, this message translates to:
  /// **'Use photo'**
  String get cameraUsePhoto;

  /// No description provided for @kycSubmittingTitle.
  ///
  /// In en, this message translates to:
  /// **'Verifying your identity'**
  String get kycSubmittingTitle;

  /// No description provided for @kycSubmittingMessage.
  ///
  /// In en, this message translates to:
  /// **'We’re submitting your KYC. This may take a moment.'**
  String get kycSubmittingMessage;

  /// No description provided for @idFrontCaptureTitle.
  ///
  /// In en, this message translates to:
  /// **'ID / Driver’s license (front)'**
  String get idFrontCaptureTitle;

  /// No description provided for @idFrontCaptureInfo.
  ///
  /// In en, this message translates to:
  /// **'Make sure all four corners are visible and the details are clear.'**
  String get idFrontCaptureInfo;

  /// No description provided for @passportCaptureTitle.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get passportCaptureTitle;

  /// No description provided for @passportCaptureInfo.
  ///
  /// In en, this message translates to:
  /// **'Make sure your passport details page is fully visible and readable.'**
  String get passportCaptureInfo;

  /// No description provided for @kycNoDocTypes.
  ///
  /// In en, this message translates to:
  /// **'No document types available.'**
  String get kycNoDocTypes;

  /// No description provided for @passportCaptureHint.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of the front page of your Passport'**
  String get passportCaptureHint;

  /// No description provided for @captureFrontInstructionId.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of the front page of your\nID card/driving license'**
  String get captureFrontInstructionId;

  /// No description provided for @frontPreviewTitleId.
  ///
  /// In en, this message translates to:
  /// **'Front page of your\nID card/driving license'**
  String get frontPreviewTitleId;

  /// No description provided for @captureBackInstructionId.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of the back page of your\nID card/driving license'**
  String get captureBackInstructionId;

  /// No description provided for @backPreviewTitleId.
  ///
  /// In en, this message translates to:
  /// **'Back page of your\nID card/driving license'**
  String get backPreviewTitleId;

  /// No description provided for @faceSetSecondImageWarning.
  ///
  /// In en, this message translates to:
  /// **'Please set the second image before matching!'**
  String get faceSetSecondImageWarning;

  /// No description provided for @commonStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get commonStart;

  /// No description provided for @notePdfOnly.
  ///
  /// In en, this message translates to:
  /// **'Note: Only PDF files are accepted.'**
  String get notePdfOnly;

  /// No description provided for @uploadAddressProofCta.
  ///
  /// In en, this message translates to:
  /// **'Upload Address Proof (PDF only)'**
  String get uploadAddressProofCta;

  /// No description provided for @pdfSelected.
  ///
  /// In en, this message translates to:
  /// **'PDF selected.'**
  String get pdfSelected;

  /// No description provided for @pdfOnlyError.
  ///
  /// In en, this message translates to:
  /// **'Unsupported file type. Please upload a PDF document.'**
  String get pdfOnlyError;

  /// No description provided for @filePickFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to pick file. Try again.'**
  String get filePickFailed;

  /// No description provided for @pdfOnlySnack.
  ///
  /// In en, this message translates to:
  /// **'Only PDF files are accepted for address proof.'**
  String get pdfOnlySnack;

  /// No description provided for @cameraAddressInstruction.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of your address proof'**
  String get cameraAddressInstruction;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPasswordTitle;

  /// No description provided for @errorNewPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'New Password cannot be empty'**
  String get errorNewPasswordEmpty;

  /// No description provided for @errorNewPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'New Password must be at least 6 characters long'**
  String get errorNewPasswordShort;

  /// No description provided for @errorConfirmPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password cannot be empty'**
  String get errorConfirmPasswordEmpty;

  /// No description provided for @errorPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get errorPasswordsMismatch;

  /// No description provided for @updateButton.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateButton;

  /// No description provided for @toastSorry.
  ///
  /// In en, this message translates to:
  /// **'Sorry!'**
  String get toastSorry;

  /// No description provided for @toastHey.
  ///
  /// In en, this message translates to:
  /// **'Hey!'**
  String get toastHey;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get loginButton;

  /// No description provided for @loginFaceVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s verify your biometric'**
  String get loginFaceVerifyTitle;

  /// No description provided for @loginFaceVerifyContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get loginFaceVerifyContinue;

  /// No description provided for @loginFaceVerifyProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get loginFaceVerifyProcessing;

  /// No description provided for @loginFaceVerifyFail.
  ///
  /// In en, this message translates to:
  /// **'Biometric didn\'t match'**
  String get loginFaceVerifyFail;

  /// No description provided for @upgradeAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade App'**
  String get upgradeAppTitle;

  /// No description provided for @onlineMessage.
  ///
  /// In en, this message translates to:
  /// **'You are online'**
  String get onlineMessage;

  /// No description provided for @offlineMessage.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get offlineMessage;

  /// No description provided for @noRoute.
  ///
  /// In en, this message translates to:
  /// **'No Route Exist'**
  String get noRoute;

  /// No description provided for @noRouteDefinedPrefix.
  ///
  /// In en, this message translates to:
  /// **'No rout defined for '**
  String get noRouteDefinedPrefix;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @signup.
  ///
  /// In en, this message translates to:
  /// **'Signup'**
  String get signup;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'Or'**
  String get or;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'terms and conditions'**
  String get termsAndConditions;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send otp'**
  String get sendOtp;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get invalidEmail;

  /// No description provided for @fieldCannotBeBlank.
  ///
  /// In en, this message translates to:
  /// **'This field can\'t be blank'**
  String get fieldCannotBeBlank;

  /// No description provided for @invalidEmailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or phone number'**
  String get invalidEmailOrPhone;

  /// No description provided for @passwordNotMatched.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordNotMatched;

  /// No description provided for @invalidFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid format'**
  String get invalidFormat;

  /// No description provided for @invalidPasswordRule.
  ///
  /// In en, this message translates to:
  /// **'Must contain at least 6 characters, 1 digit, 1 special and 1 capital character'**
  String get invalidPasswordRule;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumber;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @wrongCodeLength.
  ///
  /// In en, this message translates to:
  /// **'Should be 4 characters'**
  String get wrongCodeLength;

  /// No description provided for @onlyDigits.
  ///
  /// In en, this message translates to:
  /// **'Only digits are allowed'**
  String get onlyDigits;

  /// No description provided for @confirmOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get confirmOtp;

  /// No description provided for @otpNumberSent.
  ///
  /// In en, this message translates to:
  /// **'We have sent an OTP number'**
  String get otpNumberSent;

  /// No description provided for @otpNotReceived.
  ///
  /// In en, this message translates to:
  /// **'Did not receive the code?'**
  String get otpNotReceived;

  /// No description provided for @otpNotReceivedResend.
  ///
  /// In en, this message translates to:
  /// **'Did not receive the code?\nResend'**
  String get otpNotReceivedResend;

  /// No description provided for @openFreeAccount.
  ///
  /// In en, this message translates to:
  /// **'Open a free bank account'**
  String get openFreeAccount;

  /// No description provided for @countryOfResidence.
  ///
  /// In en, this message translates to:
  /// **'Country of residence'**
  String get countryOfResidence;

  /// No description provided for @nextStep.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextStep;

  /// No description provided for @personalData.
  ///
  /// In en, this message translates to:
  /// **'Personal data'**
  String get personalData;

  /// No description provided for @residenceAddress.
  ///
  /// In en, this message translates to:
  /// **'Residence Address'**
  String get residenceAddress;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @salary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get salary;

  /// No description provided for @deliveryAddressDifferentQuestion.
  ///
  /// In en, this message translates to:
  /// **'is your delivery address same from residence address?'**
  String get deliveryAddressDifferentQuestion;

  /// No description provided for @deliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery Address'**
  String get deliveryAddress;

  /// No description provided for @whereDoYouWork.
  ///
  /// In en, this message translates to:
  /// **'Where do you work?'**
  String get whereDoYouWork;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @selectGenderMessage.
  ///
  /// In en, this message translates to:
  /// **'For legal reason, you can select only one of the\nfollowing options.'**
  String get selectGenderMessage;

  /// No description provided for @kycProcess.
  ///
  /// In en, this message translates to:
  /// **'KYC Process'**
  String get kycProcess;

  /// No description provided for @documentNumber.
  ///
  /// In en, this message translates to:
  /// **'Document number for verification.'**
  String get documentNumber;

  /// No description provided for @sendPicIdProof.
  ///
  /// In en, this message translates to:
  /// **'Send a front and a back picture of your ID proof'**
  String get sendPicIdProof;

  /// No description provided for @frontPic.
  ///
  /// In en, this message translates to:
  /// **'front photo'**
  String get frontPic;

  /// No description provided for @backPic.
  ///
  /// In en, this message translates to:
  /// **'back photo'**
  String get backPic;

  /// No description provided for @complete.
  ///
  /// In en, this message translates to:
  /// **'COMPLETE'**
  String get complete;

  /// No description provided for @recordVideo.
  ///
  /// In en, this message translates to:
  /// **'Record video now'**
  String get recordVideo;

  /// No description provided for @yesOrNoNote.
  ///
  /// In en, this message translates to:
  /// **'Yes or NO (if NO show delivery address screen)'**
  String get yesOrNoNote;

  /// No description provided for @pinIsNecessary.
  ///
  /// In en, this message translates to:
  /// **'This pin is necessary for confirm all transactions'**
  String get pinIsNecessary;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @userIdKey.
  ///
  /// In en, this message translates to:
  /// **'user_id'**
  String get userIdKey;

  /// No description provided for @mobileNumberKey.
  ///
  /// In en, this message translates to:
  /// **'mobile_number'**
  String get mobileNumberKey;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent!'**
  String get requestSent;

  /// No description provided for @requestSentMessage.
  ///
  /// In en, this message translates to:
  /// **'as soon as our compliance team verifies\nyour data you will receive a confirmation\nemail.\n\nVerification can take up to 48 hours'**
  String get requestSentMessage;

  /// No description provided for @thankYou.
  ///
  /// In en, this message translates to:
  /// **'Thanks you!'**
  String get thankYou;

  /// No description provided for @savePin.
  ///
  /// In en, this message translates to:
  /// **'Save Pin'**
  String get savePin;

  /// No description provided for @useTouchId.
  ///
  /// In en, this message translates to:
  /// **'Use Touch ID to\nauthorise payments'**
  String get useTouchId;

  /// No description provided for @activateNow.
  ///
  /// In en, this message translates to:
  /// **'Activate Now'**
  String get activateNow;

  /// No description provided for @skipThis.
  ///
  /// In en, this message translates to:
  /// **'Skip This'**
  String get skipThis;

  /// No description provided for @newCardOrder.
  ///
  /// In en, this message translates to:
  /// **'New card order'**
  String get newCardOrder;

  /// No description provided for @userIdToken.
  ///
  /// In en, this message translates to:
  /// **'token'**
  String get userIdToken;

  /// No description provided for @pinKey.
  ///
  /// In en, this message translates to:
  /// **'pin'**
  String get pinKey;

  /// No description provided for @usingBiometricAuthKey.
  ///
  /// In en, this message translates to:
  /// **'biometric_auth'**
  String get usingBiometricAuthKey;

  /// No description provided for @mobileNumberCountryIdKey.
  ///
  /// In en, this message translates to:
  /// **'mobile_number_country_id'**
  String get mobileNumberCountryIdKey;

  /// No description provided for @scanTouchId.
  ///
  /// In en, this message translates to:
  /// **'Scan your fingerprint or Face ID'**
  String get scanTouchId;

  /// No description provided for @selectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select country'**
  String get selectCountry;

  /// No description provided for @invalidAccountNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid account number'**
  String get invalidAccountNumber;

  /// No description provided for @errorLongPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'ERROR PLACEHOLDER (long text)'**
  String get errorLongPlaceholder;

  /// No description provided for @paymentTypeQrPay.
  ///
  /// In en, this message translates to:
  /// **'qr_pay'**
  String get paymentTypeQrPay;

  /// No description provided for @paymentTypeVoucherCode.
  ///
  /// In en, this message translates to:
  /// **'voucher_code'**
  String get paymentTypeVoucherCode;

  /// No description provided for @paymentTypeLoadCard.
  ///
  /// In en, this message translates to:
  /// **'load_card'**
  String get paymentTypeLoadCard;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot your Password?'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubTitle.
  ///
  /// In en, this message translates to:
  /// **'Don\'t worry, it happens. We\'ll help you get back into your account. Please enter your email address below.'**
  String get forgotPasswordSubTitle;

  /// No description provided for @getCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Get Your Code?'**
  String get getCodeTitle;

  /// No description provided for @verifyOtpButton.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtpButton;

  /// No description provided for @toastThankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank You!'**
  String get toastThankYou;

  /// No description provided for @appbarMasterNodeTitle.
  ///
  /// In en, this message translates to:
  /// **'MasterNode'**
  String get appbarMasterNodeTitle;

  /// No description provided for @labelMasternodeId.
  ///
  /// In en, this message translates to:
  /// **'Masternode Id'**
  String get labelMasternodeId;

  /// No description provided for @labelPaidProfit.
  ///
  /// In en, this message translates to:
  /// **'Paid Profit'**
  String get labelPaidProfit;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @sheetBuyVirtualMaster.
  ///
  /// In en, this message translates to:
  /// **'Buy Virtual Master'**
  String get sheetBuyVirtualMaster;

  /// No description provided for @sheetTitleNodeWord.
  ///
  /// In en, this message translates to:
  /// **'Node'**
  String get sheetTitleNodeWord;

  /// No description provided for @sheetHowManyMasternodes.
  ///
  /// In en, this message translates to:
  /// **'How many masternodes\ndo you want to purchase?'**
  String get sheetHowManyMasternodes;

  /// No description provided for @sheetDropdownPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'dropdown'**
  String get sheetDropdownPlaceholder;

  /// No description provided for @sheetMasterNodePrice.
  ///
  /// In en, this message translates to:
  /// **'MasterNode Price'**
  String get sheetMasterNodePrice;

  /// No description provided for @sheetProfitPerDay.
  ///
  /// In en, this message translates to:
  /// **'Profit per day'**
  String get sheetProfitPerDay;

  /// No description provided for @sheetTotalPaymentDays.
  ///
  /// In en, this message translates to:
  /// **'Total payment days'**
  String get sheetTotalPaymentDays;

  /// No description provided for @sheetTotalCostMasternode.
  ///
  /// In en, this message translates to:
  /// **'Total Cost Masternode'**
  String get sheetTotalCostMasternode;

  /// No description provided for @actionAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get actionAccept;

  /// No description provided for @buttonPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get buttonPay;

  /// No description provided for @appbarInvestmentMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Investment Menu'**
  String get appbarInvestmentMenuTitle;

  /// No description provided for @menuStaking.
  ///
  /// In en, this message translates to:
  /// **'Staking'**
  String get menuStaking;

  /// No description provided for @menuVirtualMasterNode.
  ///
  /// In en, this message translates to:
  /// **'Virtual Master Node'**
  String get menuVirtualMasterNode;

  /// No description provided for @menuCDG.
  ///
  /// In en, this message translates to:
  /// **'CDG'**
  String get menuCDG;

  /// No description provided for @menuCloudMining.
  ///
  /// In en, this message translates to:
  /// **'Cloud Mining'**
  String get menuCloudMining;

  /// No description provided for @titleMasterNodeDashboard.
  ///
  /// In en, this message translates to:
  /// **'MasterNode Dashboard'**
  String get titleMasterNodeDashboard;

  /// No description provided for @labelAvailableBalance.
  ///
  /// In en, this message translates to:
  /// **'Available balance'**
  String get labelAvailableBalance;

  /// No description provided for @labelTotalMasterNode.
  ///
  /// In en, this message translates to:
  /// **'Total MasterNode :'**
  String get labelTotalMasterNode;

  /// No description provided for @buttonBuyVirtualMasternode.
  ///
  /// In en, this message translates to:
  /// **'Buy Virtual MasterNode'**
  String get buttonBuyVirtualMasternode;

  /// No description provided for @sectionTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get sectionTransactions;

  /// No description provided for @labelIdShort.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get labelIdShort;

  /// No description provided for @labelProfitGenerated.
  ///
  /// In en, this message translates to:
  /// **'Profit Generated'**
  String get labelProfitGenerated;

  /// No description provided for @appbarInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get appbarInvestment;

  /// No description provided for @appbarDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get appbarDashboard;

  /// No description provided for @daysSuffix.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get daysSuffix;

  /// No description provided for @dropdownPayWith.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get dropdownPayWith;

  /// No description provided for @dropdownSelectIban.
  ///
  /// In en, this message translates to:
  /// **'Select Iban'**
  String get dropdownSelectIban;

  /// No description provided for @labelYouHaveToPay.
  ///
  /// In en, this message translates to:
  /// **'You have to pay: {amount} {currency}'**
  String labelYouHaveToPay(Object amount, Object currency);

  /// No description provided for @termsIHaveRead.
  ///
  /// In en, this message translates to:
  /// **'I have read the '**
  String get termsIHaveRead;

  /// No description provided for @termsAndAgreement.
  ///
  /// In en, this message translates to:
  /// **'terms and agreement'**
  String get termsAndAgreement;

  /// No description provided for @titleInvestmentDashboard.
  ///
  /// In en, this message translates to:
  /// **'Investment Dashboard'**
  String get titleInvestmentDashboard;

  /// No description provided for @stakingTitle.
  ///
  /// In en, this message translates to:
  /// **'Staking'**
  String get stakingTitle;

  /// No description provided for @guaranteedEarningsUpToPrefix.
  ///
  /// In en, this message translates to:
  /// **'Guaranteed earnings up to'**
  String get guaranteedEarningsUpToPrefix;

  /// No description provided for @perMonthSuffix.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get perMonthSuffix;

  /// No description provided for @profitCreditedEveryMonth.
  ///
  /// In en, this message translates to:
  /// **'Profit credited every month'**
  String get profitCreditedEveryMonth;

  /// No description provided for @unlockInvestmentWhenever.
  ///
  /// In en, this message translates to:
  /// **'You can unlock your investment\nwhenever you want'**
  String get unlockInvestmentWhenever;

  /// No description provided for @buttonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get buttonNext;

  /// No description provided for @buyVirtualMasterNodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy Virtual Master Node'**
  String get buyVirtualMasterNodeTitle;

  /// No description provided for @upToPrefix.
  ///
  /// In en, this message translates to:
  /// **'up to'**
  String get upToPrefix;

  /// No description provided for @profitInPrefix.
  ///
  /// In en, this message translates to:
  /// **'Profit in'**
  String get profitInPrefix;

  /// No description provided for @yearsSuffix.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get yearsSuffix;

  /// No description provided for @dailyProfitPayment.
  ///
  /// In en, this message translates to:
  /// **'Daily profit payment'**
  String get dailyProfitPayment;

  /// No description provided for @serviceNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Service Not Available'**
  String get serviceNotAvailable;

  /// No description provided for @sheetDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get sheetDevice;

  /// No description provided for @specTotalMachines.
  ///
  /// In en, this message translates to:
  /// **'Total Machines'**
  String get specTotalMachines;

  /// No description provided for @specTotalHashrateThs.
  ///
  /// In en, this message translates to:
  /// **'Total Hashrate (TH/s)'**
  String get specTotalHashrateThs;

  /// No description provided for @specTotalElectricityCostUsd.
  ///
  /// In en, this message translates to:
  /// **'Total Electricity Cost (USD)'**
  String get specTotalElectricityCostUsd;

  /// No description provided for @specTotalPowerKw.
  ///
  /// In en, this message translates to:
  /// **'Total Power (kW)'**
  String get specTotalPowerKw;

  /// No description provided for @specElectricityPerKwh.
  ///
  /// In en, this message translates to:
  /// **'Electricity (per kWh)'**
  String get specElectricityPerKwh;

  /// No description provided for @specNextEnergyCostDate.
  ///
  /// In en, this message translates to:
  /// **'Next Energy Cost Date'**
  String get specNextEnergyCostDate;

  /// No description provided for @cloudMiningTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud Mining'**
  String get cloudMiningTitle;

  /// No description provided for @totalHashrateLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Hashrate (TH/s)'**
  String get totalHashrateLabel;

  /// No description provided for @totalPowerLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Power (kW)'**
  String get totalPowerLabel;

  /// No description provided for @btcAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Btc Address:'**
  String get btcAddressLabel;

  /// No description provided for @addressCopied.
  ///
  /// In en, this message translates to:
  /// **'Address copied'**
  String get addressCopied;

  /// No description provided for @orderNow.
  ///
  /// In en, this message translates to:
  /// **'Order Now'**
  String get orderNow;

  /// No description provided for @poolMining.
  ///
  /// In en, this message translates to:
  /// **'Pool Mining'**
  String get poolMining;

  /// No description provided for @tabActive.
  ///
  /// In en, this message translates to:
  /// **'Active :'**
  String get tabActive;

  /// No description provided for @tabInProcess.
  ///
  /// In en, this message translates to:
  /// **'In process :'**
  String get tabInProcess;

  /// No description provided for @modelLabel.
  ///
  /// In en, this message translates to:
  /// **'Model:'**
  String get modelLabel;

  /// No description provided for @totalMachineLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Machine:'**
  String get totalMachineLabel;

  /// No description provided for @totalHashrateThLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Hashrate TH:'**
  String get totalHashrateThLabel;

  /// No description provided for @totalElectricityCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Electricity Cost:'**
  String get totalElectricityCostLabel;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get errorUnknown;

  /// No description provided for @appbarDeviceList.
  ///
  /// In en, this message translates to:
  /// **'Device List'**
  String get appbarDeviceList;

  /// No description provided for @emptyNoDevices.
  ///
  /// In en, this message translates to:
  /// **'No devices found'**
  String get emptyNoDevices;

  /// No description provided for @buttonOrderNow.
  ///
  /// In en, this message translates to:
  /// **'Order Now'**
  String get buttonOrderNow;

  /// No description provided for @labelUnknownModel.
  ///
  /// In en, this message translates to:
  /// **'Unknown model'**
  String get labelUnknownModel;

  /// No description provided for @labelTotalCost.
  ///
  /// In en, this message translates to:
  /// **'Total Cost'**
  String get labelTotalCost;

  /// No description provided for @specPowerKw.
  ///
  /// In en, this message translates to:
  /// **'Power (KW)'**
  String get specPowerKw;

  /// No description provided for @specDailyEnergyCost.
  ///
  /// In en, this message translates to:
  /// **'Daily energy cost'**
  String get specDailyEnergyCost;

  /// No description provided for @specHashrateThs.
  ///
  /// In en, this message translates to:
  /// **'Hashrate (TH/s)'**
  String get specHashrateThs;

  /// No description provided for @specDailyRevenueUsd.
  ///
  /// In en, this message translates to:
  /// **'Daily revenue (USD)'**
  String get specDailyRevenueUsd;

  /// No description provided for @specDailyNetProfit.
  ///
  /// In en, this message translates to:
  /// **'Daily Net Profit'**
  String get specDailyNetProfit;

  /// No description provided for @headerStakeableDevices.
  ///
  /// In en, this message translates to:
  /// **'Stakeable Devices'**
  String get headerStakeableDevices;

  /// No description provided for @selectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected:'**
  String get selectedLabel;

  /// No description provided for @labelSerialNumber.
  ///
  /// In en, this message translates to:
  /// **'Serial Number'**
  String get labelSerialNumber;

  /// No description provided for @toastSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success!'**
  String get toastSuccess;

  /// No description provided for @appbarOrderPreview.
  ///
  /// In en, this message translates to:
  /// **'Order Preview'**
  String get appbarOrderPreview;

  /// No description provided for @labelDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get labelDevice;

  /// No description provided for @labelQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get labelQuantity;

  /// No description provided for @specDailyRevenue.
  ///
  /// In en, this message translates to:
  /// **'Daily Revenue'**
  String get specDailyRevenue;

  /// No description provided for @labelMachineSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Machine Subtotal'**
  String get labelMachineSubtotal;

  /// No description provided for @labelElectricityUpfront.
  ///
  /// In en, this message translates to:
  /// **'Electricity Upfront'**
  String get labelElectricityUpfront;

  /// No description provided for @labelTotalPay.
  ///
  /// In en, this message translates to:
  /// **'Total Pay'**
  String get labelTotalPay;

  /// No description provided for @dropdownSelectAccount.
  ///
  /// In en, this message translates to:
  /// **'Select Account'**
  String get dropdownSelectAccount;

  /// No description provided for @dropdownHintSelectAccount.
  ///
  /// In en, this message translates to:
  /// **'Select Account'**
  String get dropdownHintSelectAccount;

  /// No description provided for @labelAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get labelAccount;

  /// No description provided for @buttonPayAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String buttonPayAmount(Object amount);

  /// No description provided for @titleCdgMasternode.
  ///
  /// In en, this message translates to:
  /// **'CDG Masternode'**
  String get titleCdgMasternode;

  /// No description provided for @labelCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get labelCost;

  /// No description provided for @labelPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get labelPrice;

  /// No description provided for @buttonBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buttonBuy;

  /// No description provided for @errorFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get errorFailed;

  /// No description provided for @appbarStakeOverview.
  ///
  /// In en, this message translates to:
  /// **'Stake Overview'**
  String get appbarStakeOverview;

  /// No description provided for @labelSelectedDevice.
  ///
  /// In en, this message translates to:
  /// **'Selected Device'**
  String get labelSelectedDevice;

  /// No description provided for @labelBase.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get labelBase;

  /// No description provided for @labelBoostPayout.
  ///
  /// In en, this message translates to:
  /// **'Boost payout'**
  String get labelBoostPayout;

  /// No description provided for @labelBoostPayPercent.
  ///
  /// In en, this message translates to:
  /// **'Boost pay ({pct}%)'**
  String labelBoostPayPercent(Object pct);

  /// No description provided for @labelTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get labelTotalAmount;

  /// No description provided for @labelShipmentCost.
  ///
  /// In en, this message translates to:
  /// **'Shipment Cost'**
  String get labelShipmentCost;

  /// No description provided for @perDaySuffix.
  ///
  /// In en, this message translates to:
  /// **'per day'**
  String get perDaySuffix;

  /// No description provided for @earnPerDayWithMinimum.
  ///
  /// In en, this message translates to:
  /// **'Earn {perDay} per day, with a minimum equivalent of {minDaily} daily.'**
  String earnPerDayWithMinimum(Object perDay, Object minDaily);

  /// No description provided for @receiveCoinEvery24hNoDelays.
  ///
  /// In en, this message translates to:
  /// **'Receive your {coin} every 24 hours, with no delays'**
  String receiveCoinEvery24hNoDelays(Object coin);

  /// No description provided for @earningsWithdrawAnytime.
  ///
  /// In en, this message translates to:
  /// **'Your earnings are withdrawable at any time'**
  String get earningsWithdrawAnytime;

  /// No description provided for @activateMasternodePassiveIncome.
  ///
  /// In en, this message translates to:
  /// **'Activate your masternode and enjoy passive income effortlessly.'**
  String get activateMasternodePassiveIncome;

  /// No description provided for @buttonDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get buttonDashboard;

  /// No description provided for @totalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total Paid'**
  String get totalPaid;

  /// No description provided for @tabDailyRewards.
  ///
  /// In en, this message translates to:
  /// **'Daily Rewards'**
  String get tabDailyRewards;

  /// No description provided for @tabOnlineHours.
  ///
  /// In en, this message translates to:
  /// **'Online Hours'**
  String get tabOnlineHours;

  /// No description provided for @onlineHoursInfo.
  ///
  /// In en, this message translates to:
  /// **'• 0:00-24:00 (CET +0), 24 Hours'**
  String get onlineHoursInfo;

  /// No description provided for @errorLaunch.
  ///
  /// In en, this message translates to:
  /// **'Could not launch'**
  String get errorLaunch;

  /// No description provided for @errorInsufficientBalance.
  ///
  /// In en, this message translates to:
  /// **'Insufficient balance'**
  String get errorInsufficientBalance;

  /// No description provided for @appbarCdgMasternode.
  ///
  /// In en, this message translates to:
  /// **'CDG Masternode'**
  String get appbarCdgMasternode;

  /// No description provided for @btnOrderMasternode.
  ///
  /// In en, this message translates to:
  /// **'Order Masternode'**
  String get btnOrderMasternode;

  /// No description provided for @btnActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get btnActive;

  /// No description provided for @btnStake.
  ///
  /// In en, this message translates to:
  /// **'Stake'**
  String get btnStake;

  /// No description provided for @btnUnstake.
  ///
  /// In en, this message translates to:
  /// **'Unstake'**
  String get btnUnstake;

  /// No description provided for @dialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get dialogConfirm;

  /// No description provided for @dialogYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get dialogYes;

  /// No description provided for @dialogNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get dialogNo;

  /// No description provided for @dialogAreYouSureAction.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to {action}?'**
  String dialogAreYouSureAction(Object action);

  /// No description provided for @tabWorking.
  ///
  /// In en, this message translates to:
  /// **'Working : {count}'**
  String tabWorking(Object count);

  /// No description provided for @tabDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices : {count}'**
  String tabDevices(Object count);

  /// No description provided for @tabOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline : {count}'**
  String tabOffline(Object count);

  /// No description provided for @labelOrderId.
  ///
  /// In en, this message translates to:
  /// **'Order Id'**
  String get labelOrderId;

  /// No description provided for @sheetBuyType.
  ///
  /// In en, this message translates to:
  /// **'Buy {type}'**
  String sheetBuyType(Object type);

  /// No description provided for @labelQuantityQ.
  ///
  /// In en, this message translates to:
  /// **'Quantity?'**
  String get labelQuantityQ;

  /// No description provided for @titlePayWith.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get titlePayWith;

  /// No description provided for @hintSelectIban.
  ///
  /// In en, this message translates to:
  /// **'Select IBAN'**
  String get hintSelectIban;

  /// No description provided for @termsReadPrefix.
  ///
  /// In en, this message translates to:
  /// **'I have read the '**
  String get termsReadPrefix;

  /// No description provided for @sheetReferFriend.
  ///
  /// In en, this message translates to:
  /// **'Refer to your friend'**
  String get sheetReferFriend;

  /// No description provided for @hintWriteName.
  ///
  /// In en, this message translates to:
  /// **'Write Name'**
  String get hintWriteName;

  /// No description provided for @labelName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get labelName;

  /// No description provided for @hintWriteEmail.
  ///
  /// In en, this message translates to:
  /// **'Write Email Address'**
  String get hintWriteEmail;

  /// No description provided for @labelEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get labelEmail;

  /// No description provided for @buttonSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get buttonSend;

  /// No description provided for @convertTitle.
  ///
  /// In en, this message translates to:
  /// **'Convert {from} to {to}'**
  String convertTitle(Object from, Object to);

  /// No description provided for @hintEnterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter amount'**
  String get hintEnterAmount;

  /// No description provided for @labelSellCoin.
  ///
  /// In en, this message translates to:
  /// **'Sell {coin}'**
  String labelSellCoin(Object coin);

  /// No description provided for @labelCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current Balance'**
  String get labelCurrentBalance;

  /// No description provided for @labelYouWillGet.
  ///
  /// In en, this message translates to:
  /// **'You will get'**
  String get labelYouWillGet;

  /// No description provided for @buttonConvert.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get buttonConvert;

  /// No description provided for @successConversion.
  ///
  /// In en, this message translates to:
  /// **'Conversion Success'**
  String get successConversion;

  /// No description provided for @buttonHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get buttonHome;

  /// No description provided for @orderSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Success'**
  String get orderSuccessTitle;

  /// No description provided for @addressDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Address Details'**
  String get addressDetailsTitle;

  /// No description provided for @buttonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get buttonConfirm;

  /// No description provided for @surnameCompanyHint.
  ///
  /// In en, this message translates to:
  /// **'Write your surname/company'**
  String get surnameCompanyHint;

  /// No description provided for @surnameCompanyLabel.
  ///
  /// In en, this message translates to:
  /// **'Surname/Company'**
  String get surnameCompanyLabel;

  /// No description provided for @mobileNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number (Enter your mobile number with country code, e.g., +1 1 XXXX XXXX)'**
  String get mobileNumberHint;

  /// No description provided for @mobileNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number (Enter your mobile number with country code, e.g., +1 1 XXXX XXXX)'**
  String get mobileNumberLabel;

  /// No description provided for @stateHint.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get stateHint;

  /// No description provided for @stateLabel.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get stateLabel;

  /// No description provided for @selectCountryHint.
  ///
  /// In en, this message translates to:
  /// **'Select Country'**
  String get selectCountryHint;

  /// No description provided for @countryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get countryLabel;

  /// No description provided for @selectCountryDialog.
  ///
  /// In en, this message translates to:
  /// **'Select Country'**
  String get selectCountryDialog;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @titleActiveCdg.
  ///
  /// In en, this message translates to:
  /// **'Active CDG'**
  String get titleActiveCdg;

  /// No description provided for @activateYourCdgDevice.
  ///
  /// In en, this message translates to:
  /// **'Activate your CDG Device'**
  String get activateYourCdgDevice;

  /// No description provided for @activateTakesAboutOneMinute.
  ///
  /// In en, this message translates to:
  /// **'It will only take about 1 minute'**
  String get activateTakesAboutOneMinute;

  /// No description provided for @qrCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'QR Code'**
  String get qrCodeLabel;

  /// No description provided for @qrCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code under the device'**
  String get qrCodeHint;

  /// No description provided for @qrInfoSecurity.
  ///
  /// In en, this message translates to:
  /// **'We need to make sure your details match the QR. We will keep your data secure and confidential.'**
  String get qrInfoSecurity;

  /// No description provided for @verificationCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get verificationCode;

  /// No description provided for @buttonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get buttonContinue;

  /// No description provided for @activationFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Activation Fee'**
  String get activationFeeLabel;

  /// No description provided for @payWithLabel.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get payWithLabel;

  /// No description provided for @selectLabel.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectLabel;

  /// No description provided for @acceptTerms.
  ///
  /// In en, this message translates to:
  /// **'I accept the Terms and Conditions'**
  String get acceptTerms;

  /// No description provided for @submitLabel.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submitLabel;

  /// No description provided for @activationSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Activation Success'**
  String get activationSuccessTitle;

  /// No description provided for @pleaseSelectAccountFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select an account first.'**
  String get pleaseSelectAccountFirst;

  /// No description provided for @buyGiftCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Comprar tarjeta regalo'**
  String get buyGiftCardTitle;

  /// No description provided for @feesDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Fees Details'**
  String get feesDetailsTitle;

  /// No description provided for @orderConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirmar pedido'**
  String get orderConfirm;

  /// No description provided for @currentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current Balance'**
  String get currentBalance;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No Transaction'**
  String get noTransactions;

  /// No description provided for @transactionLogsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction Logs'**
  String get transactionLogsTitle;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @transactionTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction Type'**
  String get transactionTypeLabel;

  /// No description provided for @merchantLabel.
  ///
  /// In en, this message translates to:
  /// **'Merchant'**
  String get merchantLabel;

  /// No description provided for @merchantNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Merchant Name'**
  String get merchantNameLabel;

  /// No description provided for @merchantCityLabel.
  ///
  /// In en, this message translates to:
  /// **'Merchant City'**
  String get merchantCityLabel;

  /// No description provided for @merchantCountryLabel.
  ///
  /// In en, this message translates to:
  /// **'Merchant Country'**
  String get merchantCountryLabel;

  /// No description provided for @detailsShow.
  ///
  /// In en, this message translates to:
  /// **'Show\nDetails'**
  String get detailsShow;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareYourGiftCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Your Gift Card'**
  String get shareYourGiftCardTitle;

  /// No description provided for @enterNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Name'**
  String get enterNameHint;

  /// No description provided for @enterEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Email'**
  String get enterEmailHint;

  /// No description provided for @giftCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Gift Card'**
  String get giftCardTitle;

  /// No description provided for @areYouSure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get areYouSure;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cardNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Card Number'**
  String get cardNumberLabel;

  /// No description provided for @expiryDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get expiryDateLabel;

  /// No description provided for @cvvLabel.
  ///
  /// In en, this message translates to:
  /// **'CVV'**
  String get cvvLabel;

  /// No description provided for @giftCardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Gift Cards'**
  String get giftCardsTitle;

  /// No description provided for @giftCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buy gift cards for everyone on your list!\nFind the perfect gift for anyone.'**
  String get giftCardSubtitle;

  /// No description provided for @buttonBuyGiftCard.
  ///
  /// In en, this message translates to:
  /// **'Buy Gift Card'**
  String get buttonBuyGiftCard;

  /// No description provided for @sectionCardList.
  ///
  /// In en, this message translates to:
  /// **'Card List'**
  String get sectionCardList;

  /// No description provided for @emptyNoCardsPurchased.
  ///
  /// In en, this message translates to:
  /// **'Card not purchased yet'**
  String get emptyNoCardsPurchased;

  /// No description provided for @exportPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get exportPdfTitle;

  /// No description provided for @fromLabel.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromLabel;

  /// No description provided for @toLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toLabel;

  /// No description provided for @dateHint.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get dateHint;

  /// No description provided for @sendStatementToEmail.
  ///
  /// In en, this message translates to:
  /// **'Send Statement To Email'**
  String get sendStatementToEmail;

  /// No description provided for @transactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactionsTitle;

  /// No description provided for @noTransaction.
  ///
  /// In en, this message translates to:
  /// **'No Transaction'**
  String get noTransaction;

  /// No description provided for @selectBothDates.
  ///
  /// In en, this message translates to:
  /// **'Please select both dates.'**
  String get selectBothDates;

  /// No description provided for @notificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notificationTitle;

  /// No description provided for @noNotification.
  ///
  /// In en, this message translates to:
  /// **'No Notification'**
  String get noNotification;

  /// No description provided for @notificationRemoved.
  ///
  /// In en, this message translates to:
  /// **'Notification has been removed'**
  String get notificationRemoved;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'ok'**
  String get ok;

  /// No description provided for @appbarBuyGiftCard.
  ///
  /// In en, this message translates to:
  /// **'Buy Gift Card'**
  String get appbarBuyGiftCard;

  /// No description provided for @labelAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get labelAmount;

  /// No description provided for @fieldSelectCard.
  ///
  /// In en, this message translates to:
  /// **'Select Card'**
  String get fieldSelectCard;

  /// No description provided for @fieldSelectIban.
  ///
  /// In en, this message translates to:
  /// **'Select IBAN'**
  String get fieldSelectIban;

  /// No description provided for @kycVerifyLeading.
  ///
  /// In en, this message translates to:
  /// **'Verify your'**
  String get kycVerifyLeading;

  /// No description provided for @kycVerifyTrailingIdentity.
  ///
  /// In en, this message translates to:
  /// **'identity'**
  String get kycVerifyTrailingIdentity;

  /// No description provided for @errorFetchAccessToken.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch access token'**
  String get errorFetchAccessToken;

  /// No description provided for @createVirtualIbanTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Virtual IBAN'**
  String get createVirtualIbanTitle;

  /// No description provided for @createVirtualAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Virtual Account'**
  String get createVirtualAccountTitle;

  /// No description provided for @createVirtualIbanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Easily generate virtual IBANs for seamless international transactions.'**
  String get createVirtualIbanSubtitle;

  /// No description provided for @createVirtualAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Easily generate virtual Accounts for seamless international transactions.'**
  String get createVirtualAccountSubtitle;

  /// No description provided for @selectCurrency.
  ///
  /// In en, this message translates to:
  /// **'Select currency'**
  String get selectCurrency;

  /// No description provided for @selectIban.
  ///
  /// In en, this message translates to:
  /// **'Select IBAN'**
  String get selectIban;

  /// No description provided for @selectAccount.
  ///
  /// In en, this message translates to:
  /// **'Select Account'**
  String get selectAccount;

  /// No description provided for @writeLabel.
  ///
  /// In en, this message translates to:
  /// **'Write label'**
  String get writeLabel;

  /// No description provided for @label.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get label;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @createIbanAppBar.
  ///
  /// In en, this message translates to:
  /// **'Create IBAN'**
  String get createIbanAppBar;

  /// No description provided for @createAccountAppBar.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccountAppBar;

  /// No description provided for @depositTitle.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get depositTitle;

  /// No description provided for @withdrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdrawTitle;

  /// No description provided for @depositAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Deposit Amount'**
  String get depositAmountLabel;

  /// No description provided for @withdrawAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Withdraw Amount'**
  String get withdrawAmountLabel;

  /// No description provided for @kycPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Please wait while we verify your information, after while you will be redirected to your dashboard.'**
  String get kycPendingMessage;

  /// No description provided for @buttonLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get buttonLogout;

  /// No description provided for @ibanAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'IBAN Accounts'**
  String get ibanAccountsTitle;

  /// No description provided for @yourAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Accounts'**
  String get yourAccountsTitle;

  /// No description provided for @ibanCopied.
  ///
  /// In en, this message translates to:
  /// **'IBAN number copied'**
  String get ibanCopied;

  /// No description provided for @accountNumberCopied.
  ///
  /// In en, this message translates to:
  /// **'Account number copied'**
  String get accountNumberCopied;

  /// No description provided for @bicCopied.
  ///
  /// In en, this message translates to:
  /// **'BIC number copied'**
  String get bicCopied;

  /// No description provided for @createNewIban.
  ///
  /// In en, this message translates to:
  /// **'Create new IBAN account'**
  String get createNewIban;

  /// No description provided for @createNewAccount.
  ///
  /// In en, this message translates to:
  /// **'Create new Account'**
  String get createNewAccount;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get exportPdf;

  /// No description provided for @buttonOk.
  ///
  /// In en, this message translates to:
  /// **'Ok'**
  String get buttonOk;

  /// No description provided for @buttonView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get buttonView;

  /// No description provided for @feesLabel.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get feesLabel;

  /// No description provided for @buttonGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get buttonGoBack;

  /// No description provided for @tabLocal.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get tabLocal;

  /// No description provided for @tabSwift.
  ///
  /// In en, this message translates to:
  /// **'Swift'**
  String get tabSwift;

  /// No description provided for @domesticTransfersOnly.
  ///
  /// In en, this message translates to:
  /// **'For domestic transfers only'**
  String get domesticTransfersOnly;

  /// No description provided for @crossBorderTransfersOnly.
  ///
  /// In en, this message translates to:
  /// **'For cross-border transfers only'**
  String get crossBorderTransfersOnly;

  /// No description provided for @labelBeneficiary.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary'**
  String get labelBeneficiary;

  /// No description provided for @labelBankName.
  ///
  /// In en, this message translates to:
  /// **'Bank Name'**
  String get labelBankName;

  /// No description provided for @labelBankAddress.
  ///
  /// In en, this message translates to:
  /// **'Bank Address'**
  String get labelBankAddress;

  /// No description provided for @labelReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get labelReference;

  /// No description provided for @labelNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get labelNote;

  /// No description provided for @infoProtectedDepositTitle.
  ///
  /// In en, this message translates to:
  /// **'Protected Deposit'**
  String get infoProtectedDepositTitle;

  /// No description provided for @infoProtectedDepositBody.
  ///
  /// In en, this message translates to:
  /// **'Your money is protected by the Local Deposit Guarantee Scheme.'**
  String get infoProtectedDepositBody;

  /// No description provided for @infoCrossPlatformTitle.
  ///
  /// In en, this message translates to:
  /// **'Cross-platform transfer'**
  String get infoCrossPlatformTitle;

  /// No description provided for @infoCrossPlatformBody.
  ///
  /// In en, this message translates to:
  /// **'Receive transfers from Euro bank into your Payment Account using these details.'**
  String get infoCrossPlatformBody;

  /// No description provided for @documentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documentsTitle;

  /// No description provided for @accountStatement.
  ///
  /// In en, this message translates to:
  /// **'Account Statement'**
  String get accountStatement;

  /// No description provided for @toastCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard!'**
  String get toastCopied;

  /// No description provided for @exchangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Exchange'**
  String get exchangeTitle;

  /// No description provided for @searchCurrency.
  ///
  /// In en, this message translates to:
  /// **'Search Currency'**
  String get searchCurrency;

  /// No description provided for @balancePrefix.
  ///
  /// In en, this message translates to:
  /// **'Balance:'**
  String balancePrefix(Object amount);

  /// No description provided for @convertButton.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get convertButton;

  /// No description provided for @maxConvertMessage.
  ///
  /// In en, this message translates to:
  /// **'You can convert up to {max}.'**
  String maxConvertMessage(Object max);

  /// No description provided for @ticketOpenDefault.
  ///
  /// In en, this message translates to:
  /// **'You have an open support ticket. Tap here to view.'**
  String get ticketOpenDefault;

  /// No description provided for @balanceTitle.
  ///
  /// In en, this message translates to:
  /// **'YOUR BALANCE'**
  String get balanceTitle;

  /// Title for staking overview screen with coin symbol.
  ///
  /// In en, this message translates to:
  /// **'{symbol} Staking Overview'**
  String stakingOverviewTitle(String symbol);

  /// No description provided for @totalAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmountLabel;

  /// No description provided for @totalProfitLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Profit'**
  String get totalProfitLabel;

  /// No description provided for @thisMonthsProfitLabel.
  ///
  /// In en, this message translates to:
  /// **'This Month\'s Profit'**
  String get thisMonthsProfitLabel;

  /// No description provided for @dailyProfitLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily Profit'**
  String get dailyProfitLabel;

  /// No description provided for @stakeLogsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stake Logs'**
  String get stakeLogsTitle;

  /// No description provided for @stopDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Do you want to stop?'**
  String get stopDialogTitle;

  /// No description provided for @stopDialogDesc.
  ///
  /// In en, this message translates to:
  /// **'You will lose profit.'**
  String get stopDialogDesc;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @profitLog.
  ///
  /// In en, this message translates to:
  /// **'Profit Log'**
  String get profitLog;

  /// No description provided for @logInvest.
  ///
  /// In en, this message translates to:
  /// **'Invest: {amount} {coin}'**
  String logInvest(String amount, String coin);

  /// No description provided for @logProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit: {amount} {coin}'**
  String logProfit(String amount, String coin);

  /// No description provided for @logPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period: {period}'**
  String logPeriod(String period);

  /// No description provided for @logStatus.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String logStatus(String status);

  /// No description provided for @heyTitle.
  ///
  /// In en, this message translates to:
  /// **'Hey!'**
  String get heyTitle;

  /// No description provided for @profitLogsTitle.
  ///
  /// In en, this message translates to:
  /// **'Profit Logs'**
  String get profitLogsTitle;

  /// No description provided for @profitLabel.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get profitLabel;

  /// No description provided for @periodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get periodLabel;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logout;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notAvailable;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceLabel;

  /// No description provided for @availableBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Available Balance'**
  String get availableBalanceLabel;

  /// No description provided for @stakingProfitLabel.
  ///
  /// In en, this message translates to:
  /// **'Staking Profit'**
  String get stakingProfitLabel;

  /// No description provided for @periodValue.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =0 {0 Months} one {# Month} other {# Months}}'**
  String periodValue(num months);

  /// No description provided for @enterAmountHint.
  ///
  /// In en, this message translates to:
  /// **'000.00'**
  String get enterAmountHint;

  /// No description provided for @amountFieldEmptyError.
  ///
  /// In en, this message translates to:
  /// **'Please enter an amount'**
  String get amountFieldEmptyError;

  /// No description provided for @amountFieldMinError.
  ///
  /// In en, this message translates to:
  /// **'Amount must be at least {min}'**
  String amountFieldMinError(String min);

  /// No description provided for @coinRate.
  ///
  /// In en, this message translates to:
  /// **'1 {coin} = {price}'**
  String coinRate(String coin, String price);

  /// No description provided for @continueCta.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueCta;

  /// No description provided for @stakeDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stake Details'**
  String get stakeDetailsTitle;

  /// No description provided for @myStakeLabel.
  ///
  /// In en, this message translates to:
  /// **'My Stake'**
  String get myStakeLabel;

  /// No description provided for @commissionLabel.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get commissionLabel;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @stakingAboutText.
  ///
  /// In en, this message translates to:
  /// **'When you send a staking request, the request status will be processing. Our administrator will review it and activate the service; then your profit will start. If you unfreeze, the profit made for this month will be lost because the cancellation request arrives before the profit date.'**
  String get stakingAboutText;

  /// No description provided for @newStakingRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'New Staking Request'**
  String get newStakingRequestTitle;

  /// No description provided for @requestAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Request Amount'**
  String get requestAmountLabel;

  /// No description provided for @durationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get durationLabel;

  /// No description provided for @selectPeriodHint.
  ///
  /// In en, this message translates to:
  /// **'Select period'**
  String get selectPeriodHint;

  /// No description provided for @selectIbanHint.
  ///
  /// In en, this message translates to:
  /// **'Select Iban'**
  String get selectIbanHint;

  /// No description provided for @durationOption.
  ///
  /// In en, this message translates to:
  /// **'{month} Month (Profit {profit}% Per Month)'**
  String durationOption(String month, String profit);

  /// No description provided for @ibanOption.
  ///
  /// In en, this message translates to:
  /// **'{label} ({balance} {currency})'**
  String ibanOption(String label, String balance, String currency);

  /// No description provided for @monthlyProfitLine.
  ///
  /// In en, this message translates to:
  /// **'Your Monthly Profit: {value} {coin}'**
  String monthlyProfitLine(String value, String coin);

  /// No description provided for @payableLine.
  ///
  /// In en, this message translates to:
  /// **'You have to pay: {value} {currency}'**
  String payableLine(String value, String currency);

  /// No description provided for @noteWithText.
  ///
  /// In en, this message translates to:
  /// **'Note: {text}'**
  String noteWithText(String text);

  /// No description provided for @sendRequestCta.
  ///
  /// In en, this message translates to:
  /// **'Send Request'**
  String get sendRequestCta;

  /// No description provided for @euroTitle.
  ///
  /// In en, this message translates to:
  /// **'Euro'**
  String get euroTitle;

  /// No description provided for @myCashPortfolio.
  ///
  /// In en, this message translates to:
  /// **'My cash portfolio'**
  String get myCashPortfolio;

  /// No description provided for @depositCta.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get depositCta;

  /// No description provided for @withdrawCta.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdrawCta;

  /// No description provided for @reviewTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Transaction'**
  String get reviewTransactionTitle;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get goBack;

  /// No description provided for @selectNetwork.
  ///
  /// In en, this message translates to:
  /// **'Select Network'**
  String get selectNetwork;

  /// No description provided for @copyAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy Address'**
  String get copyAddress;

  /// No description provided for @shareAddress.
  ///
  /// In en, this message translates to:
  /// **'Share Address'**
  String get shareAddress;

  /// No description provided for @selectNetworkLabel.
  ///
  /// In en, this message translates to:
  /// **'Select Network'**
  String get selectNetworkLabel;

  /// No description provided for @amountHint.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountHint;

  /// No description provided for @amountRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter an amount'**
  String get amountRequired;

  /// No description provided for @amountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get amountInvalid;

  /// No description provided for @maxShort.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get maxShort;

  /// No description provided for @enterAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Address'**
  String get enterAddressHint;

  /// No description provided for @addressRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter an address'**
  String get addressRequired;

  /// No description provided for @qrShort.
  ///
  /// In en, this message translates to:
  /// **'QR'**
  String get qrShort;

  /// No description provided for @memoLabel.
  ///
  /// In en, this message translates to:
  /// **'Memo'**
  String get memoLabel;

  /// No description provided for @memoHint.
  ///
  /// In en, this message translates to:
  /// **'Memo'**
  String get memoHint;

  /// No description provided for @sendCta.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendCta;

  /// No description provided for @currencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyTitle;

  /// No description provided for @yourPortfolioCryptoLabel.
  ///
  /// In en, this message translates to:
  /// **'YOUR PORTFOLIO CRYPTO'**
  String get yourPortfolioCryptoLabel;

  /// No description provided for @cashPortfolioTab.
  ///
  /// In en, this message translates to:
  /// **'Cash Portfolio'**
  String get cashPortfolioTab;

  /// No description provided for @cryptoPortfolioTab.
  ///
  /// In en, this message translates to:
  /// **'Crypto Portfolio'**
  String get cryptoPortfolioTab;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @toastThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank You!'**
  String get toastThanks;

  /// No description provided for @toastTxnConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Transaction has been confirmed'**
  String get toastTxnConfirmed;

  /// No description provided for @toastTxnCancelled.
  ///
  /// In en, this message translates to:
  /// **'Transaction has been cancelled'**
  String get toastTxnCancelled;

  /// No description provided for @buy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buy;

  /// No description provided for @sell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get sell;

  /// No description provided for @detailTransaction.
  ///
  /// In en, this message translates to:
  /// **'Detail Transaction'**
  String get detailTransaction;

  /// No description provided for @orderType.
  ///
  /// In en, this message translates to:
  /// **'Order type'**
  String get orderType;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @selectChoiceToConvert.
  ///
  /// In en, this message translates to:
  /// **'Select this choice to perform the conversion'**
  String get selectChoiceToConvert;

  /// No description provided for @swipeToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Swipe to confirm'**
  String get swipeToConfirm;

  /// No description provided for @symbolPrice.
  ///
  /// In en, this message translates to:
  /// **'{symbol} price'**
  String symbolPrice(String symbol);

  /// No description provided for @cryptoWalletTitle.
  ///
  /// In en, this message translates to:
  /// **'Crypto Wallet'**
  String get cryptoWalletTitle;

  /// No description provided for @sellButton.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get sellButton;

  /// No description provided for @buyButton.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buyButton;

  /// No description provided for @activitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get activitiesTitle;

  /// No description provided for @buyPrefix.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buyPrefix;

  /// No description provided for @sellPrefix.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get sellPrefix;

  /// No description provided for @buyAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Buy Amount'**
  String get buyAmountLabel;

  /// No description provided for @sellAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Sell Amount'**
  String get sellAmountLabel;

  /// No description provided for @maxButton.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get maxButton;

  /// No description provided for @dashboardCardsTitle.
  ///
  /// In en, this message translates to:
  /// **'DASHBOARD CARDS'**
  String get dashboardCardsTitle;

  /// No description provided for @topup.
  ///
  /// In en, this message translates to:
  /// **'Topup'**
  String get topup;

  /// No description provided for @balanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balanceLabel;

  /// No description provided for @cardNumber.
  ///
  /// In en, this message translates to:
  /// **'Card Number'**
  String get cardNumber;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @expiryLabel.
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get expiryLabel;

  /// No description provided for @searchTransactionHint.
  ///
  /// In en, this message translates to:
  /// **'search transaction...'**
  String get searchTransactionHint;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayLabel;

  /// No description provided for @cardBeneficiaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Beneficiary'**
  String get cardBeneficiaryTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchHint;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @noBeneficiary.
  ///
  /// In en, this message translates to:
  /// **'No Beneficiary'**
  String get noBeneficiary;

  /// No description provided for @addBeneficiaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Beneficiary'**
  String get addBeneficiaryTitle;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @cardNumberLast4.
  ///
  /// In en, this message translates to:
  /// **'Card Number (Last 4 Digit)'**
  String get cardNumberLast4;

  /// No description provided for @loadCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Load Card'**
  String get loadCardTitle;

  /// No description provided for @payButton.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get payButton;

  /// No description provided for @cardToCardFeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Card To Card Fee'**
  String get cardToCardFeeTitle;

  /// No description provided for @feeLabel.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get feeLabel;

  /// No description provided for @totalPayLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Pay'**
  String get totalPayLabel;

  /// No description provided for @confirmButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmButton;

  /// No description provided for @useBiometricsHint.
  ///
  /// In en, this message translates to:
  /// **'Use Finger Print or Face ID'**
  String get useBiometricsHint;

  /// No description provided for @cardTitle.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get cardTitle;

  /// No description provided for @cardDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Details'**
  String get cardDetailsTitle;

  /// No description provided for @cardNumberCopied.
  ///
  /// In en, this message translates to:
  /// **'Card number copied'**
  String get cardNumberCopied;

  /// No description provided for @cardBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Blocked'**
  String get cardBlockedTitle;

  /// No description provided for @reactivateCardButton.
  ///
  /// In en, this message translates to:
  /// **'Reactivated Card'**
  String get reactivateCardButton;

  /// No description provided for @receivedCardQuestion.
  ///
  /// In en, this message translates to:
  /// **'Have you received your card?'**
  String get receivedCardQuestion;

  /// No description provided for @receivedCardDesc.
  ///
  /// In en, this message translates to:
  /// **'Your card has been assigned and shipped, if you have received the card, activate withdrawals and payments'**
  String get receivedCardDesc;

  /// No description provided for @activateCardButton.
  ///
  /// In en, this message translates to:
  /// **'Activate Card'**
  String get activateCardButton;

  /// No description provided for @payFrom.
  ///
  /// In en, this message translates to:
  /// **'Pay from'**
  String get payFrom;

  /// No description provided for @labelMain.
  ///
  /// In en, this message translates to:
  /// **'Label (MAIN)'**
  String get labelMain;

  /// No description provided for @topupWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Topup Warning'**
  String get topupWarningTitle;

  /// No description provided for @cardToCardTransfer.
  ///
  /// In en, this message translates to:
  /// **'Card To Card Transfer'**
  String get cardToCardTransfer;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @dateLabelWithValue.
  ///
  /// In en, this message translates to:
  /// **'Date: {date}'**
  String dateLabelWithValue(Object date);

  /// No description provided for @activateYourCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Active your card'**
  String get activateYourCardTitle;

  /// No description provided for @topupAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Topup Amount'**
  String get topupAmountLabel;

  /// No description provided for @selectIbanTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Iban'**
  String get selectIbanTitle;

  /// No description provided for @totalFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Fee'**
  String get totalFeeLabel;

  /// No description provided for @confirmYourTopupTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your Topup'**
  String get confirmYourTopupTitle;

  /// No description provided for @cardSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Setting'**
  String get cardSettingsTitle;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change Pin'**
  String get changePin;

  /// No description provided for @changePinPrompt.
  ///
  /// In en, this message translates to:
  /// **'Do you want to change pin?'**
  String get changePinPrompt;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @blockCard.
  ///
  /// In en, this message translates to:
  /// **'Block Card'**
  String get blockCard;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @cardLimitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Limits'**
  String get cardLimitsTitle;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @maxAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Max Amount'**
  String get maxAmountLabel;

  /// No description provided for @maxAttemptsLabel.
  ///
  /// In en, this message translates to:
  /// **'Max Attempts'**
  String get maxAttemptsLabel;

  /// No description provided for @currencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyLabel;

  /// No description provided for @notSelectedYet.
  ///
  /// In en, this message translates to:
  /// **'Not selected yet'**
  String get notSelectedYet;

  /// No description provided for @cardLimitDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Limit'**
  String get cardLimitDialogTitle;

  /// No description provided for @deleteCardLimitPrompt.
  ///
  /// In en, this message translates to:
  /// **'Do you want to delete your card limit?'**
  String get deleteCardLimitPrompt;

  /// No description provided for @limitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Limits'**
  String get limitsTitle;

  /// No description provided for @dailyLimitHint.
  ///
  /// In en, this message translates to:
  /// **'daily limit'**
  String get dailyLimitHint;

  /// No description provided for @contactlessLimitHint.
  ///
  /// In en, this message translates to:
  /// **'contactless limit'**
  String get contactlessLimitHint;

  /// No description provided for @posDailyLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'POS Daily Limit'**
  String get posDailyLimitLabel;

  /// No description provided for @contactlessLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'Contactless Limit'**
  String get contactlessLimitLabel;

  /// No description provided for @cardDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Dashboard'**
  String get cardDashboardTitle;

  /// No description provided for @cardRequestedMsg.
  ///
  /// In en, this message translates to:
  /// **'Your card is currently in \"Requested\" status. We’ll notify you as soon as it’s approved and ready to use.'**
  String get cardRequestedMsg;

  /// No description provided for @chooseCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Card'**
  String get chooseCardTitle;

  /// No description provided for @physicalLabel.
  ///
  /// In en, this message translates to:
  /// **'Physical'**
  String get physicalLabel;

  /// No description provided for @virtualLabel.
  ///
  /// In en, this message translates to:
  /// **'Virtual'**
  String get virtualLabel;

  /// No description provided for @debitCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get debitCardTitle;

  /// No description provided for @debitCardDesc.
  ///
  /// In en, this message translates to:
  /// **'You can assign your debit card to your IBAN and pay with your account funds.'**
  String get debitCardDesc;

  /// No description provided for @prepaidCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepaid Card'**
  String get prepaidCardTitle;

  /// No description provided for @prepaidCardDesc.
  ///
  /// In en, this message translates to:
  /// **'You can top up your prepaid card using an IBAN account.'**
  String get prepaidCardDesc;

  /// No description provided for @cardWithoutHolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Without Card Holder name printed'**
  String get cardWithoutHolderTitle;

  /// No description provided for @cardWithoutHolderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fast shipping, cards already produced'**
  String get cardWithoutHolderSubtitle;

  /// No description provided for @cardWithHolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Holder name printed'**
  String get cardWithHolderTitle;

  /// No description provided for @cardWithHolderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The card will be produced by the manufacturer and shipped with your name.'**
  String get cardWithHolderSubtitle;

  /// No description provided for @cardShippingDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Shipping Details'**
  String get cardShippingDetailsTitle;

  /// No description provided for @confirmOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Order'**
  String get confirmOrderTitle;

  /// No description provided for @payWith.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get payWith;

  /// No description provided for @cardCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Card Cost'**
  String get cardCostLabel;

  /// No description provided for @shippingCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Shipping Cost'**
  String get shippingCostLabel;

  /// No description provided for @totalCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Cost'**
  String get totalCostLabel;

  /// No description provided for @approveTip.
  ///
  /// In en, this message translates to:
  /// **'Tap \'Approve\' to verify the payment. If you do not recognize the purchase, decline.'**
  String get approveTip;

  /// No description provided for @approveButton.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approveButton;

  /// No description provided for @declineButton.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get declineButton;

  /// No description provided for @changePinTitle.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePinTitle;

  /// No description provided for @changePinConfirm.
  ///
  /// In en, this message translates to:
  /// **'Do you want to change pin?'**
  String get changePinConfirm;

  /// No description provided for @yesButton.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yesButton;

  /// No description provided for @noButton.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get noButton;

  /// No description provided for @blockCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Block Card'**
  String get blockCardTitle;

  /// No description provided for @blockButton.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockButton;

  /// No description provided for @cardLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Limit'**
  String get cardLimitTitle;

  /// No description provided for @addButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addButton;

  /// No description provided for @editButton.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editButton;

  /// No description provided for @deleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteButton;

  /// No description provided for @deleteCardLimitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Do you want to delete your card limit?'**
  String get deleteCardLimitConfirm;

  /// No description provided for @changePinScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePinScreenTitle;

  /// No description provided for @newPinLabel.
  ///
  /// In en, this message translates to:
  /// **'New PIN'**
  String get newPinLabel;

  /// No description provided for @confirmPinLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get confirmPinLabel;

  /// No description provided for @pinEnterPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter a 4-digit PIN'**
  String get pinEnterPrompt;

  /// No description provided for @pinDigitsExact.
  ///
  /// In en, this message translates to:
  /// **'PIN must be exactly 4 digits'**
  String get pinDigitsExact;

  /// No description provided for @pinReenterPrompt.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your 4-digit PIN'**
  String get pinReenterPrompt;

  /// No description provided for @pinsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match'**
  String get pinsDoNotMatch;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @waitingAssignedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your card has been ordered and is waiting to be assigned. You will see your card details here once assigned.'**
  String get waitingAssignedMessage;

  /// No description provided for @waitingAssignedButton.
  ///
  /// In en, this message translates to:
  /// **'waiting to be assigned'**
  String get waitingAssignedButton;

  /// No description provided for @searchTransactionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search transaction...'**
  String get searchTransactionPlaceholder;

  /// No description provided for @cardPayment.
  ///
  /// In en, this message translates to:
  /// **'Card Payment'**
  String get cardPayment;

  /// No description provided for @onlinePayment.
  ///
  /// In en, this message translates to:
  /// **'Online Payment'**
  String get onlinePayment;

  /// No description provided for @statusComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get statusComplete;

  /// No description provided for @addCardLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Card Limit'**
  String get addCardLimitTitle;

  /// No description provided for @updateCardLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Card Limit'**
  String get updateCardLimitTitle;

  /// No description provided for @selectCurrencyHint.
  ///
  /// In en, this message translates to:
  /// **'Select currency'**
  String get selectCurrencyHint;

  /// No description provided for @selectTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Select type'**
  String get selectTypeHint;

  /// No description provided for @fillAllFieldsMsg.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all required fields.'**
  String get fillAllFieldsMsg;

  /// No description provided for @missingLimitIdMsg.
  ///
  /// In en, this message translates to:
  /// **'Missing card limit ID.'**
  String get missingLimitIdMsg;

  /// No description provided for @searchCountryHint.
  ///
  /// In en, this message translates to:
  /// **'Search country'**
  String get searchCountryHint;

  /// No description provided for @noResultsText.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsText;

  /// No description provided for @clearSearchButton.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearSearchButton;

  /// No description provided for @loadingPrimary.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loadingPrimary;

  /// No description provided for @loadingHoldOn.
  ///
  /// In en, this message translates to:
  /// **'Just wait for a while…'**
  String get loadingHoldOn;

  /// No description provided for @loadingAlmostThere.
  ///
  /// In en, this message translates to:
  /// **'Almost there…'**
  String get loadingAlmostThere;

  /// No description provided for @loadingPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing things…'**
  String get loadingPreparing;

  /// No description provided for @trxOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get trxOk;

  /// No description provided for @trxApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get trxApprove;

  /// No description provided for @trxDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get trxDecline;

  /// No description provided for @trxInstruction.
  ///
  /// In en, this message translates to:
  /// **'Tap \'Approve\' to verify the payment. If you do not recognize the purchase, decline.'**
  String get trxInstruction;

  /// No description provided for @countryUnitedStates.
  ///
  /// In en, this message translates to:
  /// **'United States'**
  String get countryUnitedStates;

  /// No description provided for @dialogGreat.
  ///
  /// In en, this message translates to:
  /// **'Great!'**
  String get dialogGreat;

  /// No description provided for @dialogRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get dialogRetry;

  /// No description provided for @dialogUnderstood.
  ///
  /// In en, this message translates to:
  /// **'Understood'**
  String get dialogUnderstood;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @transactionFees.
  ///
  /// In en, this message translates to:
  /// **'Transaction Fees'**
  String get transactionFees;

  /// No description provided for @reference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get reference;

  /// No description provided for @transactionId.
  ///
  /// In en, this message translates to:
  /// **'Transaction Id'**
  String get transactionId;

  /// No description provided for @paymentMode.
  ///
  /// In en, this message translates to:
  /// **'Payment Mode'**
  String get paymentMode;

  /// No description provided for @transactionType.
  ///
  /// In en, this message translates to:
  /// **'Transaction Type'**
  String get transactionType;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @statements.
  ///
  /// In en, this message translates to:
  /// **'Statements'**
  String get statements;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @receivedLabel.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get receivedLabel;

  /// No description provided for @destinationAccount.
  ///
  /// In en, this message translates to:
  /// **'Destination account'**
  String get destinationAccount;

  /// No description provided for @beneficiaryName.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary name'**
  String get beneficiaryName;

  /// No description provided for @receiverIban.
  ///
  /// In en, this message translates to:
  /// **'Receiver IBAN'**
  String get receiverIban;

  /// No description provided for @receiverBic.
  ///
  /// In en, this message translates to:
  /// **'Receiver BIC'**
  String get receiverBic;

  /// No description provided for @recipientGets.
  ///
  /// In en, this message translates to:
  /// **'Recipient Gets'**
  String get recipientGets;

  /// No description provided for @convertAmount.
  ///
  /// In en, this message translates to:
  /// **'Convert Amount'**
  String get convertAmount;

  /// No description provided for @exchangeRate.
  ///
  /// In en, this message translates to:
  /// **'Exchange Rate'**
  String get exchangeRate;

  /// No description provided for @exchangeAmount.
  ///
  /// In en, this message translates to:
  /// **'Exchange Amount'**
  String get exchangeAmount;

  /// No description provided for @exchangeFee.
  ///
  /// In en, this message translates to:
  /// **'Exchange Fee'**
  String get exchangeFee;

  /// No description provided for @txsFee.
  ///
  /// In en, this message translates to:
  /// **'Txs Fee'**
  String get txsFee;

  /// No description provided for @yourTotal.
  ///
  /// In en, this message translates to:
  /// **'Your Total'**
  String get yourTotal;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteLabel;

  /// No description provided for @accountHolder.
  ///
  /// In en, this message translates to:
  /// **'Account Holder'**
  String get accountHolder;

  /// No description provided for @bicSwift.
  ///
  /// In en, this message translates to:
  /// **'BIC/SWIFT'**
  String get bicSwift;

  /// No description provided for @purposeOfPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Purpose of Payment'**
  String get purposeOfPaymentTitle;

  /// No description provided for @searchIbanHint.
  ///
  /// In en, this message translates to:
  /// **'Search IBAN'**
  String get searchIbanHint;

  /// No description provided for @ibanCopiedToast.
  ///
  /// In en, this message translates to:
  /// **'IBAN number copied'**
  String get ibanCopiedToast;

  /// No description provided for @bicCopiedToast.
  ///
  /// In en, this message translates to:
  /// **'BIC number copied'**
  String get bicCopiedToast;

  /// No description provided for @dashboardMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard Menu'**
  String get dashboardMenuTitle;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @sendTitle.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendTitle;

  /// No description provided for @cardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get cardsTitle;

  /// No description provided for @beneficiaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary'**
  String get beneficiaryTitle;

  /// No description provided for @investmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get investmentTitle;

  /// No description provided for @termsAndConditionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get termsAndConditionsTitle;

  /// No description provided for @acceptTermsLabel.
  ///
  /// In en, this message translates to:
  /// **'I accept the Terms & Conditions'**
  String get acceptTermsLabel;

  /// No description provided for @billingAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Billing Amount'**
  String get billingAmountLabel;

  /// No description provided for @trxTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Trx Type'**
  String get trxTypeLabel;

  /// No description provided for @selectIdentificationTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Identification Type'**
  String get selectIdentificationTypeTitle;

  /// No description provided for @searchIdentificationTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Search Identification Type'**
  String get searchIdentificationTypeHint;

  /// No description provided for @searchDefaultHint.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get searchDefaultHint;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get passwordRequired;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least {min} characters long'**
  String passwordMinLength(int min);

  /// No description provided for @passwordUppercaseRequired.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least 1 uppercase letter'**
  String get passwordUppercaseRequired;

  /// No description provided for @passwordDigitRequired.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least 1 digit'**
  String get passwordDigitRequired;

  /// No description provided for @passwordSpecialRequired.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least 1 special character'**
  String get passwordSpecialRequired;

  /// No description provided for @requiredFieldError.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredFieldError;

  /// No description provided for @invalidFormatError.
  ///
  /// In en, this message translates to:
  /// **'Invalid format'**
  String get invalidFormatError;

  /// No description provided for @transferAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Transfer Amount'**
  String get transferAmountLabel;

  /// No description provided for @amountDefaultHint.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountDefaultHint;

  /// No description provided for @exactSixteenDigits.
  ///
  /// In en, this message translates to:
  /// **'The field must be exactly 16 digits.'**
  String get exactSixteenDigits;

  /// No description provided for @validDecimalNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number (e.g., 11.000000 or 11).'**
  String get validDecimalNumber;

  /// No description provided for @minAmountIs.
  ///
  /// In en, this message translates to:
  /// **'Min. amount is'**
  String get minAmountIs;

  /// No description provided for @maxAmountIs.
  ///
  /// In en, this message translates to:
  /// **'Max. amount is'**
  String get maxAmountIs;

  /// No description provided for @fieldCanNotBlank.
  ///
  /// In en, this message translates to:
  /// **'This field cannot be blank'**
  String get fieldCanNotBlank;

  /// No description provided for @invalidEmailPhone.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or phone number'**
  String get invalidEmailPhone;

  /// No description provided for @invalidPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must contain upper, lower, number, special char, min 6.'**
  String get invalidPassword;

  /// No description provided for @wrongLengthOfCode.
  ///
  /// In en, this message translates to:
  /// **'Wrong length of code'**
  String get wrongLengthOfCode;

  /// No description provided for @managePermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Permissions'**
  String get managePermissionsTitle;

  /// No description provided for @openAppSettingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Open app settings'**
  String get openAppSettingsTooltip;

  /// No description provided for @locationServicesLabel.
  ///
  /// In en, this message translates to:
  /// **'Location Services'**
  String get locationServicesLabel;

  /// No description provided for @locationServicesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow access to location and network information'**
  String get locationServicesSubtitle;

  /// No description provided for @closeButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeButton;

  /// No description provided for @passwordEnterPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get passwordEnterPrompt;

  /// No description provided for @passwordMinLength6.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters long'**
  String get passwordMinLength6;

  /// No description provided for @passwordNeedUppercase.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least 1 uppercase letter'**
  String get passwordNeedUppercase;

  /// No description provided for @passwordNeedDigit.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least 1 digit'**
  String get passwordNeedDigit;

  /// No description provided for @passwordNeedSpecial.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least 1 special character'**
  String get passwordNeedSpecial;

  /// No description provided for @okButton.
  ///
  /// In en, this message translates to:
  /// **'Ok'**
  String get okButton;

  /// No description provided for @convertToButton.
  ///
  /// In en, this message translates to:
  /// **'Convert to {currency} {amount}'**
  String convertToButton(Object amount, Object currency);

  /// No description provided for @convertMaxNotice.
  ///
  /// In en, this message translates to:
  /// **'You will convert a max of {max}'**
  String convertMaxNotice(Object max);

  /// No description provided for @cdgMasternodeTitle.
  ///
  /// In en, this message translates to:
  /// **'CDG Masternode'**
  String get cdgMasternodeTitle;

  /// No description provided for @availableBalance.
  ///
  /// In en, this message translates to:
  /// **'Available Balance'**
  String get availableBalance;

  /// No description provided for @orderMasternode.
  ///
  /// In en, this message translates to:
  /// **'Order Masternode'**
  String get orderMasternode;

  /// No description provided for @activeButton.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeButton;

  /// No description provided for @stakeButton.
  ///
  /// In en, this message translates to:
  /// **'Stake'**
  String get stakeButton;

  /// No description provided for @unstakeButton.
  ///
  /// In en, this message translates to:
  /// **'Unstake'**
  String get unstakeButton;

  /// No description provided for @confirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmTitle;

  /// No description provided for @defaultUnstakeAlert.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to {action}'**
  String defaultUnstakeAlert(Object action);

  /// No description provided for @workingCount.
  ///
  /// In en, this message translates to:
  /// **'Working : {count}'**
  String workingCount(Object count);

  /// No description provided for @devicesCount.
  ///
  /// In en, this message translates to:
  /// **'Devices : {count}'**
  String devicesCount(Object count);

  /// No description provided for @offlineCount.
  ///
  /// In en, this message translates to:
  /// **'Offline : {count}'**
  String offlineCount(Object count);

  /// No description provided for @failedText.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failedText;

  /// No description provided for @successText.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get successText;

  /// No description provided for @couldNotLaunch.
  ///
  /// In en, this message translates to:
  /// **'Could not launch'**
  String get couldNotLaunch;

  /// No description provided for @quantityQuestion.
  ///
  /// In en, this message translates to:
  /// **'Quantity?'**
  String get quantityQuestion;

  /// No description provided for @profitPerDay.
  ///
  /// In en, this message translates to:
  /// **'Profit per day'**
  String get profitPerDay;

  /// No description provided for @shipmentCost.
  ///
  /// In en, this message translates to:
  /// **'Shipment Cost'**
  String get shipmentCost;

  /// No description provided for @totalCost.
  ///
  /// In en, this message translates to:
  /// **'Total Cost'**
  String get totalCost;

  /// No description provided for @youHaveToPay.
  ///
  /// In en, this message translates to:
  /// **'You have to pay:'**
  String youHaveToPay(Object amount, Object currency);

  /// No description provided for @iHaveReadThe.
  ///
  /// In en, this message translates to:
  /// **'I have read the '**
  String get iHaveReadThe;

  /// No description provided for @referToYourFriend.
  ///
  /// In en, this message translates to:
  /// **'Refer to your friend'**
  String get referToYourFriend;

  /// No description provided for @writeName.
  ///
  /// In en, this message translates to:
  /// **'Write Name'**
  String get writeName;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @writeEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Write Email Address'**
  String get writeEmailAddress;

  /// No description provided for @sendButton.
  ///
  /// In en, this message translates to:
  /// **'send'**
  String get sendButton;

  /// No description provided for @conversionSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversion Success'**
  String get conversionSuccessTitle;

  /// No description provided for @convertXToY.
  ///
  /// In en, this message translates to:
  /// **'Convert {from} To {to}'**
  String convertXToY(Object from, Object to);

  /// No description provided for @writeYourAmount.
  ///
  /// In en, this message translates to:
  /// **'Write your amount'**
  String get writeYourAmount;

  /// No description provided for @sellCdgLabel.
  ///
  /// In en, this message translates to:
  /// **'Sell CDG'**
  String get sellCdgLabel;

  /// No description provided for @youWillGet.
  ///
  /// In en, this message translates to:
  /// **'You will get'**
  String get youWillGet;

  /// No description provided for @buyType.
  ///
  /// In en, this message translates to:
  /// **'Buy {type}'**
  String buyType(Object type);

  /// No description provided for @serialNumber.
  ///
  /// In en, this message translates to:
  /// **'Serial Number'**
  String get serialNumber;

  /// No description provided for @orderId.
  ///
  /// In en, this message translates to:
  /// **'Order ID'**
  String get orderId;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @loadingCheckingUpdates.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates…'**
  String get loadingCheckingUpdates;

  /// No description provided for @loadingVerifyingInformation.
  ///
  /// In en, this message translates to:
  /// **'Verifying your information…'**
  String get loadingVerifyingInformation;

  /// No description provided for @loadingSyncingProfile.
  ///
  /// In en, this message translates to:
  /// **'Syncing your profile…'**
  String get loadingSyncingProfile;

  /// No description provided for @loadingFetchingStatus.
  ///
  /// In en, this message translates to:
  /// **'Fetching your status…'**
  String get loadingFetchingStatus;

  /// No description provided for @loadingSecuringDevice.
  ///
  /// In en, this message translates to:
  /// **'Securing your device…'**
  String get loadingSecuringDevice;

  /// No description provided for @loadingPreparingDashboard.
  ///
  /// In en, this message translates to:
  /// **'Preparing your dashboard…'**
  String get loadingPreparingDashboard;

  /// No description provided for @cardSettings.
  ///
  /// In en, this message translates to:
  /// **'Card Settings'**
  String get cardSettings;

  /// No description provided for @replaceCard.
  ///
  /// In en, this message translates to:
  /// **'Replace Card'**
  String get replaceCard;

  /// No description provided for @replaceCardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Do you want to replace card?'**
  String get replaceCardConfirm;

  /// No description provided for @temporaryBlock.
  ///
  /// In en, this message translates to:
  /// **'Temporary Block'**
  String get temporaryBlock;

  /// No description provided for @permanentBlock.
  ///
  /// In en, this message translates to:
  /// **'Permanent Block'**
  String get permanentBlock;

  /// No description provided for @onlinePayments.
  ///
  /// In en, this message translates to:
  /// **'Online Payments'**
  String get onlinePayments;

  /// No description provided for @pinBlock.
  ///
  /// In en, this message translates to:
  /// **'PIN Block'**
  String get pinBlock;

  /// No description provided for @recurringPayments.
  ///
  /// In en, this message translates to:
  /// **'Recurring Payments'**
  String get recurringPayments;

  /// No description provided for @contactless.
  ///
  /// In en, this message translates to:
  /// **'Contactless'**
  String get contactless;

  /// No description provided for @enterFourDigitPin.
  ///
  /// In en, this message translates to:
  /// **'Enter 4-digit PIN'**
  String get enterFourDigitPin;

  /// No description provided for @useBiometricAuth.
  ///
  /// In en, this message translates to:
  /// **'Use Fingerprint or Face ID'**
  String get useBiometricAuth;

  /// No description provided for @dashboardCards.
  ///
  /// In en, this message translates to:
  /// **'DASHBOARD CARDS'**
  String get dashboardCards;

  /// No description provided for @cardTemporarilyBlocked.
  ///
  /// In en, this message translates to:
  /// **'Card Temporarily Blocked'**
  String get cardTemporarilyBlocked;

  /// No description provided for @cardTemporarilyBlockedDesc.
  ///
  /// In en, this message translates to:
  /// **'You’ve temporarily blocked your card, so it can’t be used for payments or withdrawals.'**
  String get cardTemporarilyBlockedDesc;

  /// No description provided for @reactivateCard.
  ///
  /// In en, this message translates to:
  /// **'Reactivate Card'**
  String get reactivateCard;

  /// No description provided for @haveYouReceivedCard.
  ///
  /// In en, this message translates to:
  /// **'Have you received your card?'**
  String get haveYouReceivedCard;

  /// No description provided for @activateCardDesc.
  ///
  /// In en, this message translates to:
  /// **'Your card has been assigned and shipped. Activate payments and withdrawals after receiving it.'**
  String get activateCardDesc;

  /// No description provided for @activateCard.
  ///
  /// In en, this message translates to:
  /// **'Activate Card'**
  String get activateCard;

  /// No description provided for @topUp.
  ///
  /// In en, this message translates to:
  /// **'Topup'**
  String get topUp;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @noTransactionYet.
  ///
  /// In en, this message translates to:
  /// **'No transaction yet'**
  String get noTransactionYet;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @confirmTopUp.
  ///
  /// In en, this message translates to:
  /// **'Confirm your topup'**
  String get confirmTopUp;

  /// No description provided for @cardBeneficiary.
  ///
  /// In en, this message translates to:
  /// **'Card Beneficiary'**
  String get cardBeneficiary;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @cardLastFour.
  ///
  /// In en, this message translates to:
  /// **'Card Number (Last 4 Digits)'**
  String get cardLastFour;

  /// No description provided for @loadCard.
  ///
  /// In en, this message translates to:
  /// **'Load Card'**
  String get loadCard;

  /// No description provided for @pay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get pay;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @expiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get expiry;

  /// No description provided for @cvv.
  ///
  /// In en, this message translates to:
  /// **'CVV'**
  String get cvv;

  /// No description provided for @yourKycIs.
  ///
  /// In en, this message translates to:
  /// **'Your KYC is'**
  String get yourKycIs;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **' Verified.'**
  String get verified;

  /// No description provided for @openIbanNow.
  ///
  /// In en, this message translates to:
  /// **'Open your IBAN now!'**
  String get openIbanNow;

  /// No description provided for @enterShippingAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your shipping address'**
  String get enterShippingAddressTitle;

  /// No description provided for @shippingAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Shipping address'**
  String get shippingAddressLabel;

  /// No description provided for @shippingCityLabel.
  ///
  /// In en, this message translates to:
  /// **'Shipping city'**
  String get shippingCityLabel;

  /// No description provided for @shippingPostalCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Shipping Postal code'**
  String get shippingPostalCodeLabel;

  /// No description provided for @sourceOfWealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Source Of Wealth Declaration'**
  String get sourceOfWealthTitle;

  /// No description provided for @sourceOfFunds.
  ///
  /// In en, this message translates to:
  /// **'Source of funds'**
  String get sourceOfFunds;

  /// No description provided for @uploadImage.
  ///
  /// In en, this message translates to:
  /// **'Upload image'**
  String get uploadImage;

  /// No description provided for @proofOfIncome.
  ///
  /// In en, this message translates to:
  /// **'Proof of income'**
  String get proofOfIncome;

  /// No description provided for @tapToAddSignature.
  ///
  /// In en, this message translates to:
  /// **'Tap to add Signature'**
  String get tapToAddSignature;

  /// No description provided for @signatureAdded.
  ///
  /// In en, this message translates to:
  /// **'Thanks for adding your signature'**
  String get signatureAdded;

  /// No description provided for @signHere.
  ///
  /// In en, this message translates to:
  /// **'Sign Here'**
  String get signHere;

  /// No description provided for @resetButton.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetButton;

  /// No description provided for @submitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting...'**
  String get submitting;

  /// No description provided for @myBalance.
  ///
  /// In en, this message translates to:
  /// **'My Balance'**
  String get myBalance;

  /// No description provided for @upgradePlan.
  ///
  /// In en, this message translates to:
  /// **'Upgrade Plan'**
  String get upgradePlan;

  /// No description provided for @myAddress.
  ///
  /// In en, this message translates to:
  /// **'My Address'**
  String get myAddress;

  /// No description provided for @mainAddress.
  ///
  /// In en, this message translates to:
  /// **'Main Address'**
  String get mainAddress;

  /// No description provided for @helpFaq.
  ///
  /// In en, this message translates to:
  /// **'Help & FAQs'**
  String get helpFaq;

  /// No description provided for @feePay.
  ///
  /// In en, this message translates to:
  /// **'Fee Pay'**
  String get feePay;

  /// No description provided for @processingRequest.
  ///
  /// In en, this message translates to:
  /// **'We’re processing your request…'**
  String get processingRequest;

  /// No description provided for @loginBiometricTitle.
  ///
  /// In en, this message translates to:
  /// **'Let’s verify your biometric'**
  String get loginBiometricTitle;

  /// No description provided for @faceProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get faceProcessing;

  /// No description provided for @verifyFacialBiometricTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s Verify facial biometric'**
  String get verifyFacialBiometricTitle;

  /// No description provided for @investmentMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Investment Menu'**
  String get investmentMenuTitle;

  /// No description provided for @investmentStaking.
  ///
  /// In en, this message translates to:
  /// **'Staking'**
  String get investmentStaking;

  /// No description provided for @investmentVirtualMasterNode.
  ///
  /// In en, this message translates to:
  /// **'Virtual Master Node'**
  String get investmentVirtualMasterNode;

  /// No description provided for @investmentCdg.
  ///
  /// In en, this message translates to:
  /// **'CDG'**
  String get investmentCdg;

  /// No description provided for @investmentCloudMining.
  ///
  /// In en, this message translates to:
  /// **'Cloud Mining'**
  String get investmentCloudMining;

  /// No description provided for @masterNodeTitle.
  ///
  /// In en, this message translates to:
  /// **'MasterNode'**
  String get masterNodeTitle;

  /// No description provided for @masternodeId.
  ///
  /// In en, this message translates to:
  /// **'Masternode Id'**
  String get masternodeId;

  /// No description provided for @paidProfit.
  ///
  /// In en, this message translates to:
  /// **'Paid Profit'**
  String get paidProfit;

  /// No description provided for @masterNodeDashboard.
  ///
  /// In en, this message translates to:
  /// **'MasterNode Dashboard'**
  String get masterNodeDashboard;

  /// No description provided for @totalMasterNode.
  ///
  /// In en, this message translates to:
  /// **'Total MasterNode'**
  String get totalMasterNode;

  /// No description provided for @buyVirtualMasterNode.
  ///
  /// In en, this message translates to:
  /// **'Buy Virtual MasterNode'**
  String get buyVirtualMasterNode;

  /// No description provided for @id.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get id;

  /// No description provided for @investmentDashboard.
  ///
  /// In en, this message translates to:
  /// **'Investment Dashboard'**
  String get investmentDashboard;

  /// No description provided for @staking.
  ///
  /// In en, this message translates to:
  /// **'Staking'**
  String get staking;

  /// No description provided for @guaranteedEarningPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Guaranteed earnings up to {value} per month'**
  String guaranteedEarningPerMonth(Object value);

  /// No description provided for @profitEveryMonth.
  ///
  /// In en, this message translates to:
  /// **'Profit credited every month'**
  String get profitEveryMonth;

  /// No description provided for @unlockInvestmentAnytime.
  ///
  /// In en, this message translates to:
  /// **'You can unlock your investment whenever you want'**
  String get unlockInvestmentAnytime;

  /// No description provided for @upToPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Up to {value} per month'**
  String upToPerMonth(Object value);

  /// No description provided for @profitInYears.
  ///
  /// In en, this message translates to:
  /// **'Profit in {value} years'**
  String profitInYears(Object value);

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @stake.
  ///
  /// In en, this message translates to:
  /// **'Stake'**
  String get stake;

  /// No description provided for @stakeableDevices.
  ///
  /// In en, this message translates to:
  /// **'Stakeable Devices'**
  String get stakeableDevices;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'Selected: {count}'**
  String selectedCount(Object count);

  /// No description provided for @stakeOverview.
  ///
  /// In en, this message translates to:
  /// **'Stake Overview'**
  String get stakeOverview;

  /// No description provided for @selectedDevice.
  ///
  /// In en, this message translates to:
  /// **'Selected Device'**
  String get selectedDevice;

  /// No description provided for @base.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get base;

  /// No description provided for @boostPay.
  ///
  /// In en, this message translates to:
  /// **'Boost pay ({value}%)'**
  String boostPay(Object value);

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmount;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @dailyRewards.
  ///
  /// In en, this message translates to:
  /// **'Daily Rewards'**
  String get dailyRewards;

  /// No description provided for @onlineHours.
  ///
  /// In en, this message translates to:
  /// **'Online Hours'**
  String get onlineHours;

  /// No description provided for @onlineHourRange.
  ///
  /// In en, this message translates to:
  /// **'• 0:00–24:00 (CET +0), 24 Hours'**
  String get onlineHourRange;

  /// No description provided for @cdgMasternode.
  ///
  /// In en, this message translates to:
  /// **'CDG Masternode'**
  String get cdgMasternode;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @unstake.
  ///
  /// In en, this message translates to:
  /// **'Unstake'**
  String get unstake;

  /// No description provided for @working.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get working;

  /// No description provided for @devices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devices;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity?'**
  String get quantity;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @iHaveRead.
  ///
  /// In en, this message translates to:
  /// **'I have read the '**
  String get iHaveRead;

  /// No description provided for @referToFriend.
  ///
  /// In en, this message translates to:
  /// **'Refer to your friend'**
  String get referToFriend;

  /// No description provided for @writeEmail.
  ///
  /// In en, this message translates to:
  /// **'Write Email Address'**
  String get writeEmail;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @convert.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get convert;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @sellCdg.
  ///
  /// In en, this message translates to:
  /// **'Sell CDG'**
  String get sellCdg;

  /// No description provided for @conversionSuccess.
  ///
  /// In en, this message translates to:
  /// **'Conversion Success'**
  String get conversionSuccess;

  /// No description provided for @guaranteedEarnings.
  ///
  /// In en, this message translates to:
  /// **'Guaranteed earnings'**
  String get guaranteedEarnings;

  /// No description provided for @upTo.
  ///
  /// In en, this message translates to:
  /// **'up to'**
  String get upTo;

  /// No description provided for @perDay.
  ///
  /// In en, this message translates to:
  /// **'per day'**
  String get perDay;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @receiveEvery24Hours.
  ///
  /// In en, this message translates to:
  /// **'Receive your CDG every 24 hours, with no delays'**
  String get receiveEvery24Hours;

  /// No description provided for @withdrawAnytime.
  ///
  /// In en, this message translates to:
  /// **'Your earnings are withdrawable at any time'**
  String get withdrawAnytime;

  /// No description provided for @activatePassiveIncome.
  ///
  /// In en, this message translates to:
  /// **'Activate your masternode and enjoy passive income effortlessly.'**
  String get activatePassiveIncome;

  /// No description provided for @earnPerDay.
  ///
  /// In en, this message translates to:
  /// **'Earn {profit} per day, with a minimum equivalent of {minProfit} daily.'**
  String earnPerDay(Object minProfit, Object profit);

  /// No description provided for @addressDetails.
  ///
  /// In en, this message translates to:
  /// **'Address Details'**
  String get addressDetails;

  /// No description provided for @writeSurnameOrCompany.
  ///
  /// In en, this message translates to:
  /// **'Write your surname/company'**
  String get writeSurnameOrCompany;

  /// No description provided for @surnameOrCompany.
  ///
  /// In en, this message translates to:
  /// **'Surname / Company'**
  String get surnameOrCompany;

  /// No description provided for @writeAddress.
  ///
  /// In en, this message translates to:
  /// **'Write your address'**
  String get writeAddress;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// No description provided for @postalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal code'**
  String get postalCode;

  /// No description provided for @orderSuccess.
  ///
  /// In en, this message translates to:
  /// **'Order Success'**
  String get orderSuccess;

  /// No description provided for @activationFee.
  ///
  /// In en, this message translates to:
  /// **'Activation Fee'**
  String get activationFee;

  /// No description provided for @activationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Activation Success'**
  String get activationSuccess;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @selectAccountFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select an account first.'**
  String get selectAccountFirst;

  /// No description provided for @activeCdg.
  ///
  /// In en, this message translates to:
  /// **'Active CDG'**
  String get activeCdg;

  /// No description provided for @activateCdgDevice.
  ///
  /// In en, this message translates to:
  /// **'Activate your CDG Device'**
  String get activateCdgDevice;

  /// No description provided for @activationTime.
  ///
  /// In en, this message translates to:
  /// **'It will only take about 1 minute'**
  String get activationTime;

  /// No description provided for @qrCode.
  ///
  /// In en, this message translates to:
  /// **'QR Code'**
  String get qrCode;

  /// No description provided for @scanQrHint.
  ///
  /// In en, this message translates to:
  /// **'Take the QR code under the device'**
  String get scanQrHint;

  /// No description provided for @qrPrivacyInfo.
  ///
  /// In en, this message translates to:
  /// **'We need to make sure your details match with the QR. We will keep your data secure and confidential.'**
  String get qrPrivacyInfo;

  /// No description provided for @activeNow.
  ///
  /// In en, this message translates to:
  /// **'Active Now'**
  String get activeNow;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @dateFormatHint.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get dateFormatHint;

  /// No description provided for @selectBothDatesWarning.
  ///
  /// In en, this message translates to:
  /// **'Please select both dates.'**
  String get selectBothDatesWarning;

  /// No description provided for @notification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notification;

  /// No description provided for @deposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get deposit;

  /// No description provided for @local.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get local;

  /// No description provided for @swift.
  ///
  /// In en, this message translates to:
  /// **'Swift'**
  String get swift;

  /// No description provided for @documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documents;

  /// No description provided for @protectedDeposit.
  ///
  /// In en, this message translates to:
  /// **'Protected Deposit'**
  String get protectedDeposit;

  /// No description provided for @depositProtectionInfo.
  ///
  /// In en, this message translates to:
  /// **'Your money is protected by the Local Deposit Guarantee Scheme.'**
  String get depositProtectionInfo;

  /// No description provided for @crossPlatformTransfer.
  ///
  /// In en, this message translates to:
  /// **'Cross-platform transfer'**
  String get crossPlatformTransfer;

  /// No description provided for @crossPlatformInfo.
  ///
  /// In en, this message translates to:
  /// **'Receive transfers from Euro bank into your Payment Account using these details.'**
  String get crossPlatformInfo;

  /// No description provided for @domesticTransferOnly.
  ///
  /// In en, this message translates to:
  /// **'For domestic transfers only'**
  String get domesticTransferOnly;

  /// No description provided for @crossBorderTransferOnly.
  ///
  /// In en, this message translates to:
  /// **'For cross-border transfers only'**
  String get crossBorderTransferOnly;

  /// No description provided for @createVirtualIban.
  ///
  /// In en, this message translates to:
  /// **'Create Virtual IBAN'**
  String get createVirtualIban;

  /// No description provided for @createVirtualAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Virtual Account'**
  String get createVirtualAccount;

  /// No description provided for @createIbanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Easily generate virtual IBANs for seamless international transactions.'**
  String get createIbanSubtitle;

  /// No description provided for @createAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Easily generate virtual Accounts for seamless international transactions.'**
  String get createAccountSubtitle;

  /// No description provided for @createIban.
  ///
  /// In en, this message translates to:
  /// **'Create new IBAN account'**
  String get createIban;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create new Account'**
  String get createAccount;

  /// No description provided for @ibanAccounts.
  ///
  /// In en, this message translates to:
  /// **'IBAN Accounts'**
  String get ibanAccounts;

  /// No description provided for @yourAccounts.
  ///
  /// In en, this message translates to:
  /// **'Your Accounts'**
  String get yourAccounts;

  /// No description provided for @accountCopied.
  ///
  /// In en, this message translates to:
  /// **'Account number copied'**
  String get accountCopied;

  /// No description provided for @commonSorryTitle.
  ///
  /// In en, this message translates to:
  /// **'Sorry!'**
  String get commonSorryTitle;

  /// No description provided for @cryptoDepositTitle.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get cryptoDepositTitle;

  /// No description provided for @cryptoWithdrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get cryptoWithdrawTitle;

  /// No description provided for @cryptoDepositAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Deposit Amount'**
  String get cryptoDepositAmountLabel;

  /// No description provided for @cryptoWithdrawAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Withdraw Amount'**
  String get cryptoWithdrawAmountLabel;

  /// No description provided for @cryptoSelectAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Account'**
  String get cryptoSelectAccountTitle;

  /// No description provided for @cryptoQuickAmount25.
  ///
  /// In en, this message translates to:
  /// **'€25'**
  String get cryptoQuickAmount25;

  /// No description provided for @cryptoQuickAmount50.
  ///
  /// In en, this message translates to:
  /// **'€50'**
  String get cryptoQuickAmount50;

  /// No description provided for @cryptoQuickAmount100.
  ///
  /// In en, this message translates to:
  /// **'€100'**
  String get cryptoQuickAmount100;

  /// No description provided for @cryptoQuickAmount250.
  ///
  /// In en, this message translates to:
  /// **'€250'**
  String get cryptoQuickAmount250;

  /// No description provided for @debugCheckIbanDeposit.
  ///
  /// In en, this message translates to:
  /// **'check iban deposit check'**
  String get debugCheckIbanDeposit;

  /// No description provided for @stakingTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get stakingTotalAmount;

  /// No description provided for @stakingTotalProfit.
  ///
  /// In en, this message translates to:
  /// **'Total Profit'**
  String get stakingTotalProfit;

  /// No description provided for @stakingThisMonthProfit.
  ///
  /// In en, this message translates to:
  /// **'This Month\'s Profit'**
  String get stakingThisMonthProfit;

  /// No description provided for @stakingDailyProfit.
  ///
  /// In en, this message translates to:
  /// **'Daily Profit'**
  String get stakingDailyProfit;

  /// No description provided for @stakingLogsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stake Logs'**
  String get stakingLogsTitle;

  /// No description provided for @stakingStopButton.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stakingStopButton;

  /// No description provided for @stakingProfitLogButton.
  ///
  /// In en, this message translates to:
  /// **'Profit Log'**
  String get stakingProfitLogButton;

  /// No description provided for @stakingNoTransaction.
  ///
  /// In en, this message translates to:
  /// **'No Transaction'**
  String get stakingNoTransaction;

  /// No description provided for @stakingStopDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Do you want to stop?'**
  String get stakingStopDialogTitle;

  /// No description provided for @stakingStopDialogDesc.
  ///
  /// In en, this message translates to:
  /// **'You will lose profit.'**
  String get stakingStopDialogDesc;

  /// No description provided for @stakingAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get stakingAmountLabel;

  /// No description provided for @stakingPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get stakingPriceLabel;

  /// No description provided for @stakingAvailableBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Available Balance'**
  String get stakingAvailableBalanceLabel;

  /// No description provided for @stakingPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get stakingPeriodLabel;

  /// No description provided for @stakingAmountHint.
  ///
  /// In en, this message translates to:
  /// **'000.00'**
  String get stakingAmountHint;

  /// No description provided for @stakingEnterAmountError.
  ///
  /// In en, this message translates to:
  /// **'Please enter an amount'**
  String get stakingEnterAmountError;

  /// No description provided for @stakingMinAmountError.
  ///
  /// In en, this message translates to:
  /// **'Amount must be at least 500'**
  String get stakingMinAmountError;

  /// No description provided for @stakingCoinRate.
  ///
  /// In en, this message translates to:
  /// **'1 {coin} = {price}'**
  String stakingCoinRate(Object coin, Object price);

  /// No description provided for @stakingPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'{period} Month'**
  String stakingPeriodMonth(Object period);

  /// No description provided for @stakeMyStakeLabel.
  ///
  /// In en, this message translates to:
  /// **'My Stake'**
  String get stakeMyStakeLabel;

  /// No description provided for @stakeCommissionLabel.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get stakeCommissionLabel;

  /// No description provided for @stakeProfitLabel.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get stakeProfitLabel;

  /// No description provided for @stakeAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get stakeAboutTitle;

  /// No description provided for @stakeThankYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Thank You!!'**
  String get stakeThankYouTitle;

  /// No description provided for @stakeAboutDescription.
  ///
  /// In en, this message translates to:
  /// **'When you send a staking request, the request status should be processing, our administrator will review it and activate the service, then your profit will start. When you want to unfreeze, the profit made for this month will be lost because the cancellation request arrives before the profit date.'**
  String get stakeAboutDescription;

  /// No description provided for @profitLogProfitLabel.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get profitLogProfitLabel;

  /// No description provided for @profitLogPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get profitLogPeriodLabel;

  /// No description provided for @profitLogsNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No Transactions'**
  String get profitLogsNoTransactions;

  /// No description provided for @commonSorryTitle2.
  ///
  /// In en, this message translates to:
  /// **'Sorry!!'**
  String get commonSorryTitle2;

  /// No description provided for @newStakingRequestAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Request Amount'**
  String get newStakingRequestAmountLabel;

  /// No description provided for @newStakingDurationTitle.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get newStakingDurationTitle;

  /// No description provided for @newStakingSelectPeriodHint.
  ///
  /// In en, this message translates to:
  /// **'Select Period'**
  String get newStakingSelectPeriodHint;

  /// No description provided for @newStakingPayWithTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get newStakingPayWithTitle;

  /// No description provided for @newStakingSelectIbanHint.
  ///
  /// In en, this message translates to:
  /// **'Select Iban'**
  String get newStakingSelectIbanHint;

  /// No description provided for @newStakingSendRequestButton.
  ///
  /// In en, this message translates to:
  /// **'Send Request'**
  String get newStakingSendRequestButton;

  /// No description provided for @newStakingMonthlyProfit.
  ///
  /// In en, this message translates to:
  /// **'Your Monthly Profit: {profit} {symbol}'**
  String newStakingMonthlyProfit(Object profit, Object symbol);

  /// No description provided for @newStakingYouHaveToPay.
  ///
  /// In en, this message translates to:
  /// **'Your have to pay: {amount} {currency}'**
  String newStakingYouHaveToPay(Object amount, Object currency);

  /// No description provided for @newStakingNote.
  ///
  /// In en, this message translates to:
  /// **'Note: {message}'**
  String newStakingNote(Object message);

  /// No description provided for @newStakingPeriodItem.
  ///
  /// In en, this message translates to:
  /// **'{month} Month (Profit {profit}% Per Month)'**
  String newStakingPeriodItem(Object month, Object profit);

  /// No description provided for @newStakingIbanItem.
  ///
  /// In en, this message translates to:
  /// **'{label} ({balance} {currency})'**
  String newStakingIbanItem(Object label, Object balance, Object currency);

  /// No description provided for @euroMyCashPortfolio.
  ///
  /// In en, this message translates to:
  /// **'My cash portfolio'**
  String get euroMyCashPortfolio;

  /// No description provided for @commonDeposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get commonDeposit;

  /// No description provided for @commonWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get commonWithdraw;

  /// No description provided for @euroTransactionLogsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction Logs'**
  String get euroTransactionLogsTitle;

  /// No description provided for @euroReviewTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Transaction'**
  String get euroReviewTransactionTitle;

  /// No description provided for @euroFeesLabel.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get euroFeesLabel;

  /// No description provided for @euroAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get euroAmountLabel;

  /// No description provided for @commonNoTransaction.
  ///
  /// In en, this message translates to:
  /// **'No Transaction'**
  String get commonNoTransaction;

  /// No description provided for @depositSelectNetwork.
  ///
  /// In en, this message translates to:
  /// **'Select Network'**
  String get depositSelectNetwork;

  /// No description provided for @depositCopyAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy Address'**
  String get depositCopyAddress;

  /// No description provided for @depositShareAddress.
  ///
  /// In en, this message translates to:
  /// **'Share Address'**
  String get depositShareAddress;

  /// No description provided for @sendCoinAmountTitle.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get sendCoinAmountTitle;

  /// No description provided for @sendCoinAmountHint.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get sendCoinAmountHint;

  /// No description provided for @sendCoinMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get sendCoinMax;

  /// No description provided for @sendCoinAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get sendCoinAddressTitle;

  /// No description provided for @sendCoinEnterAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Address'**
  String get sendCoinEnterAddressHint;

  /// No description provided for @sendCoinQr.
  ///
  /// In en, this message translates to:
  /// **'QR'**
  String get sendCoinQr;

  /// No description provided for @sendCoinMemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Memo'**
  String get sendCoinMemoTitle;

  /// No description provided for @sendCoinMemoHint.
  ///
  /// In en, this message translates to:
  /// **'memo'**
  String get sendCoinMemoHint;

  /// No description provided for @sendCoinSendButton.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendCoinSendButton;

  /// No description provided for @cryptoCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get cryptoCurrencyTitle;

  /// No description provided for @cryptoYourPortfolioCrypto.
  ///
  /// In en, this message translates to:
  /// **'YOUR PORTFOLIO CRYPTO'**
  String get cryptoYourPortfolioCrypto;

  /// No description provided for @cryptoCashPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Cash Portfolio'**
  String get cryptoCashPortfolio;

  /// No description provided for @cryptoCryptoPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Crypto Portfolio'**
  String get cryptoCryptoPortfolio;

  /// No description provided for @commonThankYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Thank You!'**
  String get commonThankYouTitle;

  /// No description provided for @cryptoTransactionConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Transaction has been confirmed'**
  String get cryptoTransactionConfirmed;

  /// No description provided for @cryptoTransactionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Transaction has been cancelled'**
  String get cryptoTransactionCancelled;

  /// No description provided for @confirmDetailTransaction.
  ///
  /// In en, this message translates to:
  /// **'Detail Transaction'**
  String get confirmDetailTransaction;

  /// No description provided for @confirmSymbolPrice.
  ///
  /// In en, this message translates to:
  /// **'{symbol} price'**
  String confirmSymbolPrice(Object symbol);

  /// No description provided for @confirmOrderType.
  ///
  /// In en, this message translates to:
  /// **'Order type'**
  String get confirmOrderType;

  /// No description provided for @confirmSelectChoiceToConvert.
  ///
  /// In en, this message translates to:
  /// **'Select this choice to perform the conversion'**
  String get confirmSelectChoiceToConvert;

  /// No description provided for @confirmSwipeToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Swipe to confirm'**
  String get confirmSwipeToConfirm;

  /// No description provided for @commonBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get commonBuy;

  /// No description provided for @commonSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get commonSell;

  /// No description provided for @commonAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get commonAmount;

  /// No description provided for @commonFees.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get commonFees;

  /// No description provided for @commonTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get commonTotal;

  /// No description provided for @coinDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Crypto Wallet'**
  String get coinDetailsTitle;

  /// No description provided for @coinDetailsActivities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get coinDetailsActivities;

  /// No description provided for @coinDetailsReviewTransaction.
  ///
  /// In en, this message translates to:
  /// **'Review Transaction'**
  String get coinDetailsReviewTransaction;

  /// No description provided for @buyScreenTitleBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy {symbol}'**
  String buyScreenTitleBuy(Object symbol);

  /// No description provided for @buyScreenTitleSell.
  ///
  /// In en, this message translates to:
  /// **'Sell {symbol}'**
  String buyScreenTitleSell(Object symbol);

  /// No description provided for @buyScreenAmountLabelBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy Amount'**
  String get buyScreenAmountLabelBuy;

  /// No description provided for @buyScreenAmountLabelSell.
  ///
  /// In en, this message translates to:
  /// **'Sell Amount'**
  String get buyScreenAmountLabelSell;

  /// No description provided for @commonMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get commonMax;

  /// No description provided for @prepaidCardsDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'TARJETAS DEL PANEL'**
  String get prepaidCardsDashboardTitle;

  /// No description provided for @prepaidTopup.
  ///
  /// In en, this message translates to:
  /// **'Recargar'**
  String get prepaidTopup;

  /// No description provided for @prepaidBalance.
  ///
  /// In en, this message translates to:
  /// **'Saldo'**
  String get prepaidBalance;

  /// No description provided for @prepaidNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Número'**
  String get prepaidNumberLabel;

  /// No description provided for @prepaidExpiryLabel.
  ///
  /// In en, this message translates to:
  /// **'Vencimiento'**
  String get prepaidExpiryLabel;

  /// No description provided for @prepaidCvvLabel.
  ///
  /// In en, this message translates to:
  /// **'CVV'**
  String get prepaidCvvLabel;

  /// No description provided for @prepaidTransactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transacciones'**
  String get prepaidTransactionsTitle;

  /// No description provided for @prepaidSearchTransactionHint.
  ///
  /// In en, this message translates to:
  /// **'buscar transacción...'**
  String get prepaidSearchTransactionHint;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Hoy'**
  String get commonToday;

  /// No description provided for @commonShow.
  ///
  /// In en, this message translates to:
  /// **'Mostrar'**
  String get commonShow;

  /// No description provided for @commonHide.
  ///
  /// In en, this message translates to:
  /// **'Ocultar'**
  String get commonHide;

  /// No description provided for @prepaidWaitingDescription.
  ///
  /// In en, this message translates to:
  /// **'Tu tarjeta ha sido solicitada y está pendiente de asignación. Verás los detalles aquí cuando sea asignada.'**
  String get prepaidWaitingDescription;

  /// No description provided for @prepaidWaitingStatus.
  ///
  /// In en, this message translates to:
  /// **'pendiente de asignación'**
  String get prepaidWaitingStatus;

  /// No description provided for @prepaidCardFullNumberExample.
  ///
  /// In en, this message translates to:
  /// **'1234 5678 9012 3456'**
  String get prepaidCardFullNumberExample;

  /// No description provided for @prepaidCardMaskedNumberExample.
  ///
  /// In en, this message translates to:
  /// **'*******3456'**
  String get prepaidCardMaskedNumberExample;

  /// No description provided for @prepaidExpiryExample.
  ///
  /// In en, this message translates to:
  /// **'10/27'**
  String get prepaidExpiryExample;

  /// No description provided for @prepaidCvvExample.
  ///
  /// In en, this message translates to:
  /// **'222'**
  String get prepaidCvvExample;

  /// No description provided for @prepaidCardBeneficiaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Beneficiary'**
  String get prepaidCardBeneficiaryTitle;

  /// No description provided for @prepaidNoBeneficiary.
  ///
  /// In en, this message translates to:
  /// **'No Beneficiary'**
  String get prepaidNoBeneficiary;

  /// No description provided for @prepaidAddBeneficiaryBtn.
  ///
  /// In en, this message translates to:
  /// **'Add Beneficiary'**
  String get prepaidAddBeneficiaryBtn;

  /// No description provided for @prepaidAddBeneficiaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Beneficiary'**
  String get prepaidAddBeneficiaryTitle;

  /// No description provided for @prepaidCardNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Card Number'**
  String get prepaidCardNumberHint;

  /// No description provided for @prepaidCardNumberLast4Label.
  ///
  /// In en, this message translates to:
  /// **'Card Number (Last 4 Digit)'**
  String get prepaidCardNumberLast4Label;

  /// No description provided for @prepaidMaskedCardPrefix.
  ///
  /// In en, this message translates to:
  /// **'XXXX XXXX XXXX'**
  String get prepaidMaskedCardPrefix;

  /// No description provided for @prepaidLoadCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Load Card'**
  String get prepaidLoadCardTitle;

  /// No description provided for @prepaidCardToCardFeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Card To Card Fee'**
  String get prepaidCardToCardFeeTitle;

  /// No description provided for @commonHeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Hey!'**
  String get commonHeyTitle;

  /// No description provided for @commonEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get commonEmailAddress;

  /// No description provided for @commonPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get commonPay;

  /// No description provided for @commonFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get commonFee;

  /// No description provided for @commonTotalPay.
  ///
  /// In en, this message translates to:
  /// **'Total Pay'**
  String get commonTotalPay;

  /// No description provided for @cardDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Detail'**
  String get cardDetailTitle;

  /// No description provided for @cardDetailSafetyNote.
  ///
  /// In en, this message translates to:
  /// **'Keep these details safe. Don’t share with anyone.'**
  String get cardDetailSafetyNote;

  /// No description provided for @cardDetailNeverShare.
  ///
  /// In en, this message translates to:
  /// **'Never share your card details with anyone.'**
  String get cardDetailNeverShare;

  /// No description provided for @commonExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get commonExpiry;

  /// No description provided for @commonCvv.
  ///
  /// In en, this message translates to:
  /// **'CVV'**
  String get commonCvv;

  /// No description provided for @cardReactivateBtn.
  ///
  /// In en, this message translates to:
  /// **'Reactivated Card'**
  String get cardReactivateBtn;

  /// No description provided for @cardReceivedQuestion.
  ///
  /// In en, this message translates to:
  /// **'Have you received your card?'**
  String get cardReceivedQuestion;

  /// No description provided for @cardAssignedAndShippedMsg.
  ///
  /// In en, this message translates to:
  /// **'Your card has been assigned and shipped, if you have received the card, activate withdrawals and payments'**
  String get cardAssignedAndShippedMsg;

  /// No description provided for @cardActivateBtn.
  ///
  /// In en, this message translates to:
  /// **'Activate Card'**
  String get cardActivateBtn;

  /// No description provided for @cardActivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Active your card'**
  String get cardActivateTitle;

  /// No description provided for @cardCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current Balance'**
  String get cardCurrentBalance;

  /// No description provided for @confirmTopupTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your Topup'**
  String get confirmTopupTitle;

  /// No description provided for @commonSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Success!'**
  String get commonSuccessTitle;

  /// No description provided for @commonTopup.
  ///
  /// In en, this message translates to:
  /// **'Topup'**
  String get commonTopup;

  /// No description provided for @commonTotalFee.
  ///
  /// In en, this message translates to:
  /// **'Total Fee'**
  String get commonTotalFee;

  /// No description provided for @commonDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get commonDateLabel;

  /// No description provided for @commonStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get commonStatusLabel;

  /// No description provided for @topupTitle.
  ///
  /// In en, this message translates to:
  /// **'Topup'**
  String get topupTitle;

  /// No description provided for @topupBtn.
  ///
  /// In en, this message translates to:
  /// **'Topup'**
  String get topupBtn;

  /// No description provided for @enter4DigitPin.
  ///
  /// In en, this message translates to:
  /// **'Enter 4-digit Pin'**
  String get enter4DigitPin;

  /// No description provided for @useFingerprintOrFaceId.
  ///
  /// In en, this message translates to:
  /// **'Use Finger Print or Face ID'**
  String get useFingerprintOrFaceId;

  /// No description provided for @cardSettingTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Setting'**
  String get cardSettingTitle;

  /// No description provided for @blockCardButton.
  ///
  /// In en, this message translates to:
  /// **'Block Card'**
  String get blockCardButton;

  /// No description provided for @blockCardSubtitleFallback.
  ///
  /// In en, this message translates to:
  /// **'Do you want to block this card?'**
  String get blockCardSubtitleFallback;

  /// No description provided for @trxApproveInstruction.
  ///
  /// In en, this message translates to:
  /// **'Tap \'Approve\' to verify the payment. If you do not recognize the purchase, decline.'**
  String get trxApproveInstruction;

  /// No description provided for @approveText.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approveText;

  /// No description provided for @declineText.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get declineText;

  /// No description provided for @payWithTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get payWithTitle;

  /// No description provided for @nextText.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextText;

  /// No description provided for @selectIbanValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select an IBAN account first.'**
  String get selectIbanValidation;

  /// No description provided for @withoutCardHolderPrintedTitle.
  ///
  /// In en, this message translates to:
  /// **'Without Card Holder name printed'**
  String get withoutCardHolderPrintedTitle;

  /// No description provided for @withoutCardHolderPrintedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fast shipping, cards already produced'**
  String get withoutCardHolderPrintedSubtitle;

  /// No description provided for @cardHolderPrintedTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Holder name printed'**
  String get cardHolderPrintedTitle;

  /// No description provided for @cardHolderPrintedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The card will be produced by the manufacturer and shipped with your name.'**
  String get cardHolderPrintedSubtitle;

  /// No description provided for @physicalTab.
  ///
  /// In en, this message translates to:
  /// **'Physical'**
  String get physicalTab;

  /// No description provided for @virtualTab.
  ///
  /// In en, this message translates to:
  /// **'Virtual'**
  String get virtualTab;

  /// No description provided for @virtualCardLabel.
  ///
  /// In en, this message translates to:
  /// **'Virtual card'**
  String get virtualCardLabel;

  /// No description provided for @cardRequestedStatusMessage.
  ///
  /// In en, this message translates to:
  /// **'Your card is currently in \"Requested\" status. We’ll notify you as soon as it’s approved and ready to use.'**
  String get cardRequestedStatusMessage;

  /// No description provided for @cardWaitingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your card has been ordered and waiting to be assigned, you will see your card details here once assigned'**
  String get cardWaitingMessage;

  /// No description provided for @waitingToBeAssignedLabel.
  ///
  /// In en, this message translates to:
  /// **'waiting to be assigned'**
  String get waitingToBeAssignedLabel;

  /// No description provided for @payFromTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay from'**
  String get payFromTitle;

  /// No description provided for @pinEmptyError.
  ///
  /// In en, this message translates to:
  /// **'Enter a 4-digit PIN'**
  String get pinEmptyError;

  /// No description provided for @pinReenterError.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your 4-digit PIN'**
  String get pinReenterError;

  /// No description provided for @pinInvalidError.
  ///
  /// In en, this message translates to:
  /// **'PIN must be exactly 4 digits'**
  String get pinInvalidError;

  /// No description provided for @pinMismatchError.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match'**
  String get pinMismatchError;

  /// No description provided for @sorry.
  ///
  /// In en, this message translates to:
  /// **'Sorry'**
  String get sorry;

  /// No description provided for @addCardLimit.
  ///
  /// In en, this message translates to:
  /// **'Add Card Limit'**
  String get addCardLimit;

  /// No description provided for @updateCardLimit.
  ///
  /// In en, this message translates to:
  /// **'Update Card Limit'**
  String get updateCardLimit;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get period;

  /// No description provided for @maxAmount.
  ///
  /// In en, this message translates to:
  /// **'Max Amount'**
  String get maxAmount;

  /// No description provided for @maxAmountHint.
  ///
  /// In en, this message translates to:
  /// **'Enter max amount'**
  String get maxAmountHint;

  /// No description provided for @maxAttempts.
  ///
  /// In en, this message translates to:
  /// **'Max Attempts'**
  String get maxAttempts;

  /// No description provided for @maxAttemptsHint.
  ///
  /// In en, this message translates to:
  /// **'Enter max attempts'**
  String get maxAttemptsHint;

  /// No description provided for @selectType.
  ///
  /// In en, this message translates to:
  /// **'Select type'**
  String get selectType;

  /// No description provided for @cdgBannerText.
  ///
  /// In en, this message translates to:
  /// **'{text}'**
  String cdgBannerText(Object text);

  /// No description provided for @ibanStatusMessage.
  ///
  /// In en, this message translates to:
  /// **'Please wait while we verify your information, after a while you will be redirected to your dashboard.'**
  String get ibanStatusMessage;

  /// No description provided for @logoutButtonText.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutButtonText;

  /// No description provided for @noteBannerDefaultMessage.
  ///
  /// In en, this message translates to:
  /// **'This is an informational note. Tap here for more details.'**
  String get noteBannerDefaultMessage;

  /// No description provided for @openSupportTicketMessage.
  ///
  /// In en, this message translates to:
  /// **'You have an open support ticket. Tap here to view.'**
  String get openSupportTicketMessage;

  /// No description provided for @protectedDepositDescription.
  ///
  /// In en, this message translates to:
  /// **'Your money is protected by the Local Deposit Guarantee Scheme.'**
  String get protectedDepositDescription;

  /// No description provided for @crossPlatformTransferDescription.
  ///
  /// In en, this message translates to:
  /// **'Receive transfers from Euro bank into your Payment Account using these details.'**
  String get crossPlatformTransferDescription;

  /// No description provided for @forCrossBorderTransfersOnly.
  ///
  /// In en, this message translates to:
  /// **'For cross-border transfers only'**
  String get forCrossBorderTransfersOnly;

  /// No description provided for @beneficiary.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary'**
  String get beneficiary;

  /// No description provided for @bankName.
  ///
  /// In en, this message translates to:
  /// **'Bank Name'**
  String get bankName;

  /// No description provided for @bankAddress.
  ///
  /// In en, this message translates to:
  /// **'Bank Address'**
  String get bankAddress;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @forDomesticTransfersOnly.
  ///
  /// In en, this message translates to:
  /// **'For domestic transfers only'**
  String get forDomesticTransfersOnly;

  /// No description provided for @proofOfAddressHeader.
  ///
  /// In en, this message translates to:
  /// **'Proof of Address'**
  String get proofOfAddressHeader;

  /// No description provided for @cardDetailWarning.
  ///
  /// In en, this message translates to:
  /// **'Keep these details safe. Don’t share with anyone.'**
  String get cardDetailWarning;

  /// No description provided for @neverShareCardDetails.
  ///
  /// In en, this message translates to:
  /// **'Never share your card details with anyone.'**
  String get neverShareCardDetails;

  /// No description provided for @reactivatedCard.
  ///
  /// In en, this message translates to:
  /// **'Reactivated Card'**
  String get reactivatedCard;

  /// No description provided for @haveYouReceivedYourCard.
  ///
  /// In en, this message translates to:
  /// **'Have you received your card?'**
  String get haveYouReceivedYourCard;

  /// No description provided for @activateCardBtn.
  ///
  /// In en, this message translates to:
  /// **'Activate Card'**
  String get activateCardBtn;

  /// No description provided for @cardNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Card Number'**
  String get cardNumberHint;

  /// No description provided for @selectPeriod.
  ///
  /// In en, this message translates to:
  /// **'Select period'**
  String get selectPeriod;

  /// No description provided for @stakePeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get stakePeriodLabel;

  /// No description provided for @hey.
  ///
  /// In en, this message translates to:
  /// **'Hey!'**
  String get hey;

  /// No description provided for @buttonSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get buttonSubmit;

  /// No description provided for @termsAgreement.
  ///
  /// In en, this message translates to:
  /// **'terms and agreement'**
  String get termsAgreement;

  /// No description provided for @bicSwiftHint.
  ///
  /// In en, this message translates to:
  /// **'XXXXXX*****'**
  String get bicSwiftHint;

  /// No description provided for @beneficiaryTypeIndividual.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get beneficiaryTypeIndividual;

  /// No description provided for @beneficiaryTypeBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get beneficiaryTypeBusiness;

  /// No description provided for @recipientAccountCountryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country / region of recipient\'s account'**
  String get recipientAccountCountryLabel;

  /// No description provided for @recipientDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipient Details'**
  String get recipientDetailsTitle;

  /// No description provided for @chooseBankDetailsSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose which bank details to use'**
  String get chooseBankDetailsSheetTitle;

  /// No description provided for @beneficiaryCountryLabel.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary Country'**
  String get beneficiaryCountryLabel;

  /// No description provided for @beneficiaryIdTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary Identification Type'**
  String get beneficiaryIdTypeLabel;

  /// No description provided for @beneficiaryIdValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary Identification value'**
  String get beneficiaryIdValueLabel;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es', 'fr', 'ja', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
    case 'fr': return AppLocalizationsFr();
    case 'ja': return AppLocalizationsJa();
    case 'ko': return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}

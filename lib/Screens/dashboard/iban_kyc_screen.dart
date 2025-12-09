// import 'dart:async';
// import 'package:gptbanqbusiness/Screens/Sign_up_screens/bloc/signup_bloc.dart';
// import 'package:gptbanqbusiness/cutom_weidget/cutom_progress_bar.dart';
// import 'package:gptbanqbusiness/utils/assets.dart';
// import 'package:gptbanqbusiness/utils/user_data_manager.dart';
// import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_idensic_mobile_sdk_plugin/flutter_idensic_mobile_sdk_plugin.dart';
// import 'package:google_fonts/google_fonts.dart';
//
// import '../../Models/dashboard/refresh_sumsub_token_model.dart';
// import '../../utils/input_fields/custom_color.dart';
// import '../../widgets/buttons/primary_button_widget.dart';
// import '../Sign_up_screens/bloc/Signup_respotary.dart';
//
// class IbanKycScreen extends StatefulWidget {
//   const IbanKycScreen({super.key});
//
//   @override
//   State<IbanKycScreen> createState() => _IbanKycScreenState();
// }
//
// class _IbanKycScreenState extends State<IbanKycScreen> {
//   SignupRespo signupRespo = SignupRespo();
//   SNSMobileSDK? snsMobileSDK;
//   bool completed = false;
//
//   final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
//
//   final SignupBloc _signupBloc = SignupBloc();
//
//   String token = "";
//   String message = "";
//
//   @override
//   void initState() {
//     super.initState();
//     userData();
//     firebaseCloudMessaging_Listeners(context);
//   }
//
//   Future<void> userData() async {
//     String fetchedToken = await UserDataManager().getUserSumSubToken();
//     String fetchedMessage = await UserDataManager().getStatusMessage();
//
//     setState(() {
//       token = fetchedToken;
//       message = fetchedMessage;
//     });
//   }
//
//   bool _isLoading = false;
//
//   var useDismissTimer = false;
//   var useApplicantConf = false;
//   var usePreferredDocumentDefinitions = false;
//   var useDisableAnalytics = false;
//   var useCustomStrings = false;
//   var useCustomTheme = false;
//   var useDisableAutoCloseOnApprove = false;
//
//   void launchSDK() async {
//     setState(() {
//       _isLoading = true;
//     });
//
//     try {
//       final String accessToken = token;
//
//       // Function to handle token expiration
//       onTokenExpiration() async {
//         try {
//           final response = await signupRespo.refreshSumSubTokenRequest();
//           if (response is RefreshSumSubTokenModel) {
//             final newToken = response.sumsubtoken;
//             debugPrint('🐞🐞🐞 New token 🐞🐞🐞: $newToken');
//             return Future<String>.delayed(
//                 const Duration(seconds: 1), () => newToken!);
//           } else {
//             throw Exception('Failed to refresh token. Unexpected response.');
//           }
//         } catch (e) {
//           debugPrint('Error refreshing token: $e');
//           ScaffoldMessenger.of(context).showSnackBar(SnackBar(
//             content: Text('Token refresh failed. Please try again.'),
//           ));
//           rethrow;
//         }
//       }
//
//       final builder = SNSMobileSDK.init(accessToken, onTokenExpiration);
//
//       setupOptionalHandlers(builder);
//       setupTheme(builder);
//
//       snsMobileSDK =
//           builder.withLocale(const Locale("en")).withDebug(true).build();
//
//       final result = await snsMobileSDK!.launch();
//
//       debugPrint("🐞🐞🐞 Completed with result 🐞🐞🐞: $result");
//
//       Navigator.pushNamed(context, 'dashboard');
//     } catch (e) {
//       debugPrint('Error during SDK launch: $e');
//       String errorMessage = 'An error occurred. Please try again later.';
//       if (e is Exception) {
//         errorMessage = e.toString();
//       }
//
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(
//         content: Text(errorMessage),
//       ));
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
//
//   void setupOptionalHandlers(SNSMobileSDKBuilder builder) {
//     if (useApplicantConf) {
//       builder
//           .withApplicantConf({"email": "test@test.com", "phone": "123456789"});
//     }
//
//     if (usePreferredDocumentDefinitions) {
//       builder.withPreferredDocumentDefinitions({
//         "IDENTITY": {"idDocType": "PASSPORT", "country": "USA"},
//         "IDENTITY2": {"idDocType": "DRIVERS", "country": "FRA"},
//         "ADDRESS": {"idDocType": "UTILITY_BILL", "country": "ALL"}
//       });
//     }
//
//     if (useDisableAnalytics) {
//       builder.withAnalyticsEnabled(false);
//     }
//
//     if (useCustomStrings) {
//       builder.withStrings({"sns_general_poweredBy": "Codegopay"});
//     }
//
//     if (useDisableAutoCloseOnApprove) {
//       builder.withAutoCloseOnApprove(0);
//     }
//
//     onStatusChanged(
//         SNSMobileSDKStatus newStatus, SNSMobileSDKStatus prevStatus) {
//       debugPrint("onStatusChanged: $prevStatus -> $newStatus");
//
//       if (useDismissTimer && prevStatus == SNSMobileSDKStatus.Ready) {
//         Timer(const Duration(seconds: 10), () {
//           snsMobileSDK?.dismiss();
//         });
//       }
//     }
//
//     onEvent(SNSMobileSDKEvent event) {
//       debugPrint("🐞🐞🐞🐞 onEvent 🐞🐞🐞🐞: $event");
//     }
//
//     // Removed undefined 'onActionResult' as it's not part of the plugin.
//     builder.withHandlers(
//         onStatusChanged: onStatusChanged,
//         onEvent: onEvent); // Removed onActionResult to avoid the error
//   }
//
//   void setupTheme(SNSMobileSDKBuilder builder) {
//     if (!useCustomTheme) {
//       return;
//     }
//
//     // Implement theme customization here if needed.
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: CustomColor.scaffoldBg,
//       resizeToAvoidBottomInset: false,
//       body: BlocListener(
//         bloc: _signupBloc,
//         listener: (context, SignupState state) async {},
//         child: BlocBuilder(
//             bloc: _signupBloc,
//             builder: (context, SignupState state) {
//               return ProgressHUD(
//                 inAsyncCall: state.isloading,
//                 child: SafeArea(
//                   child: Container(
//                     width: double.maxFinite,
//                     height: double.maxFinite,
//                     padding:
//                         const EdgeInsets.only(left: 16, right: 16, top: 30),
//                     child: _isLoading
//                         ? const Center(child: CircularProgressIndicator())
//                         : Column(
//                             children: [
//                               Expanded(
//                                 child: Column(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   crossAxisAlignment: CrossAxisAlignment.center,
//                                   children: [
//                                     Container(
//                                         height: 34,
//                                         alignment: Alignment.center,
//                                         child: CustomImageWidget(
//                                           imagePath:
//                                               StaticAssets.arrowNarrowLeft,
//                                           imageType: 'svg',
//                                           height: 24,
//                                         )),
//                                     const SizedBox(
//                                       height: 42,
//                                     ),
//                                     Container(
//                                         alignment: Alignment.center,
//                                         child: CustomImageWidget(
//                                           imagePath: StaticAssets.kycWelcome,
//                                           imageType: 'svg',
//                                           height: 200,
//                                         )),
//                                     const SizedBox(
//                                       height: 22,
//                                     ),
//                                     Row(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.center,
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.center,
//                                       children: [
//                                         Text(
//                                           "Verify your",
//                                           style: GoogleFonts.inter(
//                                               color: Color(0xff2C2C2C),
//                                               fontSize: 25,
//                                               fontWeight: FontWeight.w500),
//                                         ),
//                                         Text(
//                                           " identity",
//                                           style: GoogleFonts.inter(
//                                               color: CustomColor.green,
//                                               fontSize: 25,
//                                               fontWeight: FontWeight.w500),
//                                         ),
//                                       ],
//                                     ),
//                                     const SizedBox(
//                                       height: 10,
//                                     ),
//                                     Text(
//                                       message,
//                                       textAlign: TextAlign.center,
//                                       style: GoogleFonts.inter(
//                                           color: Colors.black,
//                                           fontSize: 15,
//                                           fontWeight: FontWeight.w500),
//                                     )
//                                   ],
//                                 ),
//                               ),
//                               const SizedBox(
//                                 height: 10,
//                               ),
//                               PrimaryButtonWidget(
//                                 onPressed: () => launchSDK(),
//                                 buttonText: 'Continue',
//                               ),
//                               const SizedBox(
//                                 height: 30,
//                               )
//                             ],
//                           ),
//                   ),
//                 ),
//               );
//             }),
//       ),
//     );
//   }
//
//   void iOS_Permission() async {
//     NotificationSettings settings = await _firebaseMessaging.requestPermission(
//         alert: true, badge: true, sound: true);
//
//     debugPrint("123Settings registered: ${settings.authorizationStatus}");
//   }
//
//   void firebaseCloudMessaging_Listeners(BuildContext context) {
//     FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
//         alert: true, badge: true, sound: true);
//
//     FirebaseMessaging.instance.getInitialMessage().then((message) {
//       if (message != null) {
//         debugPrint(' kyc terminated');
//         try {
//           if (message.notification != null) {
//             if (message.data['category'] == 'kyc_verified') {
//               Navigator.pushNamedAndRemoveUntil(
//                   context, 'setPinScreen', (route) => false);
//             } else if (message.data['category'] == 'kyc_rejected') {
//               Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
//             }
//           }
//         } catch (e) {
//           debugPrint(e.toString());
//         }
//       }
//     });
//
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       debugPrint('A new onmessage event was published!');
//
//       debugPrint('message *** ${message.data}');
//
//       try {
//         if (message.notification != null) {
//           debugPrint(message.data['category']);
//
//           if (message.data['category'] == 'kyc_verified') {
//             Navigator.pushNamedAndRemoveUntil(
//                 context, 'setPinScreen', (route) => false);
//           } else if (message.data['category'] == 'kyc_rejected') {
//             Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
//           }
//         }
//       } catch (e) {
//         debugPrint(e.toString());
//       }
//     });
//
//     FirebaseMessaging.onBackgroundMessage(myBackgroundMessageHandler);
//
//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//       debugPrint('A new onMessageOpenedApp event was published!');
//
//       try {
//         if (message.notification != null) {
//           if (message.data['category'] == 'kyc_verified') {
//             Navigator.pushNamedAndRemoveUntil(
//                 context, 'setPinScreen', (route) => false);
//           } else if (message.data['category'] == 'kyc_rejected') {
//             Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
//           }
//         }
//       } catch (e) {
//         debugPrint(e.toString());
//       }
//     });
//   }
// }
//
// Future myBackgroundMessageHandler(RemoteMessage message) async {
//   if (message.data.isNotEmpty) {
//     debugPrint(
//         'dashboard screen on myBackgroundMessageHandler dashboard $message');
//   }
//
//   if (message.notification != null) {
//     debugPrint(
//         'dashboard screen on myBackgroundMessageHandler dashboard $message');
//   }
// }

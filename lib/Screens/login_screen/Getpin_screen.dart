// // ignore_for_file: unused_local_variable, unnecessary_null_comparison
//
// import 'dart:io';
//
// import 'package:gptbanqbusiness/Models/application.dart';
// import 'package:gptbanqbusiness/Screens/Sign_up_screens/bloc/signup_bloc.dart';
// import 'package:gptbanqbusiness/Screens/Sign_up_screens/touchID_screen.dart';
// import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
// import 'package:gptbanqbusiness/utils/location_serveci.dart';
// import 'package:gptbanqbusiness/utils/user_data_manager.dart';
// import 'package:gptbanqbusiness/utils/validator.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:local_auth/local_auth.dart';
// import 'package:package_info_plus/package_info_plus.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:seon_sdk_flutter_plugin/seon_sdk_flutter_plugin.dart';
// import 'package:uuid/uuid.dart';
//
// import '../../keys/User.dart';
// import '../../utils/assets.dart';
// import '../../utils/custom_style.dart';
// import '../../utils/input_fields/custom_pincode_input_field_widget.dart';
// import '../../utils/permissions/permission_manager.dart';
// import '../../utils/strings.dart';
// import '../../widgets/custom_loading/cutom_progress_bar.dart';
// import '../../widgets/success/success_widget.dart';
// import '../../widgets/toast/custom_toast.dart';
// import '../dashboard/bloc/dashboard_bloc.dart';
//
// class GetpinScreen extends StatefulWidget {
//   const GetpinScreen({super.key});
//
//   @override
//   State<GetpinScreen> createState() => _GetpinScreenState();
// }
//
// class _GetpinScreenState extends State<GetpinScreen> {
//   String currunttext = '';
//   final String seonSessionId = const Uuid().v4();
//   String _seonSession = 'Unknown';
//   bool _isLoading = false; // Add this state variable
//
//   final _seonSdkFlutterPlugin = SeonSdkFlutterPlugin();
//
//   final SignupBloc _signupBloc = SignupBloc();
//
//   final _formkey = GlobalKey<FormState>();
//
//   final TextEditingController _pincontrol = TextEditingController();
//   final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
//   final LocalAuthentication _localAuthentication = LocalAuthentication();
//
//   FocusNode focusNode = FocusNode();
//
//   Future<void> getIsUsingBiometricAuth() async {
//     String isBioMetric = await UserDataManager().getIsUsingBiometricAuth();
//
//     if (isBioMetric == '1') {
//       await _authorizeNow();
//     }
//   }
//
//   Future<void> getNewToken() async {
//     PackageInfo packageInfo = await PackageInfo.fromPlatform();
//
//     UserDataManager().getPin().then((pin) {
//       _signupBloc.add(GetUserPinEvent(
//           userpin: pin, version: packageInfo.version, seonData: _seonSession));
//     });
//   }
//
//   void iOS_Permission() async {
//     NotificationSettings settings = await _firebaseMessaging.requestPermission(
//         alert: true, badge: true, sound: true);
//
//     debugPrint("123Settings registered: ${settings.authorizationStatus}");
//   }
//
//   // Map modifyIosJson(Map<String, dynamic> message) {
//   //   message['data'] = Map.from(message);
//   //   message['notification'] = message['aps']['alert'];
//   //
//   //   return message;
//   // }
//
//   Future<void> _authorizeNow() async {
//     final canCheckBiometrics = await _localAuthentication.canCheckBiometrics;
//     FocusScope.of(context).requestFocus(FocusNode());
//
//     if (canCheckBiometrics) {
//       List<BiometricType> availableBiometricTypes =
//           await _localAuthentication.getAvailableBiometrics();
//
//       if (Platform.isIOS) {
//         debugPrint("ABABA **************** iOS");
//
//         if (availableBiometricTypes.contains(BiometricType.face)) {
//           final isAuthenticated = await _localAuthentication.authenticate(
//               localizedReason: Strings.SCAN_TOUCH_ID,
//               options: const AuthenticationOptions(
//                   stickyAuth: true, useErrorDialogs: true));
//
//           if (isAuthenticated) {
//             getNewToken();
//
//             debugPrint("store data in storage");
//           } else {
//             debugPrint("Not authenticated");
//           }
//           // Face ID.
//         } else if (availableBiometricTypes
//             .contains(BiometricType.fingerprint)) {
//           final isAuthenticated = await _localAuthentication.authenticate(
//               localizedReason: Strings.SCAN_TOUCH_ID,
//               options: const AuthenticationOptions(
//                   stickyAuth: true, useErrorDialogs: true));
//
//           if (isAuthenticated) {
//             getNewToken();
//           } else {
//             debugPrint("Not authenticated");
//           }
//
//           // Touch ID.
//         }
//       } else if (Platform.isAndroid) {
//         debugPrint("ABABA **************** Android");
//
//         if (availableBiometricTypes.contains(BiometricType.strong)) {
//           final isAuthenticated = await _localAuthentication.authenticate(
//               localizedReason: Strings.SCAN_TOUCH_ID,
//               options: const AuthenticationOptions(
//                   stickyAuth: true, useErrorDialogs: true));
//
//           if (isAuthenticated) {
//             getNewToken();
//           } else {
//             debugPrint("Not authenticated");
//           }
//           // Face ID.
//         } else if (availableBiometricTypes
//             .contains(BiometricType.fingerprint)) {
//           final isAuthenticated = await _localAuthentication.authenticate(
//               localizedReason: Strings.SCAN_TOUCH_ID,
//               options: const AuthenticationOptions(
//                   stickyAuth: true, useErrorDialogs: true));
//
//           if (isAuthenticated) {
//             getNewToken();
//           } else {
//             debugPrint("Not authenticated");
//           }
//           // Touch ID.
//         }
//       }
//     }
//   }
//
//   @override
//   void initState() {
//     firebaseCloudMessaging_Listeners(context);
//
//     super.initState();
//     UserDataManager().clearUserIbanData();
//     User.Screen = "Getpin";
//
//     try {
//       _seonSdkFlutterPlugin.setGeolocationEnabled(true);
//       _seonSdkFlutterPlugin.setGeolocationTimeout(500);
//       getFingerprint();
//     } catch (e) {
//       debugPrint('$e');
//     }
//
//     PermissionManager.checkAndRequestPermissions(
//       context,
//       onDataCollected: (jsonData) {
//         debugPrint('Collected JSON data in AnotherScreen: $jsonData');
//         UserDataManager().userDeviceInfoSave(jsonData.toString());
//       },
//     );
//   }
//
//   // Method to get fingerprint
//   Future<void> getFingerprint() async {
//     setState(() {
//       _isLoading = true;
//     });
//
//     String fingerprint;
//     try {
//       fingerprint = await _seonSdkFlutterPlugin
//               .getFingerprint("${Strings.appName}-$seonSessionId") ??
//           'Error getting fingerprint';
//     } catch (e) {
//       fingerprint = 'Failed to get fingerprint $e';
//     }
//
//     if (!mounted) return;
//
//     setState(() {
//       _seonSession = fingerprint;
//       debugPrint(
//           "Seon session ID ---------- ${Strings.appName}-$seonSessionId");
//       debugPrint("Seon fingerprint ---------- $_seonSession");
//       _isLoading = false;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         backgroundColor: CustomColor.scaffoldBg,
//         resizeToAvoidBottomInset: false,
//         body: BlocListener(
//             bloc: _signupBloc,
//             listener: (context, SignupState state) {
//               debugPrint(
//                   "------------------------------------testing ap-------------------");
//               debugPrint(state.userGetPinModel?.status.toString());
//               debugPrint(
//                   "------------------------------------testing ap-------------------");
//               if (state.userGetPinModel?.status == 1) {
//                 UserDataManager().saveToken(state.userGetPinModel!.token!);
//                 User.isIban = state.userGetPinModel?.isIban;
//                 User.hidepage = state.userGetPinModel!.hidepage!;
//                 User.hidecdg = state.userGetPinModel!.hidecdg!;
//                 User.isEu = state.userGetPinModel!.isEu!;
//                 User.showGc = state.userGetPinModel!.showgc!;
//                 User.tcInvestment = state.userGetPinModel!.tcInvestment!;
//                 User.isCdgShow = state.userGetPinModel!.tcInvestment!;
//                 User.tcCrypto = state.userGetPinModel!.tcCrypto!;
//                 User.isCardEu = state.userGetPinModel!.isCardEu!;
//                 User.hideinvest = state.userGetPinModel!.hideinvest!;
//                 User.tcCdg = state.userGetPinModel!.tcCdg!;
//                 User.cryptoGatewayHide = state.userGetPinModel!.isCryptoMerchant!;
//                 User.hideshocloudmine =
//                     state.userGetPinModel!.hideshocloudmine!;
//                 User.moduleinvestment =
//                     state.userGetPinModel!.moduleinvestment!;
//                 var username =  state.userGetPinModel!.uname!;
//                 UserDataManager().setUserNameSave(username);
//
//                 debugPrint(
//                     "------------------------------------testing ap-------------------");
//                 // debugPrint(_userstates.user.toString());
//                 debugPrint(
//                     "------------------------------------testing ap-------------------");
//                 Navigator.pushNamedAndRemoveUntil(
//                     context, 'dashboard', (route) => false);
//               } else if (state.userGetPinModel?.status == 0) {
//                 // UserDataManager().saveToken(state.userGetPinModel!.token!);
//                 CustomToast.showError(
//                     context, "Sorry!", state.userGetPinModel!.message!);
//               } else if (state.userGetPinModel?.status == 2) {
//                 UserDataManager().saveToken(state.userGetPinModel!.token!);
//                 Navigator.pushAndRemoveUntil(
//                     context,
//                     MaterialPageRoute(
//                       builder: (ctx) => SuccessWidget(
//                         imageType: SuccessImageType.warning,
//                         title: "Upgrade App",
//                         subTitle: state.userGetPinModel!.message!,
//                         btnText: "",
//                         disableButton: true,
//                         onTap: () {
//                           // Navigator.pop(context);
//                         },
//                       ),
//                     ),
//                     (route) => false);
//               } else if (state.userGetPinModel?.status == 20) {
//                 //for id proof
//                 User.updateDocStatus = state.userGetPinModel!.status!;
//                 Navigator.pushNamedAndRemoveUntil(
//                     context, 'updateDocScreen', (route) => false);
//               }
//               //
//               //
//               // else if (state.userGetPinModel?.status == 12) {
//               //   //for address proof
//               //   User.updateDocStatus = state.userGetPinModel!.status!;
//               //   Navigator.pushNamedAndRemoveUntil(
//               //       context, 'updateDocScreen', (route) => false);
//               // } else if (state.userGetPinModel?.status == 13) {
//               //   //for selfie - liveness
//               //   User.updateDocStatus = state.userGetPinModel!.status!;
//               //   Navigator.pushNamedAndRemoveUntil(
//               //       context, 'updateDocScreen', (route) => false);
//               // }
//             },
//             child: BlocBuilder(
//                 bloc: _signupBloc,
//                 builder: (context, SignupState state) {
//                   return SafeArea(
//                     child: ProgressHUD(
//                       inAsyncCall: state.isloading,
//                       child: Container(
//                         width: double.maxFinite,
//                         height: double.maxFinite,
//                         padding:
//                             const EdgeInsets.only(left: 25, right: 25, top: 40),
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.start,
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const SizedBox(
//                               height: 50,
//                             ),
//                             Container(
//                               alignment: Alignment.center,
//                               child: Text(
//                                 Strings.setOtpTitle,
//                                 style: CustomStyle.loginVerifyTitleTextStyle,
//                               ),
//                             ),
//                             const SizedBox(
//                               height: 32,
//                             ),
//                             Form(
//                                 key: _formkey,
//                                 child: CustomPinCodeInputFieldWidget(
//                                   appContext: context,
//                                   controller: _pincontrol,
//                                   onCompleted: (v) async {
//                                     debugPrint("Completed");
//                                     PackageInfo packageInfo =
//                                         await PackageInfo.fromPlatform();
//
//                                     String orderConfirm =
//                                         await UserDataManager()
//                                             .getGiftCardOrderConfirm();
//
//                                     UserDataManager()
//                                         .cardNumberShowSave("true");
//
//                                     if (orderConfirm == "Yes") {
//                                       debugPrint("order Confirmed");
//                                       final DashboardBloc
//                                           buyGiftCardConfirmDetails =
//                                           DashboardBloc();
//
//                                       buyGiftCardConfirmDetails
//                                           .add(GiftCardGetOrderConfirmEvent());
//                                       // buyGiftCardScreen
//                                       Navigator.pushNamed(
//                                           context, "buyGiftCardScreen");
//                                     } else {
//                                       _signupBloc.add(GetUserPinEvent(
//                                           userpin: _pincontrol.text,
//                                           version: packageInfo.version,
//                                           seonData: ""));
//                                     }
//                                   },
//                                   validator: (value) {
//                                     return Validator.validateValues(
//                                         context: context,
//                                         value:
//                                             value!); // Replace with your validation logic
//                                   },
//                                 )),
//                             const SizedBox(
//                               height: 50,
//                             ),
//                             Application.isBiometricsSupported
//                                 ? InkWell(
//                                     onTap: () {
//                                       Application.isBioMetric == '1'
//                                           ? getIsUsingBiometricAuth()
//                                           : UserDataManager()
//                                               .getPin()
//                                               .then((pin) => Navigator.push(
//                                                     context,
//                                                     MaterialPageRoute(
//                                                       builder: (context) =>
//                                                           TouchidScreen(
//                                                         userPin: pin,
//                                                       ),
//                                                     ),
//                                                   ));
//                                     },
//                                     child: Container(
//                                       alignment: Alignment.center,
//                                       child: SvgPicture.asset(
//                                         StaticAssets.fingerprint,
//                                         width: 100,
//                                         height: 100,
//                                       ),
//                                     ),
//                                   )
//                                 : Container(),
//                             const SizedBox(
//                               height: 24,
//                             ),
//                             Application.isBiometricsSupported
//                                 ? Container(
//                                     alignment: Alignment.center,
//                                     padding:
//                                         EdgeInsets.symmetric(horizontal: 30),
//                                     child: Text(
//                                       Strings.setOtpSubTitle,
//                                       textAlign: TextAlign.center,
//                                       style:
//                                           CustomStyle.setPinSubTitleTextStyle,
//                                     ),
//                                   )
//                                 : Container()
//                           ],
//                         ),
//                       ),
//                     ),
//                   );
//                 })));
//   }
//
//   void firebaseCloudMessaging_Listeners(BuildContext context) {
//     iOS_Permission();
//
//     _firebaseMessaging.getToken().then((token) {
//       User.deviceToken = token;
//       debugPrint("_123firebaseMessaging.getToken:  ${token!}");
//     });
//
//     FirebaseMessaging.instance.getInitialMessage().then((message) async {
//       if (message != null) {
//         debugPrint('on Lunch');
//
//         if (message.notification != null) {
//           if (message.data['category'] == 'current-location') {
//             if (await Permission.location.isGranted) {
//               LocationService().getCurrentLocation();
//             }
//           }
//
//           // User.notification=1;
//           // User.remoteMessage= message;
//         }
//       }
//     });
//
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       // if(message.notification != null)
//       //           {
//       //             User.notification=1;
//       //             User.remoteMessage= message;
//       //           }
//     });
//
//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
//       debugPrint('dashboard screen on onResume $message');
//
//       if (message.notification != null) {
//         if (message.data['category'] == 'current-location') {
//           if (await Permission.location.isGranted) {
//             LocationService().getCurrentLocation();
//           }
//         }
//
//         // User.notification=1;
//         // User.remoteMessage= message;
//       }
//     });
//
//     FirebaseMessaging.onBackgroundMessage(myBackgroundMessageHandler);
//   }
// }
//
// Future myBackgroundMessageHandler(RemoteMessage message) async {
//   if (message.data != null) {
//     // Handle data message
//     debugPrint('get pin screen on myBackgroundMessageHandler   $message');
//     final dynamic data = message.data;
//     if (message.data['category'] == 'current-location') {
//       if (await Permission.location.isGranted) {
//         LocationService().getCurrentLocation();
//       }
//     }
//
//     // User.notification=1;
//     // User.remoteMessage= message;
//   }
//
//   if (message.notification != null) {
//     // Handle notification message
//     debugPrint('get pin on myBackgroundMessageHandler   $message');
//     final dynamic notification = message.notification;
//
//     if (message.data['category'] == 'current-location') {
//       if (await Permission.location.isGranted) {
//         LocationService().getCurrentLocation();
//       }
//     }
//   }
//
//   // Or do other work.
// }

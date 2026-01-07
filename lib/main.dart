import 'package:gptbanqbusiness/Config/Custom_route.dart';
import 'package:gptbanqbusiness/Config/bloc/app_bloc.dart';
import 'package:gptbanqbusiness/Models/application.dart';
import 'package:gptbanqbusiness/Screens/Profile_screen/bloc/profile_bloc.dart';
import 'package:gptbanqbusiness/Screens/Sign_up_screens/bloc/signup_bloc.dart';
import 'package:gptbanqbusiness/Screens/crypto_screen/bloc/crypto_bloc.dart';
import 'package:gptbanqbusiness/Screens/currency_convert_screen/bloc/converter_bloc.dart';
import 'package:gptbanqbusiness/Screens/dashboard/bloc/dashboard_bloc.dart';
import 'package:gptbanqbusiness/Screens/investment/bloc/investment_bloc.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/bloc/support_ticket_bloc.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/support_ticket_chat_screen.dart';
import 'package:gptbanqbusiness/Screens/transfer_screen/bloc/transfer_bloc.dart';
import 'package:gptbanqbusiness/Screens/update_doc_section/bloc/update_doc_bloc.dart';
import 'package:gptbanqbusiness/Screens/wallet_transfer_section/bloc/wallet_transfer_bloc.dart';
import 'package:gptbanqbusiness/utils/location_serveci.dart';
import 'package:gptbanqbusiness/utils/strings.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:permission_handler/permission_handler.dart';

import 'Config/locale_cubit.dart';
import 'Screens/Pos_Screen/bloc/pos_bloc.dart';
import 'Screens/splash_screen/bloc/splash_bloc.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'services/push_notification_service.dart';
import 'translation/dynamic_translator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await PushNotificationService.instance.init();


  if (await Permission.location.isGranted) {
    LocationService().getCurrentLocation();
  }

  geo.Geolocator.getServiceStatusStream().listen((geo.ServiceStatus status) {
    LocationService().check();
  });

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<DynamicTranslator>(
          create: (_) => DynamicTranslator(),
          dispose: (t) => t.dispose(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AppBloc()),
          BlocProvider(create: (_) => LocaleCubit()),
          BlocProvider(create: (_) => SplashBloc()),
          BlocProvider(create: (_) => CryptoBloc()),
          BlocProvider(create: (_) => CryptoBloc()),
          BlocProvider(create: (_) => ConverterBloc()),
          BlocProvider(create: (_) => DashboardBloc()),
          BlocProvider(create: (_) => InvestmentBloc()),
          BlocProvider(create: (_) => ProfileBloc()),
          BlocProvider(create: (_) => SignupBloc()),
          BlocProvider(create: (_) => TransferBloc()),
          BlocProvider(create: (_) => SupportTicketBloc()),
          BlocProvider(create: (_) => UpdateDocBloc()),
          BlocProvider(create: (_) => WalletTransferBloc()),
          BlocProvider(create: (_) => PosBloc()),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();

    // FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    //   if (!mounted) return;
    //   _handleMessage(message);
    // });
  }

  // void _handleMessage(RemoteMessage message) {
  //   final data = message.data;
  //   final category = data['category']?.toString();
  //
  //   if (category == 'ticket_chat') {
  //     final id = data['unique_id']?.toString();
  //     if (id != null && id.isNotEmpty) {
  //       WidgetsBinding.instance.addPostFrameCallback((_) {
  //         Application.navKey.currentState?.push(
  //           MaterialPageRoute(
  //             builder: (_) => SupportTicketChatScreen(
  //               ticketTitle: id,
  //               ticketCode: id,
  //             ),
  //           ),
  //         );
  //       });
  //       return;
  //     }
  //   }
  //
  //   Application.navKey.currentState
  //       ?.pushNamedAndRemoveUntil('dashboard', (route) => false);
  // }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(414, 896),
      builder: (_, __) {
        return MaterialApp(
          title: Strings.appName,
          debugShowCheckedModeBanner: false,
          onGenerateRoute: generatroutecustomRoute,
          initialRoute: '/',
          navigatorKey: Application.navKey,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.white),
            useMaterial3: true,
          ),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        );
      },
    );
  }
}

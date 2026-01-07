import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';

import '../../keys/User.dart';
import '../../translation/dyn_text.dart';
import '../../widgets/custom_loading/cutom_progress_bar.dart';
import '../dashboard/bloc/dashboard_bloc.dart';
import '../Profile_screen/Profile_screen.dart';

// ✅ localization
import '../../l10n/app_localizations.dart';

class PrepaidCardActivatedScreen extends StatefulWidget {
  const PrepaidCardActivatedScreen({super.key});

  @override
  State<PrepaidCardActivatedScreen> createState() =>
      _PrepaidCardActivatedScreenState();
}

class _PrepaidCardActivatedScreenState extends State<PrepaidCardActivatedScreen> {
  bool active = false;
  bool showNumber = false;
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _transactions = [];
  List<Map<String, dynamic>> _filteredTransactions = [];

  final DashboardBloc _dashboardBloc = DashboardBloc();

  Future<void> _onRefresh() async {
    debugPrint('_onRefresh');
    _dashboardBloc.add(DashboarddataEvent());
  }

  @override
  void initState() {
    super.initState();
    User.Screen = 'prepaidCardActivatedScreen';

    _dashboardBloc.add(DashboarddataEvent());
    _loadDataFromApi();
    _searchController.addListener(_onSearchChanged);
  }

  void _loadDataFromApi() {
    // Simulated API data (these are sample values; typically not localized)
    List<Map<String, dynamic>> apiData = [
      {
        'name': 'Martin Jason',
        'paymentMethod': 'Card Payment',
        'amount': '-400,00 €',
        'status': 'Complete',
      },
      {
        'name': 'John Doe',
        'paymentMethod': 'Online Payment',
        'amount': '-200,00 €',
        'status': 'Pending',
      },
    ];
    setState(() {
      _transactions = apiData;
      _filteredTransactions = _transactions;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    String query = _searchController.text;
    setState(() {
      if (query.isEmpty) {
        _filteredTransactions = _transactions;
      } else {
        _filteredTransactions = _transactions
            .where((transaction) =>
        transaction['name'].toLowerCase().contains(query.toLowerCase()) ||
            transaction['paymentMethod'].toLowerCase().contains(query.toLowerCase()) ||
            transaction['amount'].toLowerCase().contains(query.toLowerCase()) ||
            transaction['status'].toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        statusBarColor: Color(0xffFAFAFA),
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xffFAFAFA),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xffFAFAFA),
        body: BlocListener(
          bloc: _dashboardBloc,
          listener: (context, DashboardState state) {},
          child: BlocBuilder(
            bloc: _dashboardBloc,
            builder: (context, DashboardState state) {
              return SafeArea(
                child: ProgressHUD(
                  inAsyncCall: state.isloading,
                  child: RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          appBarSection(context, state, t),
                          cardSection(context),
                          // waitingToBeAssigned(context, t),
                          const SizedBox(height: 20),
                          topUpWidget(context, t),
                          cardDetailsSection(context, t),
                          transaction(context, t),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Container appBarSection(BuildContext context, state, AppLocalizations t) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              DynText(
                t.prepaidCardsDashboardTitle,
                style: GoogleFonts.inter(
                  color: Color(0xffC4C4C4),
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Container(
            alignment: Alignment.centerRight,
            height: 90,
            width: 80,
            child: Stack(
              alignment: Alignment.centerRight,
              children: [
                InkWell(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      PageTransition(
                        type: PageTransitionType.scale,
                        alignment: Alignment.center,
                        isIos: true,
                        duration: const Duration(microseconds: 500),
                        child: const ProfileScreen(),
                      ),
                    );
                  },
                  child: Container(
                    width: 70,
                    height: 70,
                    alignment: Alignment.centerRight,
                    child: CircleAvatar(
                      backgroundImage:
                      NetworkImage(state.dashboardModel!.profileimage!),
                      radius: 35,
                    ),
                  ),
                ),
                Container(
                  width: 80,
                  alignment: Alignment.topLeft,
                  child: Image.asset('images/message-question.png'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Container cardSection(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pushNamedAndRemoveUntil(
                  context, 'cardScreen', (route) => false);
            },
            child: Image.asset(
              "images/backarrow.png",
              color: const Color(0xff373737),
              height: 24,
              width: 24,
            ),
          ),
          Center(
            child: Image.asset(
              "images/card/prepaid_card.png",
              width: MediaQuery.of(context).size.width * 0.65,
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.pushNamedAndRemoveUntil(
                  context, 'cardSettingsScreen', (route) => true);
            },
            child: Image.asset(
              "images/settings.png",
              color: const Color(0xff090B78),
              height: 35,
              width: 35,
            ),
          ),
        ],
      ),
    );
  }

  Container waitingToBeAssigned(BuildContext context, AppLocalizations t) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xffF1EDED),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: DynText(
              t.prepaidWaitingDescription,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: Color(0xFF686868),
                fontSize: 12,
                fontWeight: FontWeight.normal,
                height: 1,
              ),
            ),
          ),
          Container(
            height: 37,
            alignment: Alignment.center,
            margin: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              color: const Color.fromRGBO(172, 172, 172, 1),
              border: Border.all(
                color: const Color.fromRGBO(196, 196, 196, 1),
                width: 1,
              ),
            ),
            child: DynText(
              t.prepaidWaitingStatus,
              textAlign: TextAlign.left,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.normal,
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Container topUpWidget(BuildContext context, AppLocalizations t) {
    return Container(
      height: 55,
      margin: const EdgeInsets.symmetric(horizontal: 30),
      padding: const EdgeInsets.only(right: 20),
      decoration: BoxDecoration(
        color: const Color(0xffEDEBEB),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Image.asset("images/card/prepaid_card.png"),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: GestureDetector(
                  onTap: () {},
                  child: Image.asset(
                    "images/add_square_new.png",
                    height: 24,
                    width: 24,
                  ),
                ),
              ),
              DynText(
                t.prepaidTopup,
                textAlign: TextAlign.left,
                style: GoogleFonts.inter(
                  color: Colors.black,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                DynText(
                  t.prepaidBalance,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.inter(
                    color: Colors.black,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                // Amount is data; keep as data (not localized string)
                 Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DynText(
                      '€',
                      style: GoogleFonts.inter(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    DynText(
                      '2.10040',
                      style: GoogleFonts.inter(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Center cardDetailsSection(BuildContext context, AppLocalizations t) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: const Color(0xffEDEBEB),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                DynText(
                  t.prepaidNumberLabel,
                  textAlign: TextAlign.left,
                  style: GoogleFonts.inter(
                    color: Colors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                    height: 1,
                  ),
                ),
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: showNumber
                          ? DynText(
                        t.prepaidCardFullNumberExample,
                        style: GoogleFonts.inter(
                          color: Colors.black,
                          fontSize: 10,
                          fontWeight: FontWeight.normal,
                          height: 1,
                        ),
                      )
                          : DynText(
                        t.prepaidCardMaskedNumberExample,
                        style: GoogleFonts.inter(
                          color: Colors.black,
                          fontSize: 10,
                          fontWeight: FontWeight.normal,
                          height: 1,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          showNumber = !showNumber;
                        });
                      },
                      child: Container(
                        alignment: Alignment.center,
                        width: 57,
                        height: 28,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(11),
                          color: const Color(0xff1C3C79),
                          border: Border.all(
                            color: const Color(0xffC4C4C4),
                            width: 1,
                          ),
                        ),
                        child: DynText(
                          showNumber ? t.commonHide : t.commonShow,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.normal,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 10),
              child: const Divider(color: Color(0xffB6B6B6), height: 1),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                DynText(
                  t.prepaidExpiryLabel,
                  textAlign: TextAlign.left,
                  style: GoogleFonts.inter(
                    color: Colors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                    height: 1,
                  ),
                ),
                DynText(
                  t.prepaidExpiryExample,
                  style: GoogleFonts.inter(
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.normal,
                    height: 1,
                  ),
                ),
              ],
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 10),
              child: const Divider(color: Color(0xffB6B6B6), height: 1),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                DynText(
                  t.prepaidCvvLabel,
                  textAlign: TextAlign.left,
                  style: GoogleFonts.inter(
                    color: Colors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                    height: 1,
                  ),
                ),
                DynText(
                  t.prepaidCvvExample,
                  style: GoogleFonts.inter(
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.normal,
                    height: 1,
                  ),
                ),
              ],
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 10),
              child: const Divider(color: Color(0xffB6B6B6), height: 1),
            ),
          ],
        ),
      ),
    );
  }

  Column transaction(BuildContext context, AppLocalizations t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 30),
          child: DynText(
            t.prepaidTransactionsTitle,
            textAlign: TextAlign.left,
            style: GoogleFonts.inter(
              color: Colors.black,
              fontSize: 12,
              fontWeight: FontWeight.normal,
              height: 1,
            ),
          ),
        ),
        Container(
          height: 42,
          margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: const Color(0xFFEEF0F9),
          ),
          child: TextField(
            controller: _searchController,
            cursorColor: const Color(0xff888888),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.all(10),
              hintText: t.prepaidSearchTransactionHint,
              hintStyle: GoogleFonts.inter(
                color: const Color(0xffB2B1B1),
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(width: 1, color: Color(0xff888888)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(width: 1.2, color: Color(0xff888888)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(width: 1.2, color: Color(0xff888888)),
              ),
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 5),
          child: DynText(
            t.commonToday,
            textAlign: TextAlign.left,
            style: GoogleFonts.inter(
              color: Colors.black,
              fontSize: 12,
              fontWeight: FontWeight.normal,
              height: 1,
            ),
          ),
        ),
        SizedBox(
          height: 300,
          child: ListView.builder(
            itemCount: _filteredTransactions.length,
            shrinkWrap: true,
            physics: const ScrollPhysics(),
            itemBuilder: (BuildContext context, int index) {
              final tx = _filteredTransactions[index];
              final status = (tx['status'] ?? '').toString();
              final isComplete = status.toLowerCase() == 'complete';

              return InkWell(
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              height: 65,
                              width: 65,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                  width: 1,
                                  color: const Color(0xffE3E3E3),
                                ),
                              ),
                              child: const CircleAvatar(
                                child: Icon(
                                  Icons.swap_horiz_rounded,
                                  color: Color(0xff10245C),
                                  size: 30,
                                ),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  DynText(
                                    (tx['name'] ?? '').toString(),
                                    style: GoogleFonts.inter(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black,
                                    ),
                                  ),
                                  DynText(
                                    (tx['paymentMethod'] ?? '').toString(),
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          DynText(
                            (tx['amount'] ?? '').toString(),
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Colors.red,
                            ),
                          ),
                          DynText(
                            status,
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              color: isComplete ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        )
      ],
    );
  }
}

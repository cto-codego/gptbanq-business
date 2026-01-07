import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';

import 'package:gptbanqbusiness/Screens/Profile_screen/Profile_screen.dart';
import '../../keys/User.dart';
import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';
import '../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../widgets/toast/custom_toast.dart';
import '../dashboard/bloc/dashboard_bloc.dart';


class CardRequestScreen extends StatefulWidget {
  const CardRequestScreen({super.key});

  @override
  State<CardRequestScreen> createState() => _CardRequestScreenState();
}

class _CardRequestScreenState extends State<CardRequestScreen> {
  bool active = false;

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
    User.Screen = 'cardRequestScreen';

    _dashboardBloc.add(DashboarddataEvent());
    _loadDataFromApi();
    _searchController.addListener(_onSearchChanged);
  }

  void _loadDataFromApi() {
    // ✅ demo data (keep as-is, localization applies to UI texts)
    final apiData = <Map<String, dynamic>>[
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
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _dashboardBloc.close();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text;

    setState(() {
      if (query.isEmpty) {
        _filteredTransactions = _transactions;
      } else {
        _filteredTransactions = _transactions
            .where(
              (transaction) =>
          transaction['name']
              .toLowerCase()
              .contains(query.toLowerCase()) ||
              transaction['paymentMethod']
                  .toLowerCase()
                  .contains(query.toLowerCase()) ||
              transaction['amount']
                  .toLowerCase()
                  .contains(query.toLowerCase()) ||
              transaction['status']
                  .toLowerCase()
                  .contains(query.toLowerCase()),
        )
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return Scaffold(
      backgroundColor: const Color(0xffFAFAFA),
      body: BlocListener(
        bloc: _dashboardBloc,
        listener: (context, DashboardState state) {
          if (state.statusModel?.status == 0) {
            CustomToast.showError(
              context,
              t.sorryTitle, // ✅ localized
              state.statusModel!.message!,
            );
          }
        },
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        appBarSection(context, state),
                        cardSection(context),
                        waitingToBeAssigned(context),
                        payFrom(context),
                        transaction(context),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Container appBarSection(BuildContext context, state) {
    final t = AppLocalizations.of(context)!; // ✅ add this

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
                t.dashboardCardsTitle, // ✅ localized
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
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Center cardSection(BuildContext context) {
    return Center(
      child: Image.asset(
        "images/card/request_card.png",
        width: MediaQuery.of(context).size.width * 0.7,
      ),
    );
  }

  Container waitingToBeAssigned(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xffF1EDED),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: DynText(
              t.cardWaitingMessage, // ✅ localized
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
              t.waitingToBeAssignedLabel, // ✅ localized
              textAlign: TextAlign.left,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.normal,
                height: 1,
              ),
            ),
          )
        ],
      ),
    );
  }

  Container payFrom(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return Container(
      height: 55,
      margin: const EdgeInsets.symmetric(horizontal: 30),
      decoration: BoxDecoration(
        color: const Color(0xffE4E3E3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Image.asset("images/card/card_demo.png"),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 2.0, bottom: 7, right: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DynText(
                  t.payFromTitle, // ✅ localized
                  style: GoogleFonts.inter(
                    color: Colors.black,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                 SizedBox(
                  width: 240,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      DynText(
                        'Label (MAIN)',
                        style: GoogleFonts.inter(
                          color: Colors.black,
                          fontSize: 9,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      DynText(
                        'BE123456789012345',
                        style: GoogleFonts.inter(
                          color: Colors.black,
                          fontSize: 9,
                          fontWeight: FontWeight.normal,
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Column transaction(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 30),
          child: DynText(
            t.transactionsTitle, // ✅ localized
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
              hintText: t.searchTransactionHint, // ✅ localized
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
                borderSide:
                const BorderSide(width: 1.2, color: Color(0xff888888)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide:
                const BorderSide(width: 1.2, color: Color(0xff888888)),
              ),
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 5),
          child: DynText(
            t.todayLabel, // ✅ localized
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

              return InkWell(
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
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
                                children: [
                                  DynText(
                                    tx['name'],
                                    style: GoogleFonts.inter(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black,
                                    ),
                                  ),
                                  DynText(
                                    tx['paymentMethod'],
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          DynText(
                            tx['amount'],
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Colors.red,
                            ),
                          ),
                          DynText(
                            tx['status'],
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              color: tx['status'] == "Complete"
                                  ? Colors.green
                                  : Colors.red,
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
        ),
      ],
    );
  }
}

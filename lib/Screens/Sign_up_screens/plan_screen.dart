import 'package:gptbanqbusiness/Screens/Sign_up_screens/bloc/signup_bloc.dart';
import 'package:gptbanqbusiness/widgets/select_plan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../keys/User.dart';
import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';
import '../../widgets/buttons/default_back_button_widget.dart';
import '../../widgets/toast/custom_toast.dart'; // <-- localization import

class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  final SignupBloc _signupBloc = SignupBloc();
  final TextEditingController _plancontroller = TextEditingController();

  bool completed = false;

  @override
  void initState() {
    super.initState();
    _signupBloc.add(GetplanlistEvent());
    _signupBloc.add(PlanLinkEvent());
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // shorthand

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: BlocListener<SignupBloc, SignupState>(
        bloc: _signupBloc,
        listener: (context, state) {
          if (state.statusModel?.status == 1) {
            Navigator.pushNamedAndRemoveUntil(
                context, 'setPinScreen', (route) => false);
          } else if (state.statusModel?.status == 0) {
            CustomToast.showError(
                context, t.sorryTitle, state.statusModel!.message!);
          }
        },
        child: BlocBuilder<SignupBloc, SignupState>(
          bloc: _signupBloc,
          builder: (context, state) {
            return SafeArea(
              child: GestureDetector(
                onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
                child: Container(
                  width: double.maxFinite,
                  height: double.maxFinite,
                  padding: const EdgeInsets.only(left: 25, right: 25, top: 40),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (User.planpage == 1)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            DefaultBackButtonWidget(
                                onTap: () => Navigator.pop(context)),
                            const SizedBox.shrink(),
                          ],
                        ),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 100),
                            Center(
                              child: DynText(
                                t.planSelectTitle,
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xff2C2C2C),
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            Selectplaninput(
                              controller: _plancontroller,
                              label: '',
                              listitems: state.plansModel?.plan ?? const [],
                              selectString: t.planSelectTitle,
                              hint: t.planSelectHint,
                              changed: () {
                                setState(() => completed = true);
                              },
                            ),
                            const SizedBox(height: 72),
                            if (state.planlinkmodel?.personPriceLink != null &&
                                (state.planlinkmodel!.personPriceLink!
                                    .isNotEmpty))
                              InkWell(
                                onTap: () async {
                                  final url = Uri.parse(
                                      state.planlinkmodel!.personPriceLink!);
                                  if (await canLaunchUrl(url)) {
                                    await launchUrl(url,
                                        mode: LaunchMode.externalApplication);
                                  }
                                },
                                child: Center(
                                  child: DynText(
                                    t.plansLinkText,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      color: Color(0xff2C2C2C),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 60,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: completed
                              ? () {
                                  _signupBloc.add(UpgradeplanEvent(
                                      uniqueid: User.planuniquid));
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff10245C),
                            disabledBackgroundColor: const Color(0xffC4C4C4),
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            minimumSize: const Size.fromHeight(40),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          child: DynText(
                            t.commonConfirm, // shared key
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

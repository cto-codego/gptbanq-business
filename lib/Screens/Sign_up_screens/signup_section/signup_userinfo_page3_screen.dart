import 'package:gptbanqbusiness/keys/User.dart';
import 'package:gptbanqbusiness/widgets/input_fields/input_textform.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Config/bloc/app_respotary.dart';
import '../../../Models/base_model.dart';
import '../../../translation/dyn_text.dart';
import '../../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../../widgets/select_funds.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/custom_style.dart';
import '../../../utils/input_fields/custom_color.dart';
import '../../../utils/input_fields/tax_country_selector_widget.dart';
import '../../../widgets/buttons/default_back_button_widget.dart';
import '../../../widgets/buttons/primary_button_widget.dart';
import '../../../widgets/toast/custom_toast.dart';
import '../bloc/signup_bloc.dart';

class SignupUserInfoPage3Screen extends StatefulWidget {
  const SignupUserInfoPage3Screen({super.key});

  @override
  State<SignupUserInfoPage3Screen> createState() =>
      _SignupUserInfoPage3ScreenState();
}

class _SignupUserInfoPage3ScreenState extends State<SignupUserInfoPage3Screen> {
  final _signupUserInfoPage3Key = GlobalKey<FormState>();

  final TextEditingController _taxCountry = TextEditingController();
  final TextEditingController _taxNumberController = TextEditingController();
  final TextEditingController _sourceOfFundsController =
      TextEditingController();
  final TextEditingController _purposeOfAccountController =
      TextEditingController();

  bool active = false;

  final SignupBloc _signupBloc = SignupBloc();
  final AppRespo appRespo = AppRespo();

  @override
  void initState() {
    _signupUserInfoPage3Key.currentState?.validate();
    super.initState();
    _signupBloc.add(incomesourceEvent());
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      resizeToAvoidBottomInset: true,
      body: BlocListener(
        bloc: _signupBloc,
        listener: (context, SignupState state) {
          if (state.signUpResponseModel?.status == 1) {
            UserDataManager().statusMessageSave(
                state.signUpResponseModel!.message.toString());
            Navigator.pushNamedAndRemoveUntil(
                context, 'kycWelcomeScreen', (route) => false);
          } else if (state.signUpResponseModel?.status == 0) {
            CustomToast.showError(
                context, t.sorryTitle, state.signUpResponseModel!.message!);
          }
        },
        child: BlocBuilder(
          bloc: _signupBloc,
          builder: (context, SignupState state) {
            return SafeArea(
              child: Container(
                width: double.maxFinite,
                height: double.maxFinite,
                padding: const EdgeInsets.only(left: 16, right: 16, top: 40),
                child: ProgressHUD(
                  inAsyncCall: state.isloading,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          DefaultBackButtonWidget(
                              onTap: () => Navigator.pop(context)),
                          DynText(
                            t.stepCounter(3, 3),
                            style: CustomStyle.loginSubTitleStyle,
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      DynText(t.signUpTitleStep3,
                          style: CustomStyle.loginTitleStyle),
                      DynText(t.signUpSubTitleStep3,
                          style: CustomStyle.loginSubTitleStyle),
                      Expanded(
                        child: Form(
                          key: _signupUserInfoPage3Key,
                          child: ListView(
                            shrinkWrap: true,
                            children: [
                              TextCountrySelectorWidget(
                                controller: _taxCountry,
                                hint: t.commonSelectCountry,
                                label: t.countryTitle,
                                nationality: true,
                                listitems: BaseModel.availableCountriesList,
                                selectString: t.commonSelectCountry,
                                onCountrySelected: (value) {},
                                appRepo: appRespo,
                              ),
                              InputTextCustom(
                                controller: _taxNumberController,
                                hint: t.taxNumberHint,
                                label: t.taxNumberTitle,
                                isEmail: false,
                                isPassword: false,
                                onChanged: () {
                                  if (_signupUserInfoPage3Key.currentState!
                                      .validate()) {
                                    setState(() => active = true);
                                  }
                                },
                              ),
                              InputSelectFunds(
                                controller: _sourceOfFundsController,
                                hint: t.sourceOfFundsHint,
                                label: t.sourceOfFundsTitle,
                                listItems:
                                    state.incomeModel?.incomeSource ?? const [],
                                selectString: t.sourceOfFundsHint,
                              ),
                              InputTextCustom(
                                controller: _purposeOfAccountController,
                                hint: t.purposeOfAccountHint,
                                label: t.purposeOfAccountTitle,
                                isEmail: false,
                                isPassword: false,
                                onChanged: () {
                                  if (_signupUserInfoPage3Key.currentState!
                                      .validate()) {
                                    setState(() => active = true);
                                  }
                                },
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 20),
                                child: PrimaryButtonWidget(
                                  onPressed: () {
                                    if (_signupUserInfoPage3Key.currentState!
                                        .validate()) {
                                      User.taxincome =
                                          _taxNumberController.text;
                                      User.icomesource =
                                          _sourceOfFundsController.text;
                                      User.purpose =
                                          _purposeOfAccountController.text;
                                      _signupBloc
                                          .add(SignupPersonalDataEvent());
                                    }
                                  },
                                  buttonText: t.commonContinue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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

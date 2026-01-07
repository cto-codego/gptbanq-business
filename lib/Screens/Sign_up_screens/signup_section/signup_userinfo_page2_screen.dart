import 'package:gptbanqbusiness/Config/bloc/app_respotary.dart';
import 'package:gptbanqbusiness/keys/User.dart';
import 'package:gptbanqbusiness/widgets/input_fields/input_textform.dart';
import 'package:flutter/material.dart';

import '../../../Models/base_model.dart';
import '../../../translation/dyn_text.dart';
import '../../../widgets/inputtext_select.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/custom_style.dart';
import '../../../utils/input_fields/custom_color.dart';
import '../../../widgets/buttons/default_back_button_widget.dart';
import '../../../widgets/buttons/primary_button_widget.dart';

class SignupUserInfoPage2Screen extends StatefulWidget {
  const SignupUserInfoPage2Screen({super.key});

  @override
  State<SignupUserInfoPage2Screen> createState() =>
      _SignupUserInfoPage2ScreenState();
}

class _SignupUserInfoPage2ScreenState extends State<SignupUserInfoPage2Screen> {
  final _signupUserInfoPage2Key = GlobalKey<FormState>();

  final TextEditingController _residenceAddressController =
      TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _postalCodeController = TextEditingController();

  bool active = false;

  AppRespo appRespo = AppRespo();

  @override
  void initState() {
    super.initState();
    User.Screen = 'page3';
    appRespo.GetCountries();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // NEW

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Container(
          width: double.maxFinite,
          height: double.maxFinite,
          padding: const EdgeInsets.only(left: 16, right: 16, top: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  DefaultBackButtonWidget(onTap: () => Navigator.pop(context)),
                  DynText(t.stepCounter(2, 3),
                      style: CustomStyle.loginSubTitleStyle), // NEW
                ],
              ),
              const SizedBox(height: 15),

              // Keep your existing static strings (already in Strings)
              DynText(t.signUpTitleStep2,
                  style: CustomStyle.loginTitleStyle),
              DynText(t.signUpSubTitleStep2,
                  style: CustomStyle.loginSubTitleStyle),

              // Form
              Expanded(
                child: Form(
                  key: _signupUserInfoPage2Key,
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      InputSelect(
                        controller: _countryController,
                        hint: t.commonSelectCountry,
                        label: t.countryTitle,
                        nationality: false,
                        listitems: BaseModel.availableCountriesList,
                        selectString: t.commonSelectCountry,
                        onCountrySelected: (value) {},
                        appRepo: appRespo,
                      ),
                      InputTextCustom(
                        controller: _residenceAddressController,
                        hint: t.residenceAddressHint,
                        label: t.residenceAddressTitle,
                        isEmail: false,
                        isPassword: false,
                        onChanged: () {
                          if (_signupUserInfoPage2Key.currentState!
                              .validate()) {
                            setState(() => active = true);
                          }
                        },
                      ),
                      InputTextCustom(
                        controller: _cityController,
                        hint: t.cityHint,
                        label: t.cityTitle,
                        isEmail: false,
                        isPassword: false,
                        onChanged: () {
                          if (_signupUserInfoPage2Key.currentState!
                              .validate()) {
                            setState(() => active = true);
                          }
                        },
                      ),
                      InputTextCustom(
                        controller: _postalCodeController,
                        hint: t.postalCodeHint,
                        label: t.postalCodeTitle,
                        isEmail: false,
                        isPassword: false,
                        onChanged: () {
                          if (_signupUserInfoPage2Key.currentState!
                              .validate()) {
                            setState(() => active = true);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),

              PrimaryButtonWidget(
                onPressed: () {
                  if (_signupUserInfoPage2Key.currentState!.validate()) {
                    User.address = _residenceAddressController.text;
                    User.city = _cityController.text;
                    User.postcode = _postalCodeController.text;
                    Navigator.pushNamed(context, 'signUpUserInfoPage3Screen');
                  }
                },
                buttonText: t.commonNext,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:gptbanqbusiness/Config/bloc/app_respotary.dart';
import 'package:gptbanqbusiness/Models/country_info_model.dart';
import 'package:gptbanqbusiness/keys/User.dart';
import 'package:gptbanqbusiness/widgets/input_fields/input_textform.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../Models/base_model.dart';
import '../../../translation/dyn_text.dart';
import '../../../widgets/inputtext_select.dart';
import '../../../widgets/phone_input.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/custom_style.dart';
import '../../../utils/input_fields/gender_selector_widget.dart';
import '../../../widgets/buttons/default_back_button_widget.dart';
import '../../../widgets/buttons/primary_button_widget.dart';
import '../bloc/signup_bloc.dart';

class SignupUserInfoPage1Screen extends StatefulWidget {
  const SignupUserInfoPage1Screen({super.key});

  @override
  State<SignupUserInfoPage1Screen> createState() =>
      _SignupUserInfoPage1ScreenState();
}

class _SignupUserInfoPage1ScreenState extends State<SignupUserInfoPage1Screen> {
  final _signupUserInfoKey = GlobalKey<FormState>();

  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _nationalityController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  bool active = false;

  AppRespo appRepo = AppRespo();
  final SignupBloc _signupBloc = SignupBloc();
  List<CountryInfoModel> _countryList = [];

  @override
  void initState() {
    super.initState();
    _loadCountries();
    _signupBloc.add(incomesourceEvent());
  }

  Future<void> _loadCountries() async {
    await appRepo.GetCountries();
    setState(() {
      _countryList = BaseModel.availableCountriesList;
    });
  }

  void _validateForm() {
    setState(() {});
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  DefaultBackButtonWidget(onTap: () => Navigator.pop(context)),
                  DynText(t.stepCounter(1, 3),
                      style: CustomStyle.loginSubTitleStyle), // NEW
                ],
              ),
              const SizedBox(height: 15),
              DynText(t.signUpTitleStep1,
                  style: CustomStyle.loginTitleStyle),
              DynText(t.signUpSubTitleStep1,
                  style: CustomStyle.loginSubTitleStyle),
              Expanded(
                child: Form(
                  key: _signupUserInfoKey,
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      InputSelect(
                        controller: _nationalityController,
                        hint: t.commonSelectCountry,
                        label: t.nationalityTitle,
                        nationality: true,
                        listitems: _countryList,
                        selectString: t.commonSelectCountry,
                        onCountrySelected: (value) {},
                        appRepo: appRepo,
                      ),
                      CustomPhoneInputFieldWidget(
                        controller: _phoneController,
                        hint: t.phoneHint,
                        label: t.phoneTitle,
                        onChange: (value) {
                          _validateForm();
                          if (_signupUserInfoKey.currentState!.validate()) {
                            setState(() => active = true);
                          }
                        },
                        onCountrySelected: (value) {
                          debugPrint('Selected Country: ${value.countryName}');
                        },
                        appRepo: appRepo,
                      ),
                      InputTextCustom(
                        isEmail: false,
                        isPassword: false,
                        controller: _dobController,
                        hint: t.dobHint,
                        label: t.dobTitle,
                        readOnly: true,
                        suffixIconPath: StaticAssets.calendar,
                        onTap: () async {
                          active = true;
                          final pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(1920),
                            initialEntryMode: DatePickerEntryMode.calendarOnly,
                            lastDate: DateTime.now(),
                          );
                          if (pickedDate != null) {
                            _dobController.text =
                                DateFormat('dd-MM-yyyy').format(pickedDate);
                            setState(() {});
                          }
                        },
                      ),
                      OptionSelectorWidget(
                        controller: _genderController,
                        label: AppLocalizations.of(context)!.gender, // localized title
                        listItems: ["male", "female"], // fixed values
                        localizedLabels: {
                          "male": t.maleLabel,
                          "female": t.femaleLabel
                        },
                      ),
                    ],
                  ),
                ),
              ),
              PrimaryButtonWidget(
                onPressed: active
                    ? () {
                        if (_signupUserInfoKey.currentState!.validate()) {
                          User.Phonenumber = _phoneController.text;
                          User.Gender = _genderController.text;
                          User.dob = _dobController.text;
                          Navigator.pushNamed(
                              context, 'signUpUserInfoPage2Screen');
                        }
                      }
                    : null,
                buttonText: t.commonNext, // NEW
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:gptbanqbusiness/Screens/investment/bloc/investment_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:google_fonts/google_fonts.dart';

import '../../../Config/bloc/app_respotary.dart';
import '../../../Models/base_model.dart';
import '../../../keys/User.dart';
import '../../../l10n/app_localizations.dart';
import '../../../translation/dyn_text.dart';
import '../../../utils/input_fields/custom_color.dart';
import '../../../widgets/buttons/default_back_button_widget.dart';
import '../../../widgets/buttons/primary_button_widget.dart';
import '../../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../../widgets/input_fields/input_textform.dart';
import '../../../widgets/inputtext_select.dart';
import '../../../widgets/success/success_widget.dart';
import '../../../widgets/toast/custom_toast.dart';

class BuyCdgMasternodeInputAddressScreen extends StatefulWidget {
  BuyCdgMasternodeInputAddressScreen({
    super.key,
    required this.deviceId,
    required this.numberOfNode,
    required this.ibanId,
  });

  String deviceId, numberOfNode, ibanId;

  @override
  State<BuyCdgMasternodeInputAddressScreen> createState() =>
      _BuyCdgMasternodeInputAddressScreenState();
}

class _BuyCdgMasternodeInputAddressScreenState
    extends State<BuyCdgMasternodeInputAddressScreen> {
  final InvestmentBloc _investmentBloc = InvestmentBloc();
  final AppRespo appRespo = AppRespo();

  final _activeNFormKey = GlobalKey<FormState>();

  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _zipController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _phoneNumberController =
  TextEditingController();
  final TextEditingController _surnameOrCompanyController =
  TextEditingController();

  bool isButtonEnabled = false;

  @override
  void initState() {
    super.initState();

    _addressController.addListener(_checkFormValidity);
    _cityController.addListener(_checkFormValidity);
    _stateController.addListener(_checkFormValidity);
    _zipController.addListener(_checkFormValidity);
    _countryController.addListener(_checkFormValidity);
    _phoneNumberController.addListener(_checkFormValidity);
    _surnameOrCompanyController.addListener(_checkFormValidity);

    appRespo.GetCountries();
  }

  void _checkFormValidity() {
    setState(() {
      isButtonEnabled =
          _addressController.text.isNotEmpty &&
              _zipController.text.isNotEmpty &&
              _cityController.text.isNotEmpty &&
              _countryController.text.isNotEmpty &&
              _phoneNumberController.text.isNotEmpty &&
              _surnameOrCompanyController.text.isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      floatingActionButtonLocation:
      FloatingActionButtonLocation.centerFloat,
      body: BlocListener(
        bloc: _investmentBloc,
        listener: (context, InvestmentState state) {
          if (state.statusModel?.status == 1) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (ctx) => SuccessWidget(
                  imageType: SuccessImageType.success,
                  title: t.orderSuccess,
                  subTitle: state.statusModel!.message!,
                  btnText: t.home,
                  onTap: () {
                    Navigator.pushNamedAndRemoveUntil(
                      ctx,
                      "cdgMasternodeDashboardScreen",
                          (route) => false,
                    );
                  },
                  disableButton: false,
                ),
              ),
                  (route) => false,
            );
          } else if (state.statusModel?.status == 0) {
            CustomToast.showError(
              context,
              t.sorry,
              state.statusModel!.message!,
            );
          }
        },
        child: BlocBuilder(
          bloc: _investmentBloc,
          builder: (context, InvestmentState state) {
            return SafeArea(
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: RefreshIndicator(
                  onRefresh: () async {},
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    child: ListView(
                      children: [
                        _appBarSection(context, t),
                        Form(
                          key: _activeNFormKey,
                          child: Column(
                            children: [
                              InputTextCustom(
                                controller:
                                _surnameOrCompanyController,
                                hint: t.writeSurnameOrCompany,
                                label: t.surnameOrCompany,
                                isEmail: false,
                                isPassword: false,
                                onChanged: _checkFormValidity,
                              ),
                              InputTextCustom(
                                controller: _phoneNumberController,
                                hint: t.mobileNumber,
                                label: t.mobileNumberHint,
                                keyboardType: TextInputType.phone,
                                isEmail: false,
                                isPassword: false,
                                onChanged: _checkFormValidity,
                              ),
                              InputTextCustom(
                                controller: _addressController,
                                hint: t.writeAddress,
                                label: t.address,
                                isEmail: false,
                                isPassword: false,
                                onChanged: _checkFormValidity,
                              ),
                              InputTextCustom(
                                controller: _cityController,
                                hint: t.city,
                                label: t.city,
                                isEmail: false,
                                isPassword: false,
                                onChanged: _checkFormValidity,
                              ),
                              InputTextCustom(
                                controller: _stateController,
                                hint: t.state,
                                label: t.state,
                                isEmail: false,
                                isPassword: false,
                                onChanged: _checkFormValidity,
                              ),
                              InputTextCustom(
                                controller: _zipController,
                                keyboardType: TextInputType.number,
                                hint: t.postalCode,
                                label: t.postalCode,
                                isEmail: false,
                                isPassword: false,
                                onChanged: _checkFormValidity,
                              ),
                              InputSelect(
                                controller: _countryController,
                                hint: t.selectCountry,
                                label: t.country,
                                nationality: false,
                                listitems:
                                BaseModel.availableCountriesList,
                                selectString: t.selectCountry,
                                onCountrySelected: (value) {
                                  setState(() {
                                    User.CountryNameValue = value.phoneNameCode;
                                    print(User.CountryNameValue);
                                  });
                                  _checkFormValidity();
                                },
                                appRepo: appRespo,
                              ),
                              const SizedBox(height: 20),
                              PrimaryButtonWidget(
                                onPressed: isButtonEnabled
                                    ? () {
                                  if (_activeNFormKey
                                      .currentState!
                                      .validate()) {
                                    debugPrint(User.CountryNameValue);
                                    _investmentBloc.add(
                                      CdgMasternodeOrderEvent(
                                        deviceId:
                                        widget.deviceId,
                                        numberOfNode:
                                        widget.numberOfNode,
                                        ibanId: widget.ibanId,
                                        country: User
                                            .CountryNameValue ?? "",
                                        address: _addressController
                                            .text,
                                        city:
                                        _cityController.text,
                                        state:
                                        _stateController.text,
                                        zipCode:
                                        _zipController.text,
                                        surnameOrCompany:
                                        _surnameOrCompanyController
                                            .text,
                                        phone:
                                        _phoneNumberController
                                            .text,
                                      ),
                                    );
                                  }
                                }
                                    : null,
                                buttonText: t.confirm,
                              ),
                            ],
                          ),
                        ),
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

  Padding _appBarSection(BuildContext context, AppLocalizations t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30, top: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          DefaultBackButtonWidget(
            onTap: () => Navigator.pop(context),
          ),
          DynText(
            t.addressDetails,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 20),
        ],
      ),
    );
  }
}


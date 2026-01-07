import 'package:gptbanqbusiness/widgets/custom_loading/cutom_progress_bar.dart';
import 'package:gptbanqbusiness/utils/validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Config/bloc/app_bloc.dart';
import '../../../Config/bloc/app_respotary.dart';
import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';
import '../../utils/custom_style.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../utils/input_fields/custom_pincode_input_field_widget.dart';
import '../../widgets/buttons/default_back_button_widget.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/toast/custom_toast.dart';
import 'bloc/profile_bloc.dart';

class ChangePasswordOtpScreen extends StatefulWidget {
  const ChangePasswordOtpScreen({
    super.key,
    required this.message,
    required this.requestId,
  });

  final String message;
  final String requestId;

  @override
  State<ChangePasswordOtpScreen> createState() =>
      _ChangePasswordOtpScreenState();
}

class _ChangePasswordOtpScreenState extends State<ChangePasswordOtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _pinControl = TextEditingController();

  bool completed = false;
  final ProfileBloc _profileBloc = ProfileBloc();

  AppRespo appRepo = AppRespo();
  final AppBloc _appBloc = AppBloc();

  @override
  void initState() {
    appRepo.getUserStatus();
    _appBloc.add(UserstatusEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return BlocListener<ProfileBloc, ProfileState>(
      bloc: _profileBloc,
      listener: (context, state) {
        if (state.statusModel?.status == 0) {
          CustomToast.showError(
            context,
            t.sorryTitle, // localized
            state.statusModel!.message!,
          );
        } else if (state.statusModel?.status == 1) {
          CustomToast.showSuccess(
            context,
            t.thankYouTitle, // localized
            state.statusModel!.message!,
          );

          Navigator.pushNamedAndRemoveUntil(
            context,
            'profileScreen',
            (route) => false,
          );
        }
      },
      child: Scaffold(
        backgroundColor: CustomColor.scaffoldBg,
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          child: BlocBuilder<ProfileBloc, ProfileState>(
            bloc: _profileBloc,
            builder: (context, state) {
              return ProgressHUD(
                inAsyncCall: state.isloading,
                child: Container(
                  width: double.maxFinite,
                  height: double.maxFinite,
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 30),
                  child: Column(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                DefaultBackButtonWidget(
                                  onTap: () => Navigator.pop(context),
                                ),
                                Container(),
                              ],
                            ),
                            const SizedBox(height: 50),
                            // Title
                            Container(
                              alignment: Alignment.center,
                              child: DynText(
                                t.loginVerifyTitle, // "What's the code?"
                                style: CustomStyle.loginVerifyTitleTextStyle,
                              ),
                            ),
                            const SizedBox(height: 32),

                            // Pin form
                            Form(
                              key: _formKey,
                              child: CustomPinCodeInputFieldWidget(
                                appContext: context,
                                controller: _pinControl,
                                onCompleted: (value) {
                                  setState(() => completed = true);
                                },
                                validator: (value) {
                                  return Validator.validateValues(
                                    value: value!,
                                    context: context,
                                  );
                                },
                              ),
                            ),

                            // Server-provided message (keep dynamic)
                            Container(
                              alignment: Alignment.center,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 30),
                              child: DynText(
                                widget.message,
                                textAlign: TextAlign.center,
                                style: CustomStyle.setPinSubTitleTextStyle,
                              ),
                            ),
                            const SizedBox(height: 72),
                          ],
                        ),
                      ),

                      // Verify button
                      PrimaryButtonWidget(
                        onPressed: completed
                            ? () {
                                if (_formKey.currentState!.validate()) {
                                  _profileBloc.add(
                                    ChangePasswordOtpEvent(
                                      requestId: widget.requestId,
                                      otp: _pinControl.text,
                                    ),
                                  );
                                }
                              }
                            : null,
                        buttonText: t.verifyButton,
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ✅ add this import (if not already in this file)

import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/widgets/buttons/default_back_button_widget.dart';
import 'package:gptbanqbusiness/widgets/buttons/primary_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';
import '../../utils/input_fields/custom_pincode_input_field_widget.dart';
import '../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../widgets/toast/custom_toast.dart';
import '../dashboard/bloc/dashboard_bloc.dart';

class CardChangePinScreen extends StatefulWidget {
  const CardChangePinScreen({super.key});

  @override
  State<CardChangePinScreen> createState() => _CardChangePinScreenState();
}

class _CardChangePinScreenState extends State<CardChangePinScreen> {
  final _cardChangePinFormKey = GlobalKey<FormState>();
  final DashboardBloc _bloc = DashboardBloc();

  final TextEditingController _newPinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cardChangePinFormKey.currentState?.validate();
  }

  @override
  void dispose() {
    _newPinController.dispose();
    _confirmPinController.dispose();
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      resizeToAvoidBottomInset: false,
      body: BlocListener<DashboardBloc, DashboardState>(
        bloc: _bloc,
        listener: (context, state) {
          if (state.statusModel?.status == 1) {
            CustomToast.showSuccess(
              context,
              t.successTitle, // ✅ localized
              state.statusModel!.message!,
            );
            Navigator.pushNamedAndRemoveUntil(
              context,
              'cardSettingsScreen',
                  (route) => false,
            );
          } else if (state.statusModel?.status == 0) {
            CustomToast.showError(
              context,
              t.sorryTitle, // ✅ localized
              state.statusModel!.message!,
            );
            Navigator.pop(context);
          }
        },
        child: BlocBuilder<DashboardBloc, DashboardState>(
          bloc: _bloc,
          builder: (context, state) {
            return ProgressHUD(
              inAsyncCall: state.isloading,
              child: SafeArea(
                child: Container(
                  width: double.maxFinite,
                  height: double.maxFinite,
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 20),
                  child: ListView(
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          DefaultBackButtonWidget(
                            onTap: () => Navigator.pushNamedAndRemoveUntil(
                              context,
                              'cardSettingsScreen',
                                  (route) => false,
                            ),
                          ),
                          DynText(
                            t.changePinTitle, // ✅ localized
                            style: GoogleFonts.inter(
                              color: CustomColor.black,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 20),
                        ],
                      ),

                      const SizedBox(height: 22),

                      // Form
                      Form(
                        key: _cardChangePinFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DynText(
                              t.newPinLabel, // ✅ localized
                              style: GoogleFonts.inter(
                                color: CustomColor.black,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            CustomPinCodeInputFieldWidget(
                              appContext: context,
                              controller: _newPinController,
                              autoFocus: true,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return t.pinEmptyError; // ✅ localized
                                }
                                if (!RegExp(r'^\d{4}$').hasMatch(value)) {
                                  return t.pinInvalidError; // ✅ localized
                                }
                                return null;
                              },
                              onCompleted: (_) {
                                FocusScope.of(context).nextFocus();
                              },
                            ),

                            const SizedBox(height: 16),

                            // Confirm PIN
                            DynText(
                              t.confirmPinLabel, // ✅ localized
                              style: GoogleFonts.inter(
                                color: CustomColor.black,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            CustomPinCodeInputFieldWidget(
                              appContext: context,
                              controller: _confirmPinController,
                              autoFocus: false,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return t.pinReenterError; // ✅ localized
                                }
                                if (!RegExp(r'^\d{4}$').hasMatch(value)) {
                                  return t.pinInvalidError; // ✅ localized
                                }
                                if (value != _newPinController.text) {
                                  return t.pinMismatchError; // ✅ localized
                                }
                                return null;
                              },
                              onCompleted: (_) {
                                FocusScope.of(context).unfocus();
                              },
                            ),

                            const SizedBox(height: 30),

                            // Submit
                            PrimaryButtonWidget(
                              onPressed: () {
                                FocusScope.of(context).unfocus();
                                if (_cardChangePinFormKey.currentState!
                                    .validate()) {
                                  _bloc.add(
                                    CardChangePinEvent(
                                      pin: _newPinController.text,
                                    ),
                                  );
                                }
                              },
                              buttonText: t.submitButton, // ✅ localized
                            ),
                          ],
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

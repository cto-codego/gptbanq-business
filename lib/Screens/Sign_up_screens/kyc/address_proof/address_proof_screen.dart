import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';

import '../../../../translation/dyn_text.dart';
import '../../../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../utils/assets.dart';
import '../../../../utils/input_fields/custom_color.dart';
import '../../../../utils/user_data_manager.dart';
import '../../../../widgets/buttons/default_back_button_widget.dart';
import '../../../../widgets/buttons/primary_button_widget.dart';
import '../../../../widgets/custom_image_widget.dart';
import '../../../../widgets/toast/custom_toast.dart';
import '../../bloc/signup_bloc.dart';

class AddressProofScreen extends StatefulWidget {
  const AddressProofScreen({super.key});

  @override
  State<AddressProofScreen> createState() => _AddressProofScreenState();
}

class _AddressProofScreenState extends State<AddressProofScreen> {
  final SignupBloc _kycAddressVerifyBloc = SignupBloc();

  bool _isLoading = false;
  bool _isButtonEnabled = false;
  bool _isFileUploaded = false;

  String? _selectionMessage;
  Color _selectionMessageColor = Colors.red;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return BlocListener(
      bloc: _kycAddressVerifyBloc,
      listener: (context, SignupState state) {
        if (state.kycAddressVerifyModel?.status == 1) {
          Navigator.pushNamedAndRemoveUntil(
              context, 'kycStartScreen', (route) => false);
        } else if (state.kycAddressVerifyModel?.status == 0) {
          CustomToast.showError(
            context,
            t.commonSorry,                          // "Sorry!"
            state.kycAddressVerifyModel!.message!,
          );
        }
      },
      child: Scaffold(
        backgroundColor: CustomColor.scaffoldBg,
        resizeToAvoidBottomInset: true,
        body: BlocBuilder(
          bloc: _kycAddressVerifyBloc,
          builder: (context, SignupState state) {
            return Stack(
              children: [
                SafeArea(
                  child: ProgressHUD(
                    inAsyncCall: state.isloading,
                    child: Container(
                      width: double.maxFinite,
                      height: double.maxFinite,
                      padding:
                      const EdgeInsets.only(left: 16, right: 16, top: 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              DefaultBackButtonWidget(onTap: () {
                                Navigator.pushNamedAndRemoveUntil(
                                    context, 'kycStartScreen', (route) => false);
                              }),
                              Container()
                            ],
                          ),
                          const SizedBox(height: 30),
                          DynText(
                            t.addressProofTitle,
                            style: GoogleFonts.inter(
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                              color: CustomColor.black,
                            ),
                          ),
                          DynText(
                            t.addressProofSubTitle1,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: CustomColor.subtitleTextColor,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Expanded(
                            child: ListView(
                              shrinkWrap: true,
                              children: [
                                const SizedBox(height: 40),
                                _uploadProofIdentity(context, t),
                                if (_selectionMessage != null) ...[
                                  const SizedBox(height: 10),
                                  DynText(
                                    _selectionMessage!,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: _selectionMessageColor,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 20),
                                DynText(
                                  t.proofOfAddressHeader, // "Proof of Address"
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    color: CustomColor.black,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                DynText(
                                  "${t.uploadAddressProofSubTitle}\n\n${t.notePdfOnly}",
                                  maxLines: 8,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: CustomColor.subtitleTextColor,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                const SizedBox(height: 30),
                              ],
                            ),
                          ),
                          PrimaryButtonWidget(
                            onPressed: _isButtonEnabled
                                ? () {
                              _kycAddressVerifyBloc
                                  .add(KycAddressVerifyEvent());
                            }
                                : null,
                            buttonText: t.commonContinue, // localized "Continue"
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_isLoading)
                  Container(
                    color: Colors.black45,
                    child: Center(
                      child: DynText(
                        t.commonProcessing, // "Processing..."
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: CustomColor.subtitleTextColor,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _uploadProofIdentity(BuildContext context, AppLocalizations t) {
    return InkWell(
      onTap: () => _uploadPicture(context, t),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(color: CustomColor.black.withValues(alpha:0.4)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CustomImageWidget(
                      imagePath: StaticAssets.addressProof,
                      imageType: "svg",
                      height: 24,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: DynText(
                        t.uploadAddressProofCta, // "Upload Address Proof (PDF only)"
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          color: CustomColor.black,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_isLoading)
                const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (_isFileUploaded && _isButtonEnabled)
                const Icon(Icons.check_circle, color: Colors.green, size: 20)
              else if (_selectionMessage != null && !_isButtonEnabled)
                  const Icon(Icons.error_outline, color: Colors.red, size: 22)
                else
                  Icon(Icons.upload_file, color: CustomColor.black, size: 30),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _uploadPicture(BuildContext context, AppLocalizations t) async {
    setState(() {
      _isLoading = true;
      _isFileUploaded = false;
      _selectionMessage = null;
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final fileExtension = file.path.split('.').last.toLowerCase();

        if (fileExtension == 'pdf') {
          UserDataManager().addressImageSave(file.path);
          setState(() {
            _isButtonEnabled = true;
            _isFileUploaded = true;
            _selectionMessage = t.pdfSelected; // "PDF selected."
            _selectionMessageColor = Colors.green;
          });
        } else {
          _showInvalidSelectionMessage(context, t);
          setState(() {
            _isButtonEnabled = false;
            _isFileUploaded = false;
            _selectionMessage = t.pdfOnlyError;
            _selectionMessageColor = Colors.red;
          });
        }
      } else {
        setState(() {
          _isButtonEnabled = false;
          _isFileUploaded = false;
          _selectionMessage = null;
        });
      }
    } catch (e) {
      setState(() {
        _isButtonEnabled = false;
        _isFileUploaded = false;
        _selectionMessage = t.filePickFailed;
        _selectionMessageColor = Colors.red;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showInvalidSelectionMessage(BuildContext context, AppLocalizations t) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: DynText(t.pdfOnlySnack),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

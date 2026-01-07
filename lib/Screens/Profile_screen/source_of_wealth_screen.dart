import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:syncfusion_flutter_signaturepad/signaturepad.dart';
import '../../translation/dyn_text.dart';
import '../../utils/custom_style.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../widgets/buttons/default_back_button_widget.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../widgets/input_fields/defult_input_field_with_title_widget.dart';
import '../../widgets/selectsourcefund.dart';
import '../../widgets/text_uploadimages.dart';
import '../../widgets/toast/custom_toast.dart';
import '../Sign_up_screens/bloc/signup_bloc.dart';

// ✅ localization only
import '../../l10n/app_localizations.dart';

class SourceOfWealthScreen extends StatefulWidget {
  const SourceOfWealthScreen({super.key});

  @override
  State<SourceOfWealthScreen> createState() => _SourceOfWealthScreenState();
}

class _SourceOfWealthScreenState extends State<SourceOfWealthScreen> {
  final _formKey = GlobalKey<FormState>();
  final GlobalKey<SfSignaturePadState> _signatureKey = GlobalKey();

  final _picker = ImagePicker();
  final _occupation = TextEditingController();
  final _fund = TextEditingController();
  final _imageCtrl = TextEditingController();

  final SignupBloc _signupBloc = SignupBloc();

  String _signatureB64 = '';
  String _signLabel = '';
  XFile? _image;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _signupBloc.add(SourcefundEvent());
    _requestPermission();
  }

  Future<void> _requestPermission() async {
    final photos = await Permission.photos.request();
    if (!photos.isGranted) {
      await Permission.storage.request();
    }
  }

  bool get _canSubmit =>
      !_submitting &&
          _occupation.text.trim().isNotEmpty &&
          _fund.text.trim().isNotEmpty &&
          _image != null &&
          _signatureB64.isNotEmpty;

  void _recheck() => setState(() {});

  Future<void> _openSignatureDialog(AppLocalizations t) async {
    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: DynText(t.signHere, textAlign: TextAlign.center),
          content: SizedBox(
            width: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SfSignaturePad(
                    key: _signatureKey,
                    backgroundColor: Colors.white,
                    strokeColor: Colors.black,
                    minimumStrokeWidth: 1.0,
                    maximumStrokeWidth: 4.0,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _signatureKey.currentState?.clear();
              },
              child: DynText(t.resetButton),
            ),
            ElevatedButton(
              onPressed: () async {
                final img =
                await _signatureKey.currentState?.toImage(pixelRatio: 3.0);
                if (img == null) return;
                final bytes =
                await img.toByteData(format: ui.ImageByteFormat.png);
                if (bytes == null) return;
                _signatureB64 = base64Encode(bytes.buffer.asUint8List());
                Navigator.pop(ctx);
              },
              child: DynText(t.submitButton),
            ),
          ],
        );
      },
    );

    if (_signatureB64.isNotEmpty) {
      setState(() {
        _signLabel = t.signatureAdded;
      });
      _recheck();
    }
  }

  Future<void> _pickImage() async {
    final img = await _picker.pickImage(source: ImageSource.gallery);
    if (img != null) {
      setState(() {
        _image = img;
        _imageCtrl.text = img.name;
      });
      _recheck();
    }
  }

  void _submit() {
    if (!_canSubmit) return;
    if (!_formKey.currentState!.validate()) return;

    _submitting = true;
    setState(() {});

    _signupBloc.add(
      UpdatesourceEvent(
        occupation: _occupation.text.trim(),
        photo: _image!.path,
        source: _fund.text.trim(),
        signature: _signatureB64,
      ),
    );
  }

  @override
  void dispose() {
    _occupation.dispose();
    _fund.dispose();
    _imageCtrl.dispose();
    _signupBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    _signLabel = _signLabel.isEmpty ? t.tapToAddSignature : _signLabel;

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: BlocListener<SignupBloc, SignupState>(
          bloc: _signupBloc,
          listener: (context, state) {
            if (state.statusModel?.status == 1) {
              CustomToast.showSuccess(
                  context, t.thankYouTitle, state.statusModel!.message!);
              Navigator.pushNamedAndRemoveUntil(
                  context, 'profileScreen', (route) => false);
            } else if (state.statusModel?.status == 0) {
              CustomToast.showError(
                  context, t.sorryTitle, state.statusModel!.message!);
              _submitting = false;
              _recheck();
            }
          },
          child: BlocBuilder<SignupBloc, SignupState>(
            bloc: _signupBloc,
            builder: (context, state) {
              return Container(
                padding: const EdgeInsets.only(left: 16, right: 16, top: 40),
                child: ProgressHUD(
                  inAsyncCall: state.isloading,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DefaultBackButtonWidget(
                          onTap: () => Navigator.pop(context)),
                      const SizedBox(height: 15),
                      DynText(t.sourceOfWealthTitle,
                          style: CustomStyle.loginTitleStyle),
                      const SizedBox(height: 22),
                      Expanded(
                        child: Form(
                          key: _formKey,
                          child: ListView(
                            children: [
                              DefaultInputFieldWithTitleWidget(
                                controller: _occupation,
                                title: t.occupationTitle,
                                hint: t.occupationHint,
                                keyboardType: TextInputType.name,
                                isEmail: false,
                                isPassword: false,
                                onChanged: (_) => _recheck(),
                              ),
                              inputselectsource(
                                controller: _fund,
                                hint: t.sourceOfFunds,
                                label: t.sourceOfFunds,
                                listItems:
                                state.sourceFund!.soruceFund!,
                                selectString: t.sourceOfFunds,
                              ),
                              Inputuploadimage(
                                controller: _imageCtrl,
                                hint: t.uploadImage,
                                label: t.proofOfIncome,
                                isEmail: false,
                                ispassword: false,
                                ontap: _pickImage,
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () => _openSignatureDialog(t),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    DynText(
                                      t.tapToAddSignature,
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Container(
                                      height: 100,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: Colors.white,
                                      ),
                                      child: DynText(
                                        _signLabel,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              PrimaryButtonWidget(
                                onPressed: _canSubmit ? _submit : null,
                                buttonText: _submitting
                                    ? t.submitting
                                    : t.continueButton,
                              ),
                            ],
                          ),
                        ),
                      ),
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

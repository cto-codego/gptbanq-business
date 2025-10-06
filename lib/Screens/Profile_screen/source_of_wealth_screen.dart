import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:syncfusion_flutter_signaturepad/signaturepad.dart';

import '../../cutom_weidget/cutom_progress_bar.dart';
import '../../cutom_weidget/selectsourcefund.dart';
import '../../cutom_weidget/text_uploadimages.dart';
import '../../utils/custom_style.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../widgets/buttons/default_back_button_widget.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/input_fields/defult_input_field_with_title_widget.dart';
import '../../widgets/toast/custom_toast.dart';
import '../Sign_up_screens/bloc/signup_bloc.dart';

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
  String _signLabel = 'Tap to add signature';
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
    // On Android, photos may be denied. Try storage as fallback.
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

  void _recheck() => setState(() {}); // recompute enabled state

  Future<void> _openSignatureDialog() async {
    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Sign Here', textAlign: TextAlign.center),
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
              child: const Text('Reset'),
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
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );

    if (_signatureB64.isNotEmpty) {
      setState(() {
        _signLabel = 'Thanks for adding your signature';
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
    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: BlocListener<SignupBloc, SignupState>(
          bloc: _signupBloc,
          listener: (context, state) {
            if (state.statusModel?.status == 1) {
              CustomToast.showSuccess(
                  context, "Thank You!", state.statusModel!.message!);
              Navigator.pushNamedAndRemoveUntil(
                  context, 'profileScreen', (route) => false);
            } else if (state.statusModel?.status == 0) {
              CustomToast.showError(
                  context, "Sorry!", state.statusModel!.message!);
              _submitting = false;
              _recheck();
            }
          },
          child: BlocBuilder<SignupBloc, SignupState>(
            bloc: _signupBloc,
            builder: (context, state) {
              final funds = state.sourceFund?.soruceFund ?? const <String>[];

              return Container(
                width: double.infinity,
                height: double.infinity,
                padding: const EdgeInsets.only(left: 16, right: 16, top: 40),
                child: ProgressHUD(
                  inAsyncCall: state.isloading,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            DefaultBackButtonWidget(
                                onTap: () => Navigator.pop(context)),
                            const SizedBox(width: 20),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text("Source Of Wealth Declaration",
                          style: CustomStyle.loginTitleStyle),
                      const SizedBox(height: 22),

                      // Form inside Expanded. ListView provides scrolling. No overflow.
                      Expanded(
                        child: Form(
                          key: _formKey,
                          child: ListView(
                            padding: EdgeInsets.zero,
                            children: [
                              DefaultInputFieldWithTitleWidget(
                                controller: _occupation,
                                title: 'Your occupations ?',
                                hint: 'Write your occupations',
                                isEmail: false,
                                keyboardType: TextInputType.name,
                                autofocus: true,
                                isPassword: false,
                                onChanged: (_) => _recheck(),
                              ),
                              inputselectsource(
                                controller: _fund,
                                hint: 'Source of funds',
                                label: 'Source of funds',
                                listItems: state.sourceFund!.soruceFund!,
                                selectString: 'Source of funds',
                                // if your widget exposes onChanged, wire it to _recheck
                              ),
                              Inputuploadimage(
                                controller: _imageCtrl,
                                hint: 'Upload image',
                                isEmail: false,
                                ispassword: false,
                                label: 'Proof of income',
                                ontap: _pickImage,
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: _openSignatureDialog,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Tap to add Signature",
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        color: CustomColor
                                            .inputFieldTitleTextColor,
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
                                      padding: const EdgeInsets.all(8),
                                      child: Container(
                                        width: double.infinity,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          color: CustomColor.black
                                              .withOpacity(0.1),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 8),
                                        child: Text(
                                          _signLabel,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.inter(
                                            color: CustomColor.black,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              PrimaryButtonWidget(
                                onPressed: _canSubmit ? _submit : null,
                                buttonText:
                                    _submitting ? 'Submitting...' : 'Continue',
                              ),
                              const SizedBox(height: 16),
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

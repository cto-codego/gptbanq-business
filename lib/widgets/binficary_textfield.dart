import 'package:gptbanqbusiness/utils/validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Config/locale_cubit.dart';
import '../translation/dynamic_translator.dart';
import '../translation/dyn_text.dart';

class Binificarytextinput extends StatefulWidget {
  final TextEditingController controller;
  final String label, hint;

  bool? isconirmpassword = false;
  String? password = '';
  bool isEmail, ispassword;
  bool? ishide = false;

  Binificarytextinput({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.isEmail,
    required this.ispassword,
    this.isconirmpassword,
    this.ishide,
    this.password,
  });

  @override
  State<Binificarytextinput> createState() => _BinificarytextinputState();
}

class _BinificarytextinputState extends State<Binificarytextinput> {
  FocusNode myFocusNode = FocusNode();
  bool bordershoww = false;

  // --- dynamic text ---
  String _labelTr = '';
  String _hintTr = '';
  String? _lastLocaleTag;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    myFocusNode.addListener(() {
      setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final localeTag = context.watch<LocaleCubit>().state.toLanguageTag();
    if (_lastLocaleTag != localeTag) {
      _lastLocaleTag = localeTag;
      _loadTexts(localeTag);
    }
  }

  Future<void> _loadTexts(String localeTag) async {
    if (_loading) return;
    _loading = true;

    try {
      final translator = context.read<DynamicTranslator>();

      await translator.predownloadTargetModel(localeTag);

      final out = await Future.wait<String>([
        translator.translateTo(
          widget.label,
          localeTag,
          detectSource: false,
          sourceBcp47: 'en',
        ),
        translator.translateTo(
          widget.hint,
          localeTag,
          detectSource: false,
          sourceBcp47: 'en',
        ),
      ]);

      if (!mounted) return;
      setState(() {
        _labelTr = out[0];
        _hintTr = out[1];
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _labelTr = widget.label;
        _hintTr = widget.hint;
      });
    } finally {
      _loading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = _labelTr.isNotEmpty ? _labelTr : widget.label;
    final hint = _hintTr.isNotEmpty ? _hintTr : widget.hint;

    // ignore: avoid_unnecessary_containers
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DynText(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              color: myFocusNode.hasFocus || bordershoww
                  ? const Color(0xff10245C)
                  : const Color(0xffC4C4C4),
              fontWeight: FontWeight.w500,
            ),
          ),
          // ignore: avoid_unnecessary_containers
          Container(
            child: TextFormField(
              controller: widget.controller,
              focusNode: myFocusNode,
              obscureText: widget.ishide ?? false,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: widget.isEmail
                  ? null
                  : (value) {
                return Validator.validateValues(
                  context: context,
                  value: value,
                  isEmail: widget.isEmail,
                  isChangePassword: widget.ispassword,
                  isConfirmPassword: widget.isconirmpassword ?? false,
                  password: widget.password ?? '',
                );
              },
              onChanged: (v) {
                setState(() {
                  v == '' ? bordershoww = false : bordershoww = true;
                });
              },
              style: GoogleFonts.inter(
                fontSize: 12,
                height: 2,
                fontWeight: FontWeight.w500,
                color: const Color(0xff10245C),
              ),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                hintText: hint,
                hintStyle: GoogleFonts.inter(
                  fontSize: 12,
                  height: 2,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xffC4C4C4),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: bordershoww
                        ? const Color(0xff10245C)
                        : const Color(0xffC4C4C4),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(11),
                ),
                errorBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Colors.red,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(11),
                ),
                errorMaxLines: 2,
                focusedErrorBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Colors.red,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(11),
                ),
                errorStyle: GoogleFonts.inter(fontSize: 10, color: Colors.red),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color(0xff10245C),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(11),
                ),
                border: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color(0xff10245C),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(11),
                ),
                disabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color(0xff10245C),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(11),
                ),
                enabled: true,
              ),
            ),
          ),
          const SizedBox(height: 15),
        ],
      ),
    );
  }
}

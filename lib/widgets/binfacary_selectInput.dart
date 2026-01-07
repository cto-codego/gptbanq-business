import 'package:gptbanqbusiness/utils/validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Config/locale_cubit.dart';
import '../translation/dynamic_translator.dart';
import '../translation/dyn_text.dart';

class BinificarySelectinput extends StatefulWidget {
  final TextEditingController controller;
  final String label, hint, selectString;
  final List listitems;

  const BinificarySelectinput({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.listitems,
    required this.selectString,
  });

  @override
  State<BinificarySelectinput> createState() => _BinificarySelectinputState();
}

class _BinificarySelectinputState extends State<BinificarySelectinput> {
  FocusNode myFocusNode = FocusNode();
  bool bordershoww = false;

  // --- dynamic text ---
  String _labelTr = '';
  String _hintTr = '';
  String _selectTr = '';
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
        translator.translateTo(
          widget.selectString,
          localeTag,
          detectSource: false,
          sourceBcp47: 'en',
        ),
      ]);

      if (!mounted) return;
      setState(() {
        _labelTr = out[0];
        _hintTr = out[1];
        _selectTr = out[2];
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _labelTr = widget.label;
        _hintTr = widget.hint;
        _selectTr = widget.selectString;
      });
    } finally {
      _loading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = _labelTr.isNotEmpty ? _labelTr : widget.label;
    final hint = _hintTr.isNotEmpty ? _hintTr : widget.hint;
    final selectTitle = _selectTr.isNotEmpty ? _selectTr : widget.selectString;

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DynText(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: myFocusNode.hasFocus || bordershoww
                ? const Color(0xff10245C)
                : const Color(0xffC4C4C4),
            fontWeight: FontWeight.w500,
          ),
        ),
        TextFormField(
          controller: widget.controller,
          focusNode: myFocusNode,
          readOnly: true,
          onTap: () {
            showModalBottomSheet(
              useSafeArea: true,
              context: context,
              isDismissible: true,
              enableDrag: true,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              barrierColor: Colors.black.withValues(alpha:0.7),
              useRootNavigator: true,
              builder: (context) {
                return StatefulBuilder(
                  builder: (buildContext, StateSetter setStater) {
                    return Container(
                      height: MediaQuery.of(context).size.height / 2,
                      padding: EdgeInsets.only(
                        top: 10,
                        right: 10,
                        left: 10,
                        bottom: MediaQuery.of(context).viewInsets.bottom,
                      ),
                      margin: const EdgeInsets.only(
                        right: 10,
                        left: 10,
                        bottom: 0,
                      ),
                      decoration: const BoxDecoration(
                        color: Color(0xffC4C4C4),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(11),
                          topRight: Radius.circular(11),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Container(
                            alignment: Alignment.center,
                            child: Container(
                              width: 130,
                              color: const Color(0xff10245C),
                              height: 2,
                            ),
                          ),
                          const SizedBox(height: 20),
                          DynText(
                            selectTitle,
                            style: GoogleFonts.inter(
                              color: const Color(0xff10245C),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Expanded(
                            child: ListView.builder(
                              itemCount: widget.listitems.length,
                              itemBuilder:
                                  (BuildContext context, int index) {
                                return InkWell(
                                  onTap: () {
                                    Navigator.pop(context);
                                    widget.controller.text =
                                    widget.listitems[index];
                                    bordershoww = true;
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 20,
                                    ),
                                    decoration: const BoxDecoration(
                                      border: Border(
                                        bottom: BorderSide(
                                          color: Colors.white,
                                          width: 1,
                                        ),
                                      ),
                                    ),
                                    child: DynText(
                                      widget.listitems[index],
                                      style: GoogleFonts.inter(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
          maxLines: 2,
          minLines: 1,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (value) {
            return Validator.validateValues(
              context: context,
              value: value,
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
            errorMaxLines: 1,
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: Colors.red,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            errorStyle: GoogleFonts.inter(fontSize: 12, color: Colors.red),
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
        const SizedBox(height: 15),
      ],
    );
  }
}

import 'package:gptbanqbusiness/keys//User.dart';
import 'package:gptbanqbusiness/utils/validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../Config/locale_cubit.dart';
import '../translation/dynamic_translator.dart';
import '../translation/dyn_text.dart';

class Selectplaninput extends StatefulWidget {
  final TextEditingController controller;

  /// Base (English) label text
  final String label;

  /// Base (English) hint text
  final String hint;

  /// Base (English) sheet title
  final String selectString;

  /// callback when changed (optional)
  final VoidCallback? changed;

  /// items must have: planName, uniqueId
  final List listitems;

  const Selectplaninput({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.listitems,
    required this.selectString,
    this.changed,
  });

  @override
  State<Selectplaninput> createState() => _SelectplaninputState();
}

class _SelectplaninputState extends State<Selectplaninput> {
  final FocusNode myFocusNode = FocusNode();
  bool bordershoww = false;

  // --- dynamic translations ---
  String _labelTr = '';
  String _hintTr = '';
  String _selectTitleTr = '';
  String _searchHintTr = '';
  String? _lastLocaleTag;
  bool _loadingTr = false;

  // search
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    bordershoww = widget.controller.text.isNotEmpty;
    myFocusNode.addListener(() => setState(() {}));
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
    if (_loadingTr) return;
    _loadingTr = true;

    try {
      final translator = context.read<DynamicTranslator>();
      await translator.predownloadTargetModel(localeTag);

      final labelOut = await translator.translateTo(
        widget.label,
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );
      final hintOut = await translator.translateTo(
        widget.hint,
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );
      final titleOut = await translator.translateTo(
        widget.selectString,
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );
      final searchOut = await translator.translateTo(
        'Search',
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );

      if (!mounted) return;
      setState(() {
        _labelTr = labelOut;
        _hintTr = hintOut;
        _selectTitleTr = titleOut;
        _searchHintTr = searchOut;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _labelTr = widget.label;
        _hintTr = widget.hint;
        _selectTitleTr = widget.selectString;
        _searchHintTr = 'Search';
      });
    } finally {
      _loadingTr = false;
    }
  }

  @override
  void dispose() {
    myFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = _labelTr.isNotEmpty ? _labelTr : widget.label;
    final hint = _hintTr.isNotEmpty ? _hintTr : widget.hint;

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
        const SizedBox(height: 10),
        TextFormField(
          controller: widget.controller,
          focusNode: myFocusNode,
          readOnly: true,
          onTap: () => _openSheet(context),
          maxLines: 2,
          minLines: 1,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (value) => Validator.validateValues(
            context: context,
            value: value,
          ),
          onChanged: (v) {
            setState(() => bordershoww = v.isNotEmpty);
          },
          style: GoogleFonts.inter(
            fontSize: 12,
            height: 2,
            fontWeight: FontWeight.w500,
            color: const Color(0xff10245C),
          ),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.all(20),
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
              borderSide: const BorderSide(color: Colors.red, width: 1),
              borderRadius: BorderRadius.circular(11),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.red, width: 1),
              borderRadius: BorderRadius.circular(11),
            ),
            errorMaxLines: 1,
            errorStyle: GoogleFonts.inter(fontSize: 12, color: Colors.red),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Color(0xff10245C), width: 1),
              borderRadius: BorderRadius.circular(11),
            ),
            border: OutlineInputBorder(
              borderSide: const BorderSide(color: Color(0xff10245C), width: 1),
              borderRadius: BorderRadius.circular(11),
            ),
            disabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Color(0xff10245C), width: 1),
              borderRadius: BorderRadius.circular(11),
            ),
            enabled: true,
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  void _openSheet(BuildContext context) {
    _searchQuery = '';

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
            final title = _selectTitleTr.isNotEmpty
                ? _selectTitleTr
                : widget.selectString;
            final searchHint =
                _searchHintTr.isNotEmpty ? _searchHintTr : 'Search';

            final filtered = _filterPlans(widget.listitems, _searchQuery);

            return Container(
              height: MediaQuery.of(context).size.height / 2,
              padding: EdgeInsets.only(
                top: 10,
                right: 10,
                left: 10,
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              margin: const EdgeInsets.only(right: 10, left: 10, bottom: 0),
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
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      width: 130,
                      height: 2,
                      color: const Color(0xff10245C),
                    ),
                  ),
                  const SizedBox(height: 16),

                  DynText(
                    title,
                    style: GoogleFonts.inter(
                      color: const Color(0xff10245C),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ✅ Search (keeps UI same vibe)
                  TextField(
                    onChanged: (v) {
                      setStater(() => _searchQuery = v.toLowerCase());
                    },
                    decoration: InputDecoration(
                      hintText: searchHint,
                      filled: true,
                      fillColor: Colors.white.withValues(alpha:0.35),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xff10245C),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Expanded(
                    child: ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (BuildContext context, int index) {
                        final item = filtered[index];

                        final planName = (item?.planName ?? '').toString();
                        final uniqueId = item?.uniqueId;

                        return InkWell(
                          onTap: () {
                            Navigator.pop(context);

                            widget.controller.text = planName;
                            widget.changed?.call();

                            User.planuniquid = uniqueId;
                            setState(() => bordershoww = true);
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
                              planName,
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
  }

  List _filterPlans(List items, String q) {
    if (q.isEmpty) return items;
    return items.where((e) {
      final name = (e?.planName ?? '').toString().toLowerCase();
      return name.contains(q);
    }).toList();
  }
}

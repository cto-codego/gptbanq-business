import 'package:gptbanqbusiness/keys//User.dart';
import 'package:gptbanqbusiness/utils/validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../Config/locale_cubit.dart';
import '../translation/dynamic_translator.dart';
import '../translation/dyn_text.dart';

class Taxinput extends StatefulWidget {
  final TextEditingController controller;
  final String label, hint, selectString;

  bool? nationality = true;
  final String? variable;
  final ontap;
  final List listitems;

  Taxinput({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.listitems,
    required this.selectString,
    this.nationality,
    this.variable,
    this.ontap,
  });

  @override
  State<Taxinput> createState() => _TaxinputState();
}

class _TaxinputState extends State<Taxinput> {
  final FocusNode myFocusNode = FocusNode();
  bool bordershoww = false;

  // ---- dynamic translation ----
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
          validator: (value) =>
              Validator.validateValues(context: context, value: value),
          onChanged: (v) => setState(() => bordershoww = v.isNotEmpty),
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
            errorMaxLines: 1,
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.red, width: 1),
              borderRadius: BorderRadius.circular(11),
            ),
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
            final title =
            _selectTitleTr.isNotEmpty ? _selectTitleTr : widget.selectString;
            final searchHint =
            _searchHintTr.isNotEmpty ? _searchHintTr : 'Search';

            final filtered = _filter(widget.listitems, _searchQuery);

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
                  Container(
                    alignment: Alignment.center,
                    child: Container(
                      width: 130,
                      color: const Color(0xff10245C),
                      height: 2,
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

                  // ✅ Search
                  TextField(
                    onChanged: (v) => setStater(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: searchHint,
                      hintStyle: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xff10245C).withValues(alpha:0.55),
                      ),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha:0.85),
                      enabledBorder: OutlineInputBorder(
                        borderSide:
                        BorderSide(color: Colors.white.withValues(alpha:0.8)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.white),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      prefixIcon: const Icon(Icons.search,
                          size: 18, color: Color(0xff10245C)),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Expanded(
                    child: ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (BuildContext context, int index) {
                        final item = filtered[index];

                        // expects: itemDescription, countryId
                        final text = (item.itemDescription ?? '').toString();

                        return InkWell(
                          onTap: () {
                            Navigator.pop(context);

                            setState(() {
                              widget.controller.text = text;
                              User.taxCountry = item.countryId;
                              bordershoww = true;
                            });

                            debugPrint(User.taxCountry);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 20),
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom:
                                BorderSide(color: Colors.white, width: 1),
                              ),
                            ),
                            child: DynText(
                              text,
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

  List _filter(List items, String q) {
    final query = q.trim().toLowerCase();
    if (query.isEmpty) return items;
    return items.where((e) {
      final t = (e.itemDescription ?? '').toString().toLowerCase();
      return t.contains(query);
    }).toList();
  }
}

import 'package:gptbanqbusiness/translation/dyn_text.dart';
import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:gptbanqbusiness/Config/locale_cubit.dart';
import '../../utils/user_data_manager.dart';
import 'dynamic_translator.dart';
import 'google_translator.dart';

/// ✅ Small safe flag widget (fallback -> flag icon)
class LanguageFlag extends StatelessWidget {
  final String languageCode;

  const LanguageFlag({
    super.key,
    required this.languageCode,
  });

  @override
  Widget build(BuildContext context) {
    final code = languageCode.trim().toLowerCase();

    if (code.isEmpty) {
      return const Icon(Icons.flag_outlined, size: 20, color: Colors.grey);
    }

    return SizedBox(
      width: 28,
      height: 20,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Builder(
          builder: (context) {
            try {
              return CountryFlag.fromLanguageCode(
                code,
                theme: const ImageTheme(
                  width: 28,
                  height: 20,
                  shape: RoundedRectangle(4),
                ),
              );
            } catch (_) {
              return const Center(
                child: Icon(Icons.flag_outlined, size: 18, color: Colors.grey),
              );
            }
          },
        ),
      ),
    );
  }
}

class LanguagePickerAction extends StatefulWidget {
  const LanguagePickerAction({super.key});

  @override
  State<LanguagePickerAction> createState() => _LanguagePickerActionState();
}

class _LanguagePickerActionState extends State<LanguagePickerAction> {
  String? currentLanguageCode;

  @override
  void initState() {
    super.initState();
    _loadCurrentLanguage();
  }

  Future<void> _loadCurrentLanguage() async {
    String? savedLanguage;
    try {
      savedLanguage = await UserDataManager().getDefaultLanguage();
    } catch (_) {
      savedLanguage = null;
    }

    if (!mounted) return;
    setState(() {
      currentLanguageCode =
      (savedLanguage == null || savedLanguage.trim().isEmpty)
          ? 'en'
          : savedLanguage.trim().toLowerCase();
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentLocale = context.watch<LocaleCubit>().state;

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: InkWell(
        onTap: () => _openLanguagePicker(context),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF6F8FA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE7ECF3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              LanguageFlag(languageCode: currentLocale.languageCode),
              const SizedBox(width: 8),
              Text(
                currentLocale.languageCode.toUpperCase(),
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.arrow_drop_down_rounded,
                size: 20,
                color: Colors.black54,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openLanguagePicker(BuildContext context) async {
    final selectedCode = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LanguagePickerSheet(
        currentCode: currentLanguageCode ?? 'en',
      ),
    );

    if (!mounted) return;
    if (selectedCode == null || selectedCode.trim().isEmpty) return;

    final code = selectedCode.trim().toLowerCase();

    // If already selected, just close.
    if ((currentLanguageCode ?? 'en') == code) return;

    // ✅ Loader while downloading / warming up model
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final translator = context.read<DynamicTranslator>();

      // ✅ 1) Download target model first
      await translator.predownloadTargetModel(code);

      // ✅ 2) Warm up
      await translator.translateTo(
        'OK',
        code,
        detectSource: false,
        sourceBcp47: 'en',
      );

      // ✅ 3) Save language + update locale
      await UserDataManager().defaultLanguageSave(code);

      if (!mounted) return;
      setState(() => currentLanguageCode = code);
      context.read<LocaleCubit>().setLocale(Locale(code));
    } catch (_) {
      // Optional: show toast/snackbar
    } finally {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop(); // close loader
      }
    }
  }
}

class LanguagePickerSheet extends StatefulWidget {
  final String currentCode;

  const LanguagePickerSheet({
    super.key,
    required this.currentCode,
  });

  @override
  State<LanguagePickerSheet> createState() => _LanguagePickerSheetState();
}

class _LanguagePickerSheetState extends State<LanguagePickerSheet> {
  late List<String> _filteredLanguages;
  final TextEditingController _searchController = TextEditingController();

  // ✅ dynamic (translated once per locale, NOT inside list items)
  String _titleTr = 'Choose language';
  String _searchHintTr = 'Search language...';
  String? _lastLocaleTag;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _filteredLanguages = GoogleTranslator.supportedLanguages.keys.toList();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final localeTag = context.watch<LocaleCubit>().state.toLanguageTag();

    if (_lastLocaleTag != localeTag) {
      _lastLocaleTag = localeTag;
      _translateStaticStrings(localeTag);
    }
  }

  Future<void> _translateStaticStrings(String localeTag) async {
    if (_loading) return;
    _loading = true;

    // English -> keep defaults
    if (localeTag.toLowerCase().startsWith('en')) {
      if (!mounted) return;
      setState(() {
        _titleTr = 'Choose language';
        _searchHintTr = 'Search language...';
      });
      _loading = false;
      return;
    }

    try {
      final translator = context.read<DynamicTranslator>();
      await translator.predownloadTargetModel(localeTag);

      final out = await translator.translateListTo(
        const ['Choose language', 'Search language...'],
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );

      if (!mounted) return;
      setState(() {
        _titleTr = out[0];
        _searchHintTr = out[1];
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _titleTr = 'Choose language';
        _searchHintTr = 'Search language...';
      });
    } finally {
      _loading = false;
    }
  }

  void _applySearchFilter(String query) {
    final q = query.trim().toLowerCase();
    setState(() {
      _filteredLanguages = GoogleTranslator.supportedLanguages.keys
          .where((langCode) {
        final code = langCode.toLowerCase();
        final name =
        (GoogleTranslator.supportedLanguages[langCode] ?? langCode)
            .toLowerCase();
        return code.contains(q) || name.contains(q);
      })
          .toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 14,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _titleTr,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                    splashRadius: 20,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                onChanged: _applySearchFilter,
                decoration: InputDecoration(
                  hintText: _searchHintTr,
                  filled: true,
                  fillColor: Colors.grey[200],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: const Icon(Icons.search),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                itemCount: _filteredLanguages.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, index) {
                  final languageCode = _filteredLanguages[index];
                  final languageName =
                      GoogleTranslator.supportedLanguages[languageCode] ??
                          languageCode;

                  final isSelected = languageCode.toLowerCase() ==
                      widget.currentCode.toLowerCase();

                  // ✅ IMPORTANT: Use Text (NOT DynText) inside scrolling list
                  // to avoid layout re-entrancy issues.
                  return ListTile(
                    leading: LanguageFlag(languageCode: languageCode),
                    title: DynText(
                      languageName,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      languageCode.toUpperCase(),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.black54,
                      ),
                    ),
                    tileColor: isSelected ? Colors.blue.shade100 : null,
                    trailing: isSelected
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : null,
                    onTap: () => Navigator.pop(context, languageCode),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

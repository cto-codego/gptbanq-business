import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../Config/locale_cubit.dart';
import 'dynamic_translator.dart';

class DynText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const DynText(
      this.text, {
        super.key,
        this.style,
        this.textAlign,
        this.maxLines,
        this.overflow,
      });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      buildWhen: (p, c) => p != c,
      builder: (context, locale) {
        final target = locale.toLanguageTag();

        final translator = context.read<DynamicTranslator>(); // ✅ singleton

        return FutureBuilder<String>(
          future: translator.translateTo(
            text,
            target,
            detectSource: false, // UI text -> faster + stable
            sourceBcp47: 'en',   // your base language
          ),
          initialData: text,
          builder: (context, snap) {
            return Text(
              snap.data ?? text,
              style: style,
              textAlign: textAlign,
              maxLines: maxLines,
              overflow: overflow,
            );
          },
        );
      },
    );
  }
}

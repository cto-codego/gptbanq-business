import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../Config/locale_cubit.dart';
import 'dynamic_translator.dart';

class DynString extends StatelessWidget {
  final String text;
  final Widget Function(String) builder;

  const DynString({super.key, required this.text, required this.builder});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;
    final translator = context.read<DynamicTranslator>();
    final target = locale.toLanguageTag();

    return FutureBuilder<String>(
      future: translator.translateTo(text, target, detectSource: false, sourceBcp47: 'en'),
      initialData: text,
      builder: (_, snap) => builder(snap.data ?? text),
    );
  }
}

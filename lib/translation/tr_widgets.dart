import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../Config/locale_cubit.dart';
import 'dyn_text.dart';
import 'dynamic_translator.dart';

// Import the dynamic translator

class TrText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final DynamicTranslator dynamicTranslator;

  const TrText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    required this.dynamicTranslator,
  });

  @override
  State<TrText> createState() => _TrTextState();
}

class _TrTextState extends State<TrText> {
  Future<String>? _future;
  String _lastKey = '';

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;
    final target = locale.toLanguageTag(); // ex: "en", "es"

    final k = '$target||${widget.text}';
    if (_future == null || _lastKey != k) {
      _lastKey = k;
      _future = widget.dynamicTranslator.translateTo(widget.text, target);
    }

    return FutureBuilder<String>(
      future: _future,
      initialData: widget.text,
      builder: (_, snap) {
        final out = snap.data ?? widget.text;
        return DynText(
          out,
          style: widget.style,
          textAlign: widget.textAlign,
          maxLines: widget.maxLines,
          overflow: widget.overflow,
        );
      },
    );
  }
}

/// Use this when a widget needs a translated STRING (hintText, buttonText, etc.)

class TrBuilder extends StatefulWidget {
  final String text;
  final Widget Function(BuildContext context, String translated) builder;
  final DynamicTranslator dynamicTranslator;

  const TrBuilder(
      {super.key,
      required this.text,
      required this.builder,
      required this.dynamicTranslator});

  @override
  State<TrBuilder> createState() => _TrBuilderState();
}

class _TrBuilderState extends State<TrBuilder> {
  Future<String>? _future;
  String _lastKey = '';

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;
    final target = locale.toLanguageTag();
    final translator = widget.dynamicTranslator;

    final k = '$target||${widget.text}';
    if (_future == null || _lastKey != k) {
      _lastKey = k;
      _future = translator.translateTo(widget.text, target);
    }

    return FutureBuilder<String>(
      future: _future,
      initialData: widget.text,
      builder: (ctx, snap) {
        final out = snap.data ?? widget.text;
        return widget.builder(ctx, out);
      },
    );
  }
}

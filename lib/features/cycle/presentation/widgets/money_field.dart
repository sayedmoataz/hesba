import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';

/// Text field for an EGP amount. Input digits stay Latin or Arabic-Indic as
/// typed, whatever the UI language. Parsing happens in the cubit via [Money].
class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    required this.label,
    this.helper,
    this.error,
    this.dense = false,
    this.autofocus = false,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String? helper;
  final String? error;
  final bool dense;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      onSubmitted: onSubmitted,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        // Latin and Arabic-Indic digits, separators.
        FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩.,٫٬]')),
      ],
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        errorText: error,
        suffixText: context.l10n.currencyLabel,
        border: const OutlineInputBorder(),
        isDense: dense,
      ),
    );
  }
}

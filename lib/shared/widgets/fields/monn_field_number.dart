import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:monn/generated/locale_keys.g.dart';
import 'package:monn/utils/app_colors.dart';
import 'package:monn/utils/global_theme_data.dart';

class MonnFieldNumber<T> extends StatelessWidget {
  const MonnFieldNumber({
    required this.label,
    this.initialValue,
    this.suffix,
    this.required = false,
    this.autofocus = false,
    this.onChanged,
    this.textInputAction,
    super.key,
  });

  final String label;
  final String? suffix;
  final String? initialValue;
  final bool required;
  final bool autofocus;

  final void Function(String)? onChanged;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.lightGray,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        TextFormField(
          initialValue: initialValue,
          autofocus: autofocus,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          textInputAction: textInputAction,
          decoration: GlobalThemeData.inputDecoration(context).copyWith(
            suffix: suffix != null
                ? Text(
                    suffix!,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  )
                : null,
          ),
          keyboardType: TextInputType.numberWithOptions(
            signed: true,
            decimal: T == double,
          ),
          // French keyboards type a comma as the decimal separator.
          inputFormatters: [
            TextInputFormatter.withFunction(
              (_, value) =>
                  value.copyWith(text: value.text.replaceAll(',', '.')),
            ),
          ],
          validator: (value) {
            if (value == null || value.isEmpty) {
              return required ? context.tr(LocaleKeys.input_error_empty) : null;
            }

            final amount = T == int
                ? int.tryParse(value)
                : double.tryParse(value);

            if (amount == null) {
              return context.tr(LocaleKeys.input_error_wrong_data);
            } else if (amount == 0 && required) {
              return context.tr(LocaleKeys.input_error_superior);
            } else if (amount > 100 && suffix == '%') {
              return context.tr(LocaleKeys.input_error_wrong_percentage);
            }

            return null;
          },
          onChanged: onChanged,
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
      ],
    );
  }
}

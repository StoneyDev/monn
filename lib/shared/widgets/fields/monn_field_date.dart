import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:monn/generated/locale_keys.g.dart';
import 'package:monn/shared/extensions/date_ui.dart';
import 'package:monn/utils/app_colors.dart';
import 'package:monn/utils/global_theme_data.dart';

class MonnFieldDate extends StatefulWidget {
  const MonnFieldDate({
    required this.label,
    required this.onChanged,
    this.initialValue,
    this.required = false,
    super.key,
  });

  final String label;
  final DateTime? initialValue;
  final bool required;
  final void Function(DateTime) onChanged;

  @override
  State<MonnFieldDate> createState() => _MonnFieldDateState();
}

class _MonnFieldDateState extends State<MonnFieldDate> {
  late DateTime? _date = widget.initialValue;

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Text(
            widget.label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.lightGray,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        TextFormField(
          key: ValueKey((locale, _date)),
          initialValue: _date?.slashFormat(locale),
          autovalidateMode: widget.required
              ? AutovalidateMode.onUserInteraction
              : null,
          readOnly: true,
          decoration: GlobalThemeData.inputDecoration(context),
          onTap: () async {
            final now = DateTime.now();
            final date = await showDatePicker(
              context: context,
              firstDate: DateTime(1970),
              initialDate: _date ?? now,
              locale: context.locale,
              lastDate: DateTime(now.year + 2),
            );
            if (!mounted || date == null) return;

            setState(() => _date = date);
            widget.onChanged(date);
          },
          validator: widget.required
              ? (value) {
                  if (value == null || value.isEmpty) {
                    return context.tr(LocaleKeys.input_error_empty);
                  }

                  return null;
                }
              : null,
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
      ],
    );
  }
}

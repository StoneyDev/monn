import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:iconoir_flutter/iconoir_flutter.dart' as iconoir;
import 'package:monn/shared/extensions/context_ui.dart';

class CounterStrikeChange extends StatelessWidget {
  const CounterStrikeChange(this.rate, {this.isSmall = false, super.key});

  final double rate;
  final bool isSmall;

  @override
  Widget build(BuildContext context) {
    final color = rate.isNegative
        ? context.negativeColor
        : context.positiveColor;
    final iconSize = isSmall ? 12.0 : 16.0;

    return Row(
      mainAxisSize: .min,
      spacing: 4,
      children: [
        if (rate > 0)
          iconoir.ArrowUpCircleSolid(
            color: color,
            height: iconSize,
            width: iconSize,
          )
        else if (rate < 0)
          iconoir.ArrowDownCircleSolid(
            color: color,
            height: iconSize,
            width: iconSize,
          ),
        Text(
          NumberFormat.decimalPercentPattern(
            locale: context.locale.toString(),
            decimalDigits: isSmall ? 0 : 2,
          ).format(rate.abs() / 100),
          style: TextStyle(
            color: color,
            fontWeight: .bold,
            fontSize: isSmall ? 12 : null,
          ),
        ),
      ],
    );
  }
}

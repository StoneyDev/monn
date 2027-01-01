import 'package:flutter/material.dart';
import 'package:iconoir_flutter/iconoir_flutter.dart' as iconoir;
import 'package:monn/shared/extensions/context_ui.dart';

class CounterStrikeChange extends StatelessWidget {
  const CounterStrikeChange(this.rate, {super.key});

  final double rate;

  @override
  Widget build(BuildContext context) {
    final color = rate.isNegative
        ? context.negativeColor
        : context.positiveColor;

    return Row(
      mainAxisSize: .min,
      spacing: 4,
      children: [
        if (rate > 0)
          iconoir.ArrowUpCircleSolid(color: color, height: 16, width: 16)
        else if (rate < 0)
          iconoir.ArrowDownCircleSolid(color: color, height: 16, width: 16),
        Text(
          '${rate.abs().toStringAsFixed(2)}%',
          style: TextStyle(color: color, fontWeight: .bold),
        ),
      ],
    );
  }
}

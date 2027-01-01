import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:monn/features/counter_strike/domain/steam_item.dart';
import 'package:monn/generated/locale_keys.g.dart';

/// Pops true once the changes are accepted.
class SteamSyncDialog extends StatelessWidget {
  const SteamSyncDialog(this.sync, {super.key});

  final SteamSync sync;

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(context.tr(LocaleKeys.counter_strike_sync_title)),
    content: Text(
      [
        if (sync.removed.isNotEmpty)
          context.tr(
            LocaleKeys.counter_strike_sync_removed,
            args: [
              [
                for (final entry in sync.removed)
                  '${entry.quantity} × ${entry.marketHashName}',
              ].join('\n'),
            ],
          ),
        if (sync.added.isNotEmpty)
          context.tr(
            LocaleKeys.counter_strike_sync_added,
            args: [
              [
                for (final item in sync.added)
                  '${item.quantity} × ${item.marketHashName}',
              ].join('\n'),
            ],
          ),
        context.tr(LocaleKeys.counter_strike_sync_confirmation),
      ].join('\n\n'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: Text(context.tr(LocaleKeys.button_cancel)),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, true),
        child: Text(context.tr(LocaleKeys.common_import)),
      ),
    ],
  );
}

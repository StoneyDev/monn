import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:monn/generated/locale_keys.g.dart';
import 'package:monn/shared/widgets/monn_snack_bar.dart';
import 'package:monn/utils/app_colors.dart';

extension ContextUi on BuildContext {
  bool get isDarkTheme => Theme.brightnessOf(this) == Brightness.dark;

  Color get positiveColor =>
      isDarkTheme ? AppColors.greenDark : AppColors.green;

  Color get negativeColor => isDarkTheme ? AppColors.redDark : AppColors.red;

  Future<T?> push<T>(Widget page, {bool fullscreenDialog = false}) async {
    final route = MaterialPageRoute<T>(
      builder: (_) => page,
      fullscreenDialog: fullscreenDialog,
    );
    final result = await Navigator.push(this, route);
    await route.completed;
    return result;
  }

  void showSaveError() => ScaffoldMessenger.of(this).showSnackBar(
    MonnSnackBar.error(message: tr(LocaleKeys.common_save_failed)),
  );
}

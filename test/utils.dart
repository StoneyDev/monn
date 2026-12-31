import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monn/generated/codegen_loader.g.dart';
import 'package:monn/utils/global_theme_data.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

ProviderContainer createContainer({
  ProviderContainer? parent,
  List<Override> overrides = const [],
  List<ProviderObserver>? observers,
}) {
  final container = ProviderContainer(
    parent: parent,
    overrides: overrides,
    observers: observers,
  );

  addTearDown(container.dispose);

  return container;
}

Widget localizedApp(Widget child, {ThemeMode themeMode = ThemeMode.light}) =>
    EasyLocalization(
      path: 'assets/translations',
      supportedLocales: const [Locale('fr')],
      saveLocale: false,
      assetLoader: const CodegenLoader(),
      child: Builder(
        builder: (context) => MaterialApp(
          theme: GlobalThemeData.light,
          darkTheme: GlobalThemeData.dark,
          themeMode: themeMode,
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          home: child,
        ),
      ),
    );

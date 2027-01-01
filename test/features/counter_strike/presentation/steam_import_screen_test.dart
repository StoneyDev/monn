import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monn/features/counter_strike/data/counter_strike_repository.dart';
import 'package:monn/features/counter_strike/domain/steam_item.dart';
import 'package:monn/features/counter_strike/presentation/counter_strike_tile.dart';
import 'package:monn/features/counter_strike/presentation/steam_import_screen/controllers/steam_import_controller.dart';
import 'package:monn/features/counter_strike/presentation/steam_import_screen/steam_import_screen.dart';
import 'package:monn/generated/codegen_loader.g.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('should_dropPreviousInventory_when_nextSearchFails', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({'steamUsername': 'public'});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          watchCounterStrikesProvider.overrideWith((ref) => Stream.value([])),
          getSteamItemsProvider.overrideWith((ref) async {
            final settings = await ref.watch(
              steamSettingsControllerProvider.future,
            );
            if (settings.username != 'public') {
              throw DioException(requestOptions: RequestOptions());
            }
            return const [
              SteamItem(
                marketHashName: 'Prisma Case',
                imageId: '',
                quantity: 1,
                price: 50,
              ),
            ];
          }),
        ],
        child: EasyLocalization(
          path: 'assets/translations',
          supportedLocales: const [Locale('fr')],
          startLocale: const Locale('fr'),
          assetLoader: const CodegenLoader(),
          child: Builder(
            builder: (context) => MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: const SteamImportScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final tilesBefore = find.byType(CounterStrikeTile).evaluate().length;

    await tester.enterText(find.byType(TextFormField).first, 'private');
    await tester.pump();
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(tilesBefore, 1);
    expect(find.byType(CounterStrikeTile), findsNothing);
  });
}

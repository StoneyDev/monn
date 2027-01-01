import 'package:collection/collection.dart';
import 'package:monn/features/counter_strike/data/counter_strike_catalog_repository.dart';
import 'package:monn/features/counter_strike/data/skinport_repository.dart';
import 'package:monn/features/counter_strike/data/steam_repository.dart';
import 'package:monn/features/counter_strike/domain/steam_item.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'steam_import_controller.g.dart';

@riverpod
class SteamUsernameController extends _$SteamUsernameController {
  late SharedPreferencesWithCache _prefsCache;

  @override
  Future<String> build() async {
    _prefsCache = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: <String>{'steamUsername'},
      ),
    );

    return _prefsCache.getString('steamUsername') ?? '';
  }

  Future<void> save(String username) async {
    state = AsyncData(username);
    await _prefsCache.setString('steamUsername', username);
  }
}

/// Retrying on its own would only extend the blocks of Steam.
Duration? _neverRetry(int _, Object _) => null;

/// The items of the inventory that Monn can track, from the most valuable, or
/// null without a username.
@Riverpod(retry: _neverRetry)
Future<List<SteamItem>?> getSteamItems(Ref ref) async {
  final steamRepository = ref.watch(steamRepositoryProvider);
  final skinportRepository = ref.watch(skinportRepositoryProvider);
  final (username, catalog) = await (
    ref.watch(steamUsernameControllerProvider.future),
    ref.watch(getCounterStrikeCatalogProvider.future),
  ).wait;
  if (username.isEmpty) return null;

  final names = {for (final item in catalog) item.name};
  final items = [
    for (final item in await steamRepository.getInventory(username))
      if (names.contains(item.variant.name)) item,
  ];
  if (items.isEmpty) return items;

  final prices = await skinportRepository.getPrices({
    for (final item in items) item.marketHashName,
  });

  return [
    for (final item in items) item.copyWith(price: prices[item.marketHashName]),
  ].sortedBy<num>((item) => -item.value);
}

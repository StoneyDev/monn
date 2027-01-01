import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'compact_view_controller.g.dart';

@riverpod
class CompactViewController extends _$CompactViewController {
  late SharedPreferencesWithCache _prefsCache;

  @override
  Future<bool> build() async {
    _prefsCache = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: <String>{'counterStrikeCompactView'},
      ),
    );

    return _prefsCache.getBool('counterStrikeCompactView') ?? false;
  }

  Future<void> save({required bool isCompact}) async {
    state = AsyncData(isCompact);
    await _prefsCache.setBool('counterStrikeCompactView', isCompact);
  }
}

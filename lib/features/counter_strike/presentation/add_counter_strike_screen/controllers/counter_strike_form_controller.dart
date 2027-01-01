import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:monn/features/counter_strike/data/counter_strike_repository.dart';
import 'package:monn/features/counter_strike/domain/counter_strike_item.dart';
import 'package:monn/features/counter_strike/domain/steam_item.dart';
import 'package:monn/shared/local/database.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'counter_strike_form_controller.g.dart';

typedef CounterStrikeForm = ({
  CounterStrikeEntry? entry,
  String name,
  String imageId,
  CounterStrikeExterior? exterior,
  bool isStatTrak,
  String wear,
  String purchaseValue,
  String currentValue,
  DateTime boughtAt,
  String quantity,
});

@Riverpod(keepAlive: true)
class CounterStrikeFormController extends _$CounterStrikeFormController {
  @override
  CounterStrikeForm build() => (
    entry: null,
    name: '',
    imageId: '',
    exterior: null,
    isStatTrak: false,
    wear: '',
    purchaseValue: '',
    currentValue: '',
    boughtAt: DateTime.now(),
    quantity: '1',
  );

  void edit(CounterStrikeEntry entry) {
    final variant = entry.variant;
    state = (
      entry: entry,
      name: variant.name,
      imageId: entry.imageId,
      exterior: variant.exterior,
      isStatTrak: variant.isStatTrak,
      wear: entry.wear?.toString() ?? '',
      purchaseValue: entry.purchaseValue?.toString() ?? '',
      currentValue: entry.currentValue.toString(),
      boughtAt: entry.boughtAt ?? DateTime.now(),
      quantity: entry.quantity.toString(),
    );
  }

  void prefill(SteamItem item) {
    final variant = item.variant;
    state = (
      entry: null,
      name: variant.name,
      imageId: item.imageId,
      exterior: variant.exterior,
      isStatTrak: variant.isStatTrak,
      wear: item.wear?.toString() ?? '',
      purchaseValue: '',
      currentValue: '',
      boughtAt: DateTime.now(),
      quantity: item.quantity.toString(),
    );
  }

  void pick(CounterStrikeItem item) => state = (
    entry: state.entry,
    name: item.name,
    imageId: item.imageId,
    exterior: _exteriorOf(item, state.wear),
    isStatTrak: state.isStatTrak && item.hasStatTrak,
    wear: state.wear,
    purchaseValue: state.purchaseValue,
    currentValue: state.currentValue,
    boughtAt: state.boughtAt,
    quantity: state.quantity,
  );

  void setWear(CounterStrikeItem item, String wear) {
    set(wear: wear);
    pick(item);
  }

  void set({
    bool? isStatTrak,
    String? wear,
    String? purchaseValue,
    String? currentValue,
    DateTime? boughtAt,
    String? quantity,
  }) {
    state = (
      entry: state.entry,
      name: state.name,
      imageId: state.imageId,
      exterior: state.exterior,
      isStatTrak: isStatTrak ?? state.isStatTrak,
      wear: wear ?? state.wear,
      purchaseValue: purchaseValue ?? state.purchaseValue,
      currentValue: currentValue ?? state.currentValue,
      boughtAt: boughtAt ?? state.boughtAt,
      quantity: quantity ?? state.quantity,
    );
  }

  Future<bool> submit() async {
    final repository = ref.read(counterStrikeRepositoryProvider);

    final result = await AsyncValue.guard(
      () => repository.editCounterStrike(_companion()),
    );

    if (!ref.mounted) return false;

    return !result.hasError;
  }

  CounterStrikeEntriesCompanion _companion() {
    final entry = state.entry;
    final marketHashName = CounterStrikeVariant(
      name: state.name,
      exterior: state.exterior,
      isStatTrak: state.isStatTrak,
    ).marketHashName;
    final purchaseValue = double.parse(state.purchaseValue);
    final currentValue = double.tryParse(state.currentValue) ?? purchaseValue;

    final isSameItem = entry?.marketHashName == marketHashName;
    // The market of the previous item says nothing about the new one.
    final market = isSameItem
        ? const Value<Never?>.absent()
        : const Value<Never?>(null);

    return CounterStrikeEntriesCompanion(
      id: .absentIfNull(entry?.id),
      marketHashName: Value(marketHashName),
      imageId: Value(state.imageId),
      wear: Value(state.exterior == null ? null : double.tryParse(state.wear)),
      quantity: Value(int.parse(state.quantity)),
      purchaseValue: Value(purchaseValue),
      currentValue: Value(currentValue),
      boughtAt: Value(state.boughtAt),
      // Without a date, the price of the new item is fetched right away.
      lastUpdate: Value(
        !isSameItem
            ? null
            : entry?.currentValue != currentValue
            ? .now()
            : entry?.lastUpdate,
      ),
      weekSales: market,
      monthSales: market,
      monthPrice: market,
      listings: market,
      listingsUpdate: market,
    );
  }

  CounterStrikeExterior? _exteriorOf(CounterStrikeItem item, String wear) {
    final float = double.tryParse(wear);
    if (float == null) return null;

    final exterior = CounterStrikeExterior.fromFloat(float);
    return item.exteriors.firstWhereOrNull((value) => value == exterior);
  }
}

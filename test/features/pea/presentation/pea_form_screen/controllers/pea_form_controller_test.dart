import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monn/features/pea/data/pea_repository.dart';
import 'package:monn/features/pea/presentation/pea_form_screen/controllers/pea_form_controller.dart';
import 'package:monn/shared/local/database.dart';
import 'package:monn/shared/local/local_database.dart';

import '../../../../../utils.dart';

void main() {
  test('should keep the draft when the price is refreshed', () async {
    // Arrange
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = createContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    final repository = container.read(peaRepositoryProvider);
    await repository.editPea(
      const PeaEntriesCompanion(
        id: Value(1),
        equity: Value(10),
        costAverage: Value(20),
      ),
    );
    container.listen(peaFormControllerProvider, (_, _) {});
    await container.read(getPeaProvider.future);
    await container.pump();
    container
        .read(peaFormControllerProvider.notifier)
        .set(equity: '12', initialEquity: 10);

    // Act
    await repository.editPea(
      const PeaEntriesCompanion(id: Value(1), lastPrice: Value(30)),
    );
    container.invalidate(getPeaProvider);
    await container.read(getPeaProvider.future);
    await container.pump();

    // Assert
    expect(container.read(peaFormControllerProvider), (
      equity: '12',
      costAverage: '20.0',
      isDirty: true,
    ));
  });
}

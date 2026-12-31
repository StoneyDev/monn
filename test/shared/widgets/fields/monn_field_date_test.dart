import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monn/shared/widgets/fields/monn_field_date.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../utils.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('should keep the picked date when the theme changes', (
    tester,
  ) async {
    // Arrange
    final field = Scaffold(
      body: MonnFieldDate(
        label: 'Date',
        initialValue: DateTime(2026, 3, 10),
        onChanged: (_) {},
      ),
    );
    await tester.pumpWidget(localizedApp(field));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('25'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Act
    await tester.pumpWidget(localizedApp(field, themeMode: ThemeMode.dark));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('25/03/2026'), findsOneWidget);
  });
}

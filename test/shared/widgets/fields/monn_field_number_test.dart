import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monn/shared/widgets/fields/monn_field_number.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../utils.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  Future<bool> validate<T>(
    WidgetTester tester,
    String value, {
    bool required = true,
    ValueChanged<String>? onChanged,
  }) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      localizedApp(
        Scaffold(
          body: Form(
            key: formKey,
            child: MonnFieldNumber<T>(
              label: 'Montant',
              required: required,
              onChanged: onChanged,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), value);
    await tester.pumpAndSettle();
    return formKey.currentState!.validate();
  }

  testWidgets('should emit a dot when a comma is typed', (tester) async {
    // Arrange
    String? changed;

    // Act
    final isValid = await validate<double>(
      tester,
      '12,5',
      onChanged: (value) => changed = value,
    );

    // Assert
    expect((isValid, changed), (true, '12.5'));
  });

  testWidgets('should reject decimals when an integer is expected', (
    tester,
  ) async {
    // Act
    final isValid = await validate<int>(tester, '1.5');

    // Assert
    expect(isValid, isFalse);
  });

  testWidgets('should accept zero when the field is optional', (tester) async {
    // Act
    final isValid = await validate<double>(tester, '0', required: false);

    // Assert
    expect(isValid, isTrue);
  });
}

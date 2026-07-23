import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:our_app/core/widgets/app_text_field.dart';
import 'package:our_app/core/widgets/primary_button.dart';

void main() {
  group('PrimaryButton', () {
    testWidgets('shows its label and responds to taps', (tester) async {
      var tapCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButton(
              label: 'Create Account',
              onPressed: () => tapCount++,
            ),
          ),
        ),
      );

      expect(find.text('Create Account'), findsOneWidget);

      await tester.tap(find.text('Create Account'));
      await tester.pump();

      expect(tapCount, 1);
    });

    testWidgets('shows a spinner and ignores taps while loading', (
      tester,
    ) async {
      var tapCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButton(
              label: 'Sign In',
              isLoading: true,
              onPressed: () => tapCount++,
            ),
          ),
        ),
      );

      expect(find.text('Sign In'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.byType(PrimaryButton));
      await tester.pump();

      expect(tapCount, 0);
    });
  });

  group('AppTextField', () {
    testWidgets('toggles obscured text visibility for password fields', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppTextField(label: 'Password', obscureText: true),
          ),
        ),
      );

      final field = find.descendant(
        of: find.byType(TextFormField),
        matching: find.byType(EditableText),
      );
      expect(tester.widget<EditableText>(field).obscureText, isTrue);

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();

      expect(tester.widget<EditableText>(field).obscureText, isFalse);
    });

    testWidgets('runs the provided validator', (tester) async {
      final formKey = GlobalKey<FormState>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: AppTextField(
                label: 'Email',
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Email is required' : null,
              ),
            ),
          ),
        ),
      );

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Email is required'), findsOneWidget);
    });
  });
}

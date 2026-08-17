import 'package:flutter_test/flutter_test.dart';
import 'package:sms/models/imported_file.dart';
import 'package:sms/models/sms_progress.dart';

void main() {
  group('SmsProgress', () {
    test('starts idle with nothing processed', () {
      const progress = SmsProgress();

      expect(progress.state, SmsSendState.idle);
      expect(progress.processed, 0);
      expect(progress.remaining, 0);
      expect(progress.percent, 0);
    });

    test('processed counts both successes and failures', () {
      const progress = SmsProgress(total: 10, sent: 6, failed: 2);

      expect(progress.processed, 8);
      expect(progress.remaining, 2);
      expect(progress.percent, closeTo(80, 0.001));
    });

    test('remaining never goes negative when the queue overruns', () {
      const progress = SmsProgress(total: 5, sent: 5, failed: 3);

      expect(progress.processed, 8);
      expect(progress.remaining, 0);
    });

    test('percent is safe when the campaign is empty', () {
      const progress = SmsProgress(total: 0, sent: 0, failed: 0);

      expect(progress.percent, 0);
      expect(() => progress.percent, returnsNormally);
    });

    test('copyWith keeps untouched fields', () {
      const original = SmsProgress(
        state: SmsSendState.sending,
        total: 10,
        sent: 3,
        currentNumber: '998901234567',
      );

      final updated = original.copyWith(sent: 4);

      expect(updated.sent, 4);
      expect(updated.total, 10);
      expect(updated.state, SmsSendState.sending);
      expect(updated.currentNumber, '998901234567');
    });

    test('copyWith can explicitly clear the current number', () {
      const original = SmsProgress(currentNumber: '998901234567');

      final updated = original.copyWith(clearCurrentNumber: true);

      expect(updated.currentNumber, isNull);
    });

    group('fromNativeState', () {
      test('maps every state the foreground service reports', () {
        expect(SmsProgress.fromNativeState('pending'), SmsSendState.pending);
        expect(SmsProgress.fromNativeState('sending'), SmsSendState.sending);
        expect(SmsProgress.fromNativeState('completed'), SmsSendState.completed);
        expect(SmsProgress.fromNativeState('stopped'), SmsSendState.stopped);
      });

      test('is case insensitive', () {
        expect(SmsProgress.fromNativeState('SENDING'), SmsSendState.sending);
        expect(SmsProgress.fromNativeState('Completed'), SmsSendState.completed);
      });

      test('falls back to idle for null or unknown values', () {
        expect(SmsProgress.fromNativeState(null), SmsSendState.idle);
        expect(SmsProgress.fromNativeState(''), SmsSendState.idle);
        expect(SmsProgress.fromNativeState('garbage'), SmsSendState.idle);
      });
    });
  });

  group('ImportedFile', () {
    test('validCount reflects the deduplicated set', () {
      final file = ImportedFile(
        path: '/tmp/contacts.xlsx',
        name: 'contacts.xlsx',
        extension: 'xlsx',
        validNumbers: {'998901234567', '998901234568'},
        invalidCount: 3,
      );

      expect(file.validCount, 2);
      expect(file.invalidCount, 3);
      expect(file.errorMessage, isNull);
    });

    test('carries a parse error when the file could not be read', () {
      final file = ImportedFile(
        path: '/tmp/broken.xlsx',
        name: 'broken.xlsx',
        extension: 'xlsx',
        validNumbers: const <String>{},
        invalidCount: 0,
        errorMessage: 'Fayl buzilgan yoki parol bilan himoyalangan.',
      );

      expect(file.validCount, 0);
      expect(file.errorMessage, isNotNull);
    });
  });
}
// // This is a basic Flutter widget test.
// //
// // To perform an interaction with a widget in your test, use the WidgetTester
// // utility in the flutter_test package. For example, you can send tap and scroll
// // gestures. You can also use WidgetTester to find child widgets in the widget
// // tree, read text, and verify that the values of widget properties are correct.

// import 'package:flutter/material.dart';
// import 'package:flutter_test/flutter_test.dart';

// import 'package:sms/main.dart';

// void main() {
//   testWidgets('Counter increments smoke test', (WidgetTester tester) async {
//     // Build our app and trigger a frame.
//     await tester.pumpWidget(const MyApp());

//     // Verify that our counter starts at 0.
//     expect(find.text('0'), findsOneWidget);
//     expect(find.text('1'), findsNothing);

//     // Tap the '+' icon and trigger a frame.
//     await tester.tap(find.byIcon(Icons.add));
//     await tester.pump();

//     // Verify that our counter has incremented.
//     expect(find.text('0'), findsNothing);
//     expect(find.text('1'), findsOneWidget);
//   });
// }

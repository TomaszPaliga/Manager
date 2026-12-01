import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manager/domain/models/photo.dart';
import 'package:manager/ui/transactions/transaction_details_screen.dart';

import '../support/app_harness.dart';

// A real 1x1 PNG, so Image.memory has something valid to show
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  testWidgets('denied permission shows a message, the screen keeps working', (
    tester,
  ) async {
    await pumpManagerApp(
      tester,
      auth: await signedInAuth(),
      initialLocation: '/transactions/paycheck',
      photo: const PhotoDenied(),
    );
    expect(find.text('No receipt yet.'), findsOneWidget);

    await tester.ensureVisible(find.text('Choose from gallery'));
    await tester.tap(find.text('Choose from gallery'));
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('No access to the camera'), findsOneWidget);
    expect(find.byType(TransactionDetailsScreen), findsOneWidget);
    expect(find.text('Paycheck'), findsOneWidget);
  });

  testWidgets('a new photo is saved and shown', (tester) async {
    await pumpManagerApp(
      tester,
      auth: await signedInAuth(),
      initialLocation: '/transactions/paycheck',
      photo: PhotoPicked(_png, contentType: 'image/png'),
    );

    await tester.ensureVisible(find.text('Take photo'));
    await tester.tap(find.text('Take photo'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Receipt saved.'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('No receipt yet.'), findsNothing);
  });
}

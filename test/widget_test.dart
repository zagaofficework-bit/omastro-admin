import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:omastro_admin/main.dart';
import 'package:omastro_admin/services/astrologer_service.dart';

void main() {
  setUp(() {
    AstrologerService().httpClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'localId': 'test-firebase-uid-12345',
          'idToken': 'test-token',
          'id': 'e367a230-c24c-41c7-8e42-f181d265d87c',
          'user': {'id': 'e367a230-c24c-41c7-8e42-f181d265d87c'},
        }),
        200,
      );
    });
  });

  testWidgets('OmAstro Admin App loads successfully smoke test', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const OmAstroAdminApp());
    await tester.pumpAndSettle();

    expect(find.text('OMASTRO'), findsOneWidget);
    expect(find.text('TOTAL ASTROLOGERS'), findsOneWidget);
    expect(find.text('PENDING ONBOARDING'), findsOneWidget);
    expect(find.text('ACTIVE & VERIFIED'), findsOneWidget);
  });

  testWidgets('Admin can open Add Astrologer dialog and create credentials', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const OmAstroAdminApp());
    await tester.pumpAndSettle();

    // Tap the "+ Add Astrologer" button
    final addBtn = find.text('Add Astrologer').first;
    await tester.tap(addBtn);
    await tester.pumpAndSettle();

    // Verify Add Astrologer Dialog opened
    expect(find.text('Add New Astrologer'), findsOneWidget);
    expect(find.text('Generate Strong'), findsOneWidget);

    // Enter name & email
    await tester.enterText(find.byType(TextFormField).at(0), 'Acharya Raman');
    await tester.enterText(find.byType(TextFormField).at(1), 'acharya.raman@omastro.com');

    // Tap submit
    await tester.tap(find.text('Create Astrologer & Share'));
    await tester.pumpAndSettle();

    // Verify Share Credentials dialog opens
    expect(find.text('Astrologer Credentials'), findsOneWidget);
    expect(find.text('Copy Message'), findsOneWidget);
    expect(find.text('Share to WhatsApp'), findsOneWidget);
  });
}

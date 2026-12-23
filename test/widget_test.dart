import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rawatkebun/main.dart';

void main() {
  testWidgets('RawatKebunApp renders LoginScreen when unauthenticated',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const RawatKebunApp());
    await tester.pumpAndSettle();

    expect(find.text('RawatKebun'), findsOneWidget);
    expect(find.text('Masuk ke Akun'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('RawatKebunApp navigates to HomeShell when session exists',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'auth_jwt_token': 'dummy.jwt.token',
      'auth_user_json':
          '{"id":1,"username":"demo","email":"demo@rawatkebun.id","full_name":"Akun Demo"}',
    });

    await tester.pumpWidget(const RawatKebunApp());
    await tester.pumpAndSettle();

    expect(find.text('Kebun'), findsOneWidget);
    expect(find.text('Asisten AI'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Tentang'), findsOneWidget);
  });
}

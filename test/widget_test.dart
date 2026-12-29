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

  testWidgets('LoginScreen validates empty fields and supports demo quick-fill',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const RawatKebunApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Masuk'));
    await tester.pump();
    expect(find.text('Username atau email wajib diisi'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);

    await tester.tap(find.text('Isi Akun Demo (demo / demo123)'));
    await tester.pump();
    expect(find.text('demo'), findsOneWidget);
    expect(find.text('demo123'), findsOneWidget);
  });

  testWidgets('LoginScreen navigates to RegisterScreen',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const RawatKebunApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Belum punya akun? Daftar sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Daftar Akun Baru'), findsOneWidget);
    expect(find.text('Buat Jurnal Kebunmu'), findsOneWidget);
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

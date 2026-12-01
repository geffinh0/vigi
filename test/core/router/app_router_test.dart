import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardiao/app/app.dart';
import 'package:guardiao/app/system_health_cubit.dart';
import 'package:guardiao/core/router/app_router.dart';
import 'package:guardiao/core/theme/app_theme.dart';
import 'package:guardiao/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:guardiao/features/checkin/presentation/bloc/checkin_bloc.dart';
import 'package:guardiao/features/contacts/presentation/bloc/contacts_bloc.dart';
import 'package:guardiao/features/family/presentation/bloc/family_bloc.dart';
import 'package:guardiao/features/panic/presentation/bloc/panic_bloc.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('toque no widget', () {
    testWidgets('endereço de ação vira o início, não "página não encontrada"', (
      tester,
    ) async {
      final b = AppBlocs();
      tester.view.physicalSize = kPhone;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = buildRouter(b.auth);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: b.auth),
            BlocProvider<CheckinBloc>.value(value: b.checkin),
            BlocProvider<ContactsBloc>.value(value: b.contacts),
            BlocProvider<PanicBloc>.value(value: b.panic),
            BlocProvider<FamilyBloc>.value(value: b.family),
            BlocProvider<SystemHealthCubit>.value(value: b.health),
          ],
          child: MaterialApp.router(theme: appTheme, routerConfig: router),
        ),
      );
      await tester.pump();
      expect(find.byType(VigiHomePage), findsOneWidget);

      // O que o Flutter entrega ao roteador quando o widget é tocado.
      for (final uri in [
        'guardiao://confirmar_checkin',
        'guardiao://abrir',
        '/confirmar_checkin',
      ]) {
        router.go(uri);
        await tester.pump();
        await tester.pump();
        expect(find.byType(VigiHomePage), findsOneWidget, reason: uri);
        expect(find.textContaining('not found'), findsNothing, reason: uri);
        expect(
          router.state.uri.toString(),
          '/home',
          reason: 'voltou ao início para $uri',
        );
      }
    });
  });

  test('o Android não entrega o toque do widget ao roteador', () {
    // Sem isto o Flutter empurra "guardiao://confirmar_checkin" como rota.
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    expect(
      RegExp(
        r'flutter_deeplinking_enabled"\s+android:value="false"',
      ).hasMatch(manifest),
      isTrue,
    );
  });
}

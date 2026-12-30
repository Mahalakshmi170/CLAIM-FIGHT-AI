import 'package:claim_fight_ai/app.dart';
import 'package:claim_fight_ai/core/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('unauthenticated users are redirected from private routes', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const ClaimFightAiApp(),
      ),
    );
    await tester.pumpAndSettle();

    final router = container.read(appRouterProvider);
    router.go('/claims');
    await tester.pumpAndSettle();

    expect(router.routerDelegate.currentConfiguration.uri.path, '/login');
  });

  testWidgets(
    'S01 Welcome renders canonical demo claim and switches EN <-> TA',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ProviderScope(child: ClaimFightAiApp()));
      await tester.pumpAndSettle();

      expect(find.text('CFA-2026-000123'), findsOneWidget);
      expect(find.text('₹2,00,000'), findsOneWidget);
      expect(
        find.text('No calculated score in the demo preview'),
        findsOneWidget,
      );
      expect(find.text('DEMO DATA'), findsOneWidget);
      expect(find.textContaining('Section 5.3.2'), findsWidgets);

      // Switch live to Tamil
      await tester.tap(find.text('தமிழ்'));
      await tester.pumpAndSettle();
      expect(find.text('மாதிரி தரவு'), findsOneWidget);
      expect(find.textContaining('நிராகரிப்பை ஏற்காதீர்கள்'), findsOneWidget);
    },
  );

  testWidgets('S01 View Demo Case opens S09 Dashboard on Desktop & Mobile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: ClaimFightAiApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('View Demo Case'));
    await tester.pumpAndSettle();

    expect(find.text('CFA-2026-000123'), findsWidgets);
    expect(find.text('CFA-2026-000124'), findsOneWidget);
    expect(find.textContaining('14 Mar 2026'), findsOneWidget);
    expect(
      find.text('Demo data — readiness is not calculated from real documents.'),
      findsOneWidget,
    );

    // Switch to mobile viewport (390x844) and confirm adaptive bottom nav
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('S10-S13 routes open and claim search filters the list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: ClaimFightAiApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('View Demo Case'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Claims').first);
    await tester.pumpAndSettle();

    expect(find.text('CFA-2026-000123'), findsOneWidget);
    expect(find.text('CFA-2026-000124'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'CFA-2026-000124');
    await tester.pumpAndSettle();

    expect(find.text('CFA-2026-000123'), findsNothing);
    expect(find.text('CFA-2026-000124'), findsNWidgets(2));
  });

  testWidgets('global search retains text while opening filtered claims', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: ClaimFightAiApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View Demo Case'));
    await tester.pumpAndSettle();

    final globalSearch = find.byKey(const ValueKey('global-claim-search'));
    await tester.enterText(globalSearch, 'CFA-2026-000124');
    await tester.pumpAndSettle();

    final searchField = tester.widget<TextField>(globalSearch);
    expect(searchField.controller?.text, 'CFA-2026-000124');
    expect(find.text('CFA-2026-000123'), findsNothing);
    expect(find.text('CFA-2026-000124'), findsNWidgets(2));
  });

  testWidgets('S14-S20 claim wizard routes, creates a draft and opens detail', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: ClaimFightAiApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('View Demo Case'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create New Claim'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Prepare a new claim appeal workspace'),
      findsOneWidget,
    );
    await tester.tap(find.text('Start Claim Form'));
    await tester.pumpAndSettle();

    expect(find.text('Hospital & Claim Information'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Hospital name'),
      'Test Hospital',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Total claimed amount (₹)'),
      '75000',
    );

    await tester.tap(find.text('Admission date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discharge date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue to Policy Info'));
    await tester.pumpAndSettle();
    expect(find.text('Insurance Policy Information'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Insurer name'),
      'Test Insurer',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Policy number'),
      'POL-TEST-001',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Policyholder name'),
      'Arun Kumar',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Policy name'),
      'Test Health Plan',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Sum insured (₹)'),
      '500000',
    );
    await tester.tap(find.text('Continue to Rejection Info'));
    await tester.pumpAndSettle();

    expect(find.text('Rejection Information'), findsOneWidget);
    await tester.tap(find.text('Rejection date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Rejected amount (₹)'),
      '75000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Stated rejection reason'),
      'Missing supporting document',
    );
    await tester.tap(find.text('Review Claim Details'));
    await tester.pumpAndSettle();

    expect(
      find.text('Verify every detail before creating the workspace'),
      findsOneWidget,
    );
    await tester.tap(find.text('Create Claim Workspace'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Claim Workspace Created'), findsOneWidget);
    await tester.tap(find.text('Open Claim Overview'));
    await tester.pumpAndSettle();

    expect(find.text('Test Hospital'), findsOneWidget);
    expect(find.textContaining('Test Insurer'), findsOneWidget);
  });
}

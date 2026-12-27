import 'package:amaan/app.dart';
import 'package:amaan/core/app_controller.dart';
import 'package:amaan/core/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  late FakeGateway gateway;

  setUp(() {
    usePhoneMemory();
    gateway = FakeGateway();
  });

  Future<AppController> open(
    WidgetTester tester, {
    bool granted = true,
    String? country = 'AU',
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    answerPermissions(granted: granted);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final controller = fakeController(gateway, country: country);
    await controller.start();
    await tester.pumpWidget(AmaanApp(controller: controller));
    await tester.pump();
    return controller;
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  testWidgets('starts with the welcome screen, once', (tester) async {
    await open(tester);
    expect(find.text('You deserve to be safe!'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await settle(tester);
    expect(find.text('Emergency'), findsOneWidget);
    expect(await Store().welcomed, isTrue);
  });

  testWidgets('lists what is missing before it can help', (tester) async {
    await Store().setWelcomed();
    await open(tester, granted: false);
    expect(find.text('Who should get your SOS?'), findsOneWidget);
    expect(find.text('Let Amaan send texts'), findsOneWidget);
    expect(find.text('Share where you are in an SOS'), findsOneWidget);
  });

  testWidgets('shows the numbers of the country the phone is in', (
    tester,
  ) async {
    await Store().setWelcomed();
    final controller = await open(tester, country: 'AE');
    expect(find.textContaining('United Arab Emirates'), findsOneWidget);
    expect(find.text('999'), findsOneWidget);
    await controller.chooseCountry('AU');
    await tester.pump();
    expect(find.text('000'), findsWidgets);
    expect(find.text('999'), findsNothing);
  });

  testWidgets('keeps the last country when the phone cannot tell', (
    tester,
  ) async {
    await open(tester, country: 'PK');
    await tester.pump();
    expect(await Store().lastCountry, 'PK');

    final later = fakeController(FakeGateway(), country: null);
    await later.refresh();
    await later.updateCountry();
    expect(later.country?.code, 'PK');
  });

  testWidgets('says so when it does not know the country', (tester) async {
    await Store().setWelcomed();
    await open(tester, country: 'ZZ');
    expect(
      find.textContaining('do not know the local numbers'),
      findsOneWidget,
    );
    expect(find.text('112'), findsWidgets);
  });

  testWidgets('a cancelled countdown sends nothing', (tester) async {
    await Store().setWelcomed();
    await Store().setContacts([ayesha]);
    await open(tester);
    await tester.tap(find.byTooltip('Send SOS'));
    await settle(tester);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    await tester.pump(const Duration(seconds: 10));
    expect(gateway.sent, isEmpty);
  });

  testWidgets('the countdown sends the SOS, and the PIN ends it', (
    tester,
  ) async {
    await Store().setWelcomed();
    await Store().setContacts([ayesha, maria]);
    await Store().setPin('0412');
    gateway.unreachable[maria] = 'Not sent: no mobile signal';
    final controller = await open(tester);

    await tester.tap(find.byTooltip('Send SOS'));
    await settle(tester);
    for (var second = 0; second < 6; second++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await settle(tester);
    expect(gateway.sent.single.$1, ayesha.phone);
    expect(gateway.sent.single.$2, startsWith('SOS!'));
    expect(find.text('Not sent: no mobile signal'), findsOneWidget);
    expect(find.text('Call the police on 000'), findsOneWidget);
    expect(controller.sosActive, isTrue);

    await tester.tap(find.text('Close'));
    await settle(tester);
    await tester.tap(find.byTooltip('I am safe'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '1111');
    await settle(tester);
    expect(find.textContaining('not right'), findsOneWidget);
    expect(controller.sosActive, isTrue);

    await tester.enterText(find.byType(TextField), '0412');
    await settle(tester);
    expect(controller.sosActive, isFalse);
    expect(gateway.sent.last.$2, startsWith('I am safe now'));
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('fits a small phone with very large text', (tester) async {
    await Store().setWelcomed();
    await Store().setContacts([ayesha]);
    await open(tester, size: const Size(320, 568), textScale: 2);
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await settle(tester);
    expect(tester.takeException(), isNull);
  });
}

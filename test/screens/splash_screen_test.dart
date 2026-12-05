import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_tutorial/screens/splash_screen.dart';

void main() {
  Future<void> pumpSplash(
    WidgetTester tester, {
    required Future<void> Function() boot,
    required VoidCallback onReady,
  }) => tester.pumpWidget(
    MaterialApp(
      home: SplashScreen(
        boot: boot,
        onReady: onReady,
        minDuration: const Duration(milliseconds: 500),
      ),
    ),
  );

  testWidgets('waits for the intro before opening the app', (tester) async {
    var ready = false;
    await pumpSplash(tester, boot: () async {}, onReady: () => ready = true);
    expect(find.byType(CustomPaint), findsWidgets);
    await tester.pump(const Duration(milliseconds: 200));
    expect(ready, isFalse);
    await tester.pump(const Duration(milliseconds: 400));
    expect(ready, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('waits for slow start-up work', (tester) async {
    var ready = false;
    await pumpSplash(
      tester,
      boot: () => Future.delayed(const Duration(seconds: 2)),
      onReady: () => ready = true,
    );
    await tester.pump(const Duration(seconds: 1));
    expect(ready, isFalse);
    await tester.pump(const Duration(seconds: 1, milliseconds: 100));
    expect(ready, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('still opens the app when start-up fails', (tester) async {
    var ready = false;
    final errors = <FlutterErrorDetails>[];
    final previous = FlutterError.onError;
    FlutterError.onError = errors.add;
    addTearDown(() => FlutterError.onError = previous);
    await pumpSplash(
      tester,
      boot: () async => throw StateError('no network'),
      onReady: () => ready = true,
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(ready, isTrue);
    expect(errors, isNotEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  test('the logo paints at every animation stage', () {
    for (final t in [0.0, 0.3, 1.0]) {
      final recorder = PictureRecorder();
      AppLogoPainter(
        level: t,
        star: t,
        glow: t,
      ).paint(Canvas(recorder), const Size.square(kSplashLogoSize));
      recorder.endRecording().dispose();
    }
    expect(
      AppLogoPainter(level: 0.5).shouldRepaint(AppLogoPainter(level: 1)),
      isTrue,
    );
  });
}

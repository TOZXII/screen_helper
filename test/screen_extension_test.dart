import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_helper/screen_helper.dart';

void main() {
  for (final ratio in [1.0, 2.0, 3.0]) {
    testWidgets('physical-unit round trips with pixel ratio $ratio',
        (tester) async {
      await tester.pumpWidget(MediaQuery(
        data: MediaQueryData(devicePixelRatio: ratio),
        child: ScreenInfo(
          screenInfoData: ScreenInfoData(
            screenSizeInInches: const {'width': 3, 'height': 4},
            screenResolution: const {'width': 900, 'height': 1200},
            devicePixelRatio: ratio,
          ),
          child: Builder(builder: (context) {
            final pixelsPerInch = (300 / ratio).round();
            expect(context.inchesToPx(1), closeTo(pixelsPerInch, 1e-10));
            expect(context.mmToPx(25.4), closeTo(pixelsPerInch, 1e-10));
            expect(context.cmToPx(2.54), closeTo(pixelsPerInch, 1e-10));
            expect(context.pxToInches(pixelsPerInch), closeTo(1, 1e-10));
            expect(context.pxToMm(pixelsPerInch), closeTo(25.4, 1e-10));
            expect(context.pxToCm(pixelsPerInch), closeTo(2.54, 1e-10));
            expect(context.mmToPx(context.pxToMm(42)), closeTo(42, 1e-10));
            expect(context.cmToPx(context.pxToCm(42)), closeTo(42, 1e-10));
            expect(
                context.inchesToPx(context.pxToInches(42)), closeTo(42, 1e-10));
            expect(context.mmToPx(0), 0);
            return const SizedBox();
          }),
        ),
      ));
    });
  }

  testWidgets('conversions accept whole numbers and decimals', (tester) async {
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(devicePixelRatio: 3),
      child: ScreenInfo(
        screenInfoData: const ScreenInfoData(
          screenSizeInInches: {'width': 3, 'height': 4},
          screenResolution: {'width': 900, 'height': 1200},
          devicePixelRatio: 3,
        ),
        child: Builder(builder: (context) {
          // 300 PPI at a pixel ratio of 3 is 100 logical pixels per inch.
          const wholeMillimeters = 254;
          const wholeCentimeters = 254;
          const wholeInches = 2;
          expect(context.mmToPx(wholeMillimeters), closeTo(1000, 1e-10));
          expect(context.cmToPx(wholeCentimeters), closeTo(10000, 1e-10));
          expect(context.inchesToPx(wholeInches), 200);
          expect(context.pxToInches(50.5), closeTo(0.505, 1e-12));
          expect(context.pxToMm(50.5), closeTo(12.827, 1e-10));
          expect(context.pxToCm(50.5), closeTo(1.2827, 1e-10));
          return const SizedBox();
        }),
      ),
    ));
  });

  testWidgets('converts without MediaQuery using the stored pixel ratio',
      (tester) async {
    await tester.pumpWidget(
        RawView(
          view: tester.view,
          child: ScreenInfo(
            screenInfoData: const ScreenInfoData(
              screenSizeInInches: {'width': 3, 'height': 4},
              screenResolution: {'width': 900, 'height': 1200},
              devicePixelRatio: 3,
            ),
            child: Builder(builder: (context) {
              expect(MediaQuery.maybeOf(context), isNull);
              expect(context.inchesToPx(1), 100);
              return const SizedBox();
            }),
          ),
        ),
        wrapWithView: false);
  });
}

import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helper.dart';

void main() {
  for (final current in [0, 1]) {
    for (final spacing in [0.0, double.infinity]) {
      testWidgets(
        'Indicator keeps its size and position on resize '
        '(current: $current, spacing: $spacing)',
        (tester) async {
          final width = ValueNotifier(600.0);
          addTearDown(width.dispose);
          const indicatorKey = ValueKey('resize-indicator');
          const switchKey = ValueKey('resize-switch');

          await tester.pumpWidget(TestWrapper(
            child: ValueListenableBuilder<double>(
              valueListenable: width,
              builder: (context, width, child) =>
                  SizedBox(width: width, child: child),
              child: CustomAnimatedToggleSwitch<int>(
                key: switchKey,
                current: current,
                values: const [0, 1],
                indicatorSize: const Size(47.0, 47.0),
                spacing: spacing,
                iconBuilder: (context, local, global) => const SizedBox(),
                foregroundIndicatorBuilder: (context, global) =>
                    const SizedBox.expand(key: indicatorKey),
              ),
            ),
          ));
          await tester.pumpAndSettle();

          for (final newWidth in [600.0, 300.0, 450.0, 600.0, 300.0]) {
            width.value = newWidth;
            await tester.pumpAndSettle();

            final indicator = tester.getRect(find.byKey(indicatorKey));
            final toggle = tester.getRect(find.byKey(switchKey));
            expect(indicator.width, closeTo(47.0, 0.001));
            expect(
              current == 0 ? indicator.left : indicator.right,
              closeTo(current == 0 ? toggle.left : toggle.right, 0.001),
            );
            expect(tester.takeException(), isNull);
          }
        },
      );
    }
  }

  defaultTestAllSwitches(
    'Switch overflows with FittingMode.none',
    (tester, buildSwitch, type, values) async {
      final current = values.first;

      await tester.pumpWidget(TestWrapper(
          child: SizedBox(width: 10.0, child: buildSwitch(current: current))));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(TestWrapper(
          child: SizedBox(
              width: 30.0,
              child: buildSwitch(
                current: current,
                fittingMode: FittingMode.none,
              ))));
      expect(tester.takeException(), isA<FlutterError>());
    },
  );

  defaultTestAllSwitches(
    'Switch expands its size when forced by constraints',
    (tester, buildSwitch, type, values) async {
      final current = values.first;
      final switchFinder = find.byType(AnimatedToggleSwitch<int>);
      const width = 500.0;

      await tester.pumpWidget(TestWrapper(
          child: SizedBox(
              width: width,
              child: buildSwitch(
                current: current,
              ))));

      expect(tester.getSize(switchFinder).width, width);
    },
  );

  defaultTestAllSwitches(
    'Switch expands its size when spacing is set to infinite',
    (tester, buildSwitch, type, values) async {
      final current = values.first;
      final switchFinder = find.byType(AnimatedToggleSwitch<int>);
      const width = 500.0;

      await tester.pumpWidget(Center(
        child: SizedBox(
            width: width,
            child: TestWrapper(
              child: buildSwitch(
                current: current,
                spacing: double.infinity,
              ),
            )),
      ));
      expect(tester.getSize(switchFinder).width, width);
    },
  );

  defaultTestAllSwitches(
    'Switch expands its size when indicatorSize.width is set to infinite',
    (tester, buildSwitch, type, values) async {
      final current = values.first;
      final switchFinder = find.byType(AnimatedToggleSwitch<int>);
      const width = 500.0;

      await tester.pumpWidget(Center(
        child: SizedBox(
            width: width,
            child: TestWrapper(
              child: buildSwitch(
                current: current,
                indicatorSize: Size.infinite,
              ),
            )),
      ));
      expect(tester.getSize(switchFinder).width, width);
    },
  );

  defaultTestAllSwitches(
    'Switch throws error when two of spacing, indicatorSize.width and constraints are infinite',
    (tester, buildSwitch, type, values) async {
      final current = values.first;
      const width = 500.0;

      await tester.pumpWidget(Center(
        child: SizedBox(
            width: width,
            child: TestWrapper(
              child: buildSwitch(
                current: current,
                indicatorSize: Size.infinite,
                spacing: double.infinity,
              ),
            )),
      ));
      expect(tester.takeException(), isAssertionError);

      await tester.pumpWidget(TestWrapper(
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            buildSwitch(
              current: current,
              spacing: double.infinity,
            ),
          ],
        ),
      ));
      expect(tester.takeException(), isAssertionError);

      await tester.pumpWidget(TestWrapper(
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            buildSwitch(
              current: current,
              indicatorSize: Size.infinite,
            ),
          ],
        ),
      ));
      expect(tester.takeException(), isAssertionError);
    },
  );
}

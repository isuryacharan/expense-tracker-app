import 'dart:math';

import 'package:expense_tracker/ui/app_icons.dart';
import 'package:expense_tracker/ui/app_theme.dart';
import 'package:expense_tracker/ui/bubble_field.dart';
import 'package:expense_tracker/ui/bubble_painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('bubbleRadii', () {
    List<double> radii(List<int> weights) =>
        bubbleRadii(weights, area: 60000, smallest: 25, largest: 80);

    test('grow with the amount, within the limits', () {
      final result = radii([500000, 100000, 20000, 0, -300]);
      expect(result, orderedEquals(<double>[...result]..sort((a, b) => b.compareTo(a))));
      expect(result.first, lessThanOrEqualTo(80));
      expect(result[3], 25);
      expect(result[4], 25);
    });

    test('fill the area without going over it', () {
      final result = radii([for (var i = 1; i <= 12; i++) i * 10000]);
      final used = result.fold<double>(0, (sum, r) => sum + pi * r * r);
      expect(used, inInclusiveRange(55000, 60001));
    });

    test('nothing at all', () {
      expect(radii([]), isEmpty);
      expect(radii([0]), [25]);
    });
  });

  test('a light has faded out when another takes its place', () {
    List<double> strengths(double ninth) => [
      for (final light in brightestLights([
        for (final strength in [1.0, 0.9, 0.8, 0.7, 0.6, 0.5, 0.45, 0.4, ninth])
          (direction: const Offset(1, 0), strength: strength, color: Colors.red),
      ]))
        light.strength,
    ];
    expect(strengths(0), hasLength(8));
    expect(strengths(0.3999).last, closeTo(0, 0.001));
    // Just after the swap, the sum is still the same.
    double sum(double ninth) => strengths(ninth).fold(0, (a, b) => a + b);
    expect(sum(0.4001), closeTo(sum(0.3999), 0.002));
  });

  testWidgets('come to rest, open on a tap, and can be thrown', (tester) async {
    final opened = <Object?>[];
    Widget field(int count) => MaterialApp(
      theme: appTheme(Brightness.dark),
      home: Center(
        child: SizedBox(
          width: 360,
          height: 420,
          child: BubbleField(
            bubbles: [
              for (var i = 0; i < count; i++)
                BubbleData(
                  id: i,
                  name: 'Name $i',
                  amount: '₹${i + 1}',
                  label: 'Name $i',
                  icon: AppIcons.basket,
                  color: Colors.teal,
                  weight: (i + 1) * 10000,
                ),
            ],
            onOpen: (bubble, _, _) => opened.add(bubble.id),
          ),
        ),
      ),
    );
    await tester.pumpWidget(field(8));
    // Throws if they never stop.
    await tester.pumpAndSettle();

    await tester.tap(find.text('₹8'));
    await tester.pumpAndSettle();
    expect(opened, [7]);

    final before = tester.getCenter(find.text('₹8'));
    await tester.fling(find.text('₹8'), const Offset(90, 120), 900);
    await tester.pump(const Duration(milliseconds: 32));
    expect(tester.getCenter(find.text('₹8')), isNot(before));
    await tester.pumpAndSettle();
    expect(opened, [7]);

    // Those that leave shrink away, and are then removed.
    await tester.pumpWidget(field(2));
    await tester.pumpAndSettle();
    expect(find.text('₹8'), findsNothing);
    expect(find.text('₹2'), findsOneWidget);
  });
}

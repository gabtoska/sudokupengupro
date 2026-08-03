import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudokupengupro/widgets/penguin_face.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('shows the message text', (tester) async {
    await tester.pumpWidget(_wrap(
      const PenguinFace(mood: PenguinMood.happy, message: 'Nice one!'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Nice one!'), findsOneWidget);
  });

  testWidgets('penguin keeps its footprint so siblings never move',
      (tester) async {
    Widget statusRow({String? message}) => _wrap(Row(
          children: [
            PenguinFace(mood: PenguinMood.happy, message: message, size: 64),
            const SizedBox(width: 8),
            const Expanded(child: Text('Mistakes')),
            const Expanded(child: Text('Moves')),
            const Expanded(child: Text('Hints')),
          ],
        ));

    await tester.pumpWidget(statusRow());
    await tester.pumpAndSettle();
    final quietChip = tester.getRect(find.text('Mistakes'));
    final quietFace = tester.getRect(find.byType(PenguinFace));

    await tester.pumpWidget(statusRow(message: 'Try again!'));
    await tester.pumpAndSettle();

    // The bubble floats in the Overlay: chips keep their exact position and
    // the penguin keeps its 64px box. Previously the chips were hidden.
    expect(find.text('Try again!'), findsOneWidget);
    expect(find.text('Mistakes'), findsOneWidget);
    expect(tester.getRect(find.text('Mistakes')), quietChip);
    expect(tester.getRect(find.byType(PenguinFace)), quietFace);
    expect(quietFace.width, 64);
  });

  testWidgets('bubble floats above the penguin with its tail at the beak',
      (tester) async {
    await tester.pumpWidget(_wrap(
      const Align(
        // Centred vertically so there is room above for the bubble.
        alignment: Alignment.centerLeft,
        child: PenguinFace(mood: PenguinMood.happy, message: 'Hello', size: 64),
      ),
    ));
    await tester.pumpAndSettle();
    final face = tester.getRect(find.byType(PenguinFace));
    final bubble = tester.getRect(find.text('Hello'));

    // The cloud sits above the beak, not below it.
    expect(bubble.bottom, lessThan(face.center.dy));
    // Tail leans right of the penguin's left edge, so it points back at the beak.
    expect(bubble.left, greaterThan(face.left));
  });

  testWidgets('clears the message when the parent clears it, even for a '
      'neutral mood', (tester) async {
    await tester.pumpWidget(_wrap(
      const PenguinFace(mood: PenguinMood.neutral, message: 'Keep going!'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Keep going!'), findsOneWidget);

    await tester.pumpWidget(_wrap(
      const PenguinFace(mood: PenguinMood.neutral),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Keep going!'), findsNothing);
  });

  testWidgets('no overflow when the message is long', (tester) async {
    await tester.pumpWidget(_wrap(
      Row(
        children: [
          const PenguinFace(
            mood: PenguinMood.happy,
            message: 'That was a really long encouraging sentence to squeeze!',
          ),
        ],
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

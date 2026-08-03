import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudokupengupro/widgets/penguin_face.dart';

/// Mirrors GameScreen's wiring: a StatefulWidget that reacts to provider
/// changes via listenManual. The original code hung this off didUpdateWidget,
/// which never fires on provider-only changes, so no message ever appeared.
class _Counter extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state = state + 1;
}

final counterProvider = NotifierProvider<_Counter, int>(_Counter.new);

class _Reactor extends ConsumerStatefulWidget {
  const _Reactor();
  @override
  ConsumerState<_Reactor> createState() => _ReactorState();
}

class _ReactorState extends ConsumerState<_Reactor> {
  String? _message;

  @override
  void initState() {
    super.initState();
    ref.listenManual(counterProvider, (previous, next) {
      if (mounted) setState(() => _message = 'Move $next!');
    });
  }

  @override
  Widget build(BuildContext context) =>
      PenguinFace(mood: PenguinMood.happy, message: _message);
}

void main() {
  testWidgets('a provider change reaches the penguin bubble', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: Scaffold(body: _Reactor())),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('Move'), findsNothing);

    // Simulate playing a move.
    container.read(counterProvider.notifier).bump();
    await tester.pumpAndSettle();
    expect(find.text('Move 1!'), findsOneWidget);
  });
}

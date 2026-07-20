import 'package:flutter/material.dart';

class NumberPad extends StatelessWidget {
  final List<int> remainingCounts;
  final bool notesMode;
  final ValueChanged<int> onNumberTap;

  const NumberPad({
    super.key,
    required this.remainingCounts,
    required this.notesMode,
    required this.onNumberTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    return SizedBox(
      height: 56,
      child: Row(
        children: List.generate(9, (i) {
          final number = i + 1;
          final remaining = remainingCounts[i];
          final isComplete = remaining == 0;

          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: i == 0 ? 0 : 4),
              child: Semantics(
                label: 'Number $number, ${isComplete ? "complete" : "$remaining remaining"}',
                button: true,
                child: Material(
                  color: isComplete
                      ? (brightness == Brightness.light
                          ? const Color(0xFFE8F0FE)
                          : const Color(0xFF2A3A4E))
                      : theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                  elevation: isComplete ? 0 : 2,
                  shadowColor: theme.colorScheme.primary.withValues(alpha:0.2),
                  child: InkWell(
                    onTap: isComplete ? null : () => onNumberTap(number),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$number',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: isComplete
                                  ? theme.colorScheme.primary.withValues(alpha:0.4)
                                  : Colors.white,
                            ),
                          ),
                          if (!notesMode && !isComplete)
                            Text(
                              '$remaining',
                              style: TextStyle(
                                fontSize: 9,
                                color: Colors.white.withValues(alpha:0.7),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

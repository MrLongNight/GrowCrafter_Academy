import 'package:material_ui/material_ui.dart';

/// Compact, dismissible first-session checklist owned by the game save.
class FirstGrowChecklist extends StatelessWidget {
  const FirstGrowChecklist({
    required this.title,
    required this.steps,
    required this.completed,
    required this.hideLabel,
    required this.onToggle,
    required this.onHide,
    super.key,
  }) : assert(steps.length == 5),
       assert(completed.length == 5);

  final String title;
  final List<String> steps;
  final List<bool> completed;
  final String hideLabel;
  final ValueChanged<int> onToggle;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.96),
    elevation: 4,
    borderRadius: BorderRadius.circular(14),
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              IconButton(
                key: const Key('first-grow-hide'),
                tooltip: hideLabel,
                onPressed: onHide,
                icon: const Icon(Icons.close, size: 18),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          for (var index = 0; index < steps.length; index++)
            CheckboxListTile(
              key: Key('first-grow-step-$index'),
              value: completed[index],
              onChanged: (_) => onToggle(index),
              title: Text(steps[index]),
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
            ),
        ],
      ),
    ),
  );
}

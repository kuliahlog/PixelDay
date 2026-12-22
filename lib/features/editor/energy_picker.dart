import 'package:material_ui/material_ui.dart';

class EnergyPicker extends StatelessWidget {
  const EnergyPicker({super.key, required this.value, required this.onChanged});

  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (int i = 1; i <= 5; i++)
        Semantics(
          selected: value == i,
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.all(8),
              backgroundColor: value == i
                  ? null
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              foregroundColor: value == i
                  ? null
                  : Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: () => onChanged(i),
            child: Text('$i', semanticsLabel: 'Energi $i dari 5'),
          ),
        ),
    ],
  );
}

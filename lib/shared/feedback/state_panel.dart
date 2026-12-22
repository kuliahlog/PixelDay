import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/shared/feedback/async_button.dart';

class StatePanel extends StatelessWidget {
  const StatePanel({
    super.key,
    required this.message,
    this.loading = false,
    this.actionLabel = 'Coba lagi',
    this.onAction,
  });

  final String message;
  final bool loading;
  final String actionLabel;
  final Future<void> Function()? onAction;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(PixelDaySpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading) ...[
              const CircularProgressIndicator(),
              const SizedBox(height: PixelDaySpacing.md),
            ],
            Semantics(
              liveRegion: true,
              child: Text(message, textAlign: TextAlign.center),
            ),
            if (!loading && onAction != null) ...[
              const SizedBox(height: PixelDaySpacing.md),
              AsyncButton(label: actionLabel, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}

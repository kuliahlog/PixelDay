import 'package:material_ui/material_ui.dart';

class AsyncButton extends StatefulWidget {
  const AsyncButton({super.key, required this.label, required this.onPressed});

  final String label;
  final Future<void> Function()? onPressed;

  @override
  State<AsyncButton> createState() => _AsyncButtonState();
}

class _AsyncButtonState extends State<AsyncButton> {
  bool _busy = false;

  Future<void> _run() async {
    final action = widget.onPressed;
    if (_busy || action == null) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: _busy || widget.onPressed == null ? null : _run,
      child: _busy
          ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                semanticsLabel: '${widget.label}, sedang diproses',
              ),
            )
          : Text(widget.label, textAlign: TextAlign.center),
    );
  }
}

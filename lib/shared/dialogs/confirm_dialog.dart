import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/theme.dart';

/// Menampilkan dialog konfirmasi bersama.
/// Menutup dialog lewat tombol kembali atau ketukan di luar selalu menghasilkan `false`.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Ya',
  String cancelLabel = 'Batal',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => ConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      destructive: destructive,
    ),
  );
  return result ?? false;
}

class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel = 'Ya',
    this.cancelLabel = 'Batal',
    this.destructive = false,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.all(PixelDaySpacing.lg),
      title: Text(title, style: textTheme.titleLarge),
      content: Text(message, style: textTheme.bodyLarge),
      actionsPadding: const EdgeInsets.fromLTRB(
        PixelDaySpacing.lg,
        0,
        PixelDaySpacing.lg,
        PixelDaySpacing.lg,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: PixelDayColors.error,
                  foregroundColor: PixelDayColors.onPrimary,
                )
              : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}

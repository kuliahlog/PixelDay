import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/features/editor/energy_picker.dart';
import 'package:pixelday/features/editor/mood_picker.dart';
import 'package:pixelday/features/editor/validators.dart';
import 'package:pixelday/shared/dates/date_label.dart';
import 'package:pixelday/shared/feedback/async_button.dart';

class JournalForm extends StatefulWidget {
  const JournalForm({
    super.key,
    required this.date,
    required this.today,
    required this.initial,
    required this.onDirty,
    required this.onSave,
    required this.locked,
    this.feedback,
  });

  final String date;
  final DateTime today;
  final JournalDraft? initial;
  final ValueChanged<bool> onDirty;
  final Future<void> Function(JournalDraft) onSave;
  final bool locked;
  final Widget? feedback;

  @override
  State<JournalForm> createState() => _JournalFormState();
}

class _JournalFormState extends State<JournalForm> {
  final _form = GlobalKey<FormState>();
  final _focus = <String, FocusNode>{};
  FocusNode _node(String label) =>
      _focus.putIfAbsent(label, () => FocusNode(debugLabel: label));

  @override
  void dispose() {
    for (final node in _focus.values) {
      node.dispose();
    }
    super.dispose();
  }

  late String _date = widget.initial?.entryDate ?? widget.date;
  late String? _mood = widget.initial?.mood;
  late int? _energy = widget.initial?.energy;
  late String _title = widget.initial?.title ?? '';
  late String _body = widget.initial?.body ?? '';
  late String _activity = widget.initial?.activity ?? '';

  void _changed() {
    final old = widget.initial;
    widget.onDirty(
      _date != (old?.entryDate ?? widget.date) ||
          _mood != old?.mood ||
          _energy != old?.energy ||
          _title != (old?.title ?? '') ||
          _body != (old?.body ?? '') ||
          _activity != (old?.activity ?? ''),
    );
  }

  Future<void> _submit() async {
    final invalid = _form.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      final first = invalid.first;
      final key = first.widget.key! as ValueKey<String>;
      _node(key.value).requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!first.mounted) return;
        Scrollable.ensureVisible(first.context, alignment: 0.1);
      });
      return;
    }
    FocusScope.of(context).unfocus();
    await widget.onSave(
      JournalDraft(
        entryDate: _date,
        mood: _mood!,
        title: _title,
        body: _body,
        activity: _activity,
        energy: _energy!,
      ),
    );
  }

  Future<void> _pickDate(FormFieldState<String> field) async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(1),
      lastDate: widget.today,
      currentDate: widget.today,
      initialDate: Validators.date(_date, widget.today) == null
          ? parseEntryDate(_date)
          : widget.today,
      helpText: 'Tanggal jurnal',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (!mounted || picked == null) return;
    _date = formatEntryDate(picked);
    field.didChange(_date);
    _changed();
  }

  Widget _picker<T>(
    String label,
    T? initial,
    FormFieldValidator<T> validator,
    Widget Function(FormFieldState<T>) build,
  ) {
    return FormField<T>(
      key: ValueKey(label),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      initialValue: initial,
      validator: validator,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Focus(focusNode: _node(label), child: build(field)),
          if (field.errorText case final error?)
            Text(error, style: const TextStyle(color: PixelDayColors.error)),
        ],
      ),
    );
  }

  Widget _text(
    String label,
    String initial,
    FormFieldValidator<String> validate,
    ValueChanged<String> update, {
    bool multiline = false,
  }) {
    return TextFormField(
      key: ValueKey(label),
      focusNode: _node(label),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      initialValue: initial,
      validator: validate,
      onChanged: (text) {
        update(text);
        _changed();
      },
      minLines: multiline ? 3 : 1,
      maxLines: multiline ? 6 : 1,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: PixelDayColors.surface,
        alignLabelWithHint: true,
        errorMaxLines: 3,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: AbsorbPointer(
            absorbing: widget.locked,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 20,
                  children: [
                    _picker<String>(
                      'Tanggal',
                      _date,
                      (date) => Validators.date(date, widget.today),
                      (field) => OutlinedButton.icon(
                        onPressed: () => _pickDate(field),
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: Text(
                          Validators.date(_date, widget.today) == null
                              ? dateLabel(_date)
                              : 'Pilih tanggal',
                        ),
                      ),
                    ),
                    _picker<String>(
                      'Bagaimana harimu?',
                      _mood,
                      Validators.mood,
                      (field) => MoodPicker(
                        value: _mood,
                        onChanged: (mood) {
                          _mood = mood;
                          field.didChange(mood);
                          _changed();
                        },
                      ),
                    ),
                    _text('Judul', _title, Validators.title, (v) => _title = v),
                    _text(
                      'Cerita',
                      _body,
                      Validators.body,
                      (v) => _body = v,
                      multiline: true,
                    ),
                    _text(
                      'Aktivitas',
                      _activity,
                      Validators.activity,
                      (v) => _activity = v,
                    ),
                    _picker<int>(
                      'Energi · 1 rendah, 5 tinggi',
                      _energy,
                      Validators.energy,
                      (field) => EnergyPicker(
                        value: _energy,
                        onChanged: (energy) {
                          _energy = energy;
                          field.didChange(energy);
                          _changed();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (widget.feedback != null) widget.feedback!,
        if (!widget.locked || widget.feedback == null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: AsyncButton(
              label: 'Simpan',
              onPressed: widget.locked ? null : _submit,
            ),
          ),
      ],
    );
  }
}

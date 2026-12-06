import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'planner.dart';

class TaskChange {
  const TaskChange(this.chore);
  final Chore? chore;
}

class TaskEditor extends StatefulWidget {
  const TaskEditor({super.key, this.chore, this.suggestedStart = 540});
  final Chore? chore;
  final int suggestedStart;

  @override
  State<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<TaskEditor> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.chore?.title);
  late final _note = TextEditingController(text: widget.chore?.note);
  late final _duration = TextEditingController(
    text: '${widget.chore?.duration ?? 15}',
  );
  late ChoreKind _kind = widget.chore?.kind ?? ChoreKind.other;
  late int _start = widget.chore?.start ?? widget.suggestedStart;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    _duration.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final chosen = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _start ~/ 60, minute: _start % 60),
      helpText: 'وقت بداية المهمة',
    );
    if (chosen == null || !mounted) return;
    setState(() => _start = chosen.hour * 60 + chosen.minute);
    _form.currentState?.validate();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      TaskChange(
        Chore(
          widget.chore?.id ?? 'task-${DateTime.now().microsecondsSinceEpoch}',
          _title.text.trim(),
          _note.text.trim(),
          _start,
          int.parse(_normalizeDigits(_duration.text)),
          _kind,
          done: widget.chore?.done ?? false,
        ),
      ),
    );
  }

  String _normalizeDigits(String text) {
    const eastern = '٠١٢٣٤٥٦٧٨٩';
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    return text.replaceAllMapped(RegExp('[٠-٩۰-۹]'), (match) {
      final character = match[0]!;
      final arabicIndex = eastern.indexOf(character);
      return (arabicIndex < 0 ? persian.indexOf(character) : arabicIndex)
          .toString();
    });
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف المهمة؟'),
        content: Text('بتنحذف «${widget.chore!.title}» من خطة هذا اليوم.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    Navigator.pop(context, const TaskChange(null));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.chore == null ? 'إضافة مهمة' : 'تعديل المهمة'),
    content: SizedBox(
      width: 410,
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _title,
              maxLength: 55,
              decoration: const InputDecoration(
                labelText: 'اسم المهمة',
                counterText: '',
              ),
              validator: (text) => text == null || text.trim().isEmpty
                  ? 'اكتبي اسم المهمة'
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ChoreKind>(
              initialValue: _kind,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'نوع المهمة'),
              items: ChoreKind.values
                  .map(
                    (kind) =>
                        DropdownMenuItem(value: kind, child: Text(kind.label)),
                  )
                  .toList(),
              onChanged: (kind) {
                if (kind != null) setState(() => _kind = kind);
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickTime,
              icon: const Icon(Icons.schedule, size: 18),
              label: Text('تحديد البداية · ${clockLabel(_start)}'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _duration,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩۰-۹]')),
              ],
              decoration: const InputDecoration(labelText: 'المدة بالدقائق'),
              validator: (text) {
                final minutes = int.tryParse(_normalizeDigits(text ?? ''));
                if (minutes == null || minutes < 1) return 'اكتبي مدة بالدقائق';
                if (_start + minutes > 1440) {
                  return 'خلّي نهاية المهمة في نفس اليوم';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _note,
              maxLength: 140,
              minLines: 1,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'ملاحظة اختيارية',
                counterText: '',
              ),
            ),
          ],
        ),
      ),
    ),
    actions: [
      if (widget.chore != null)
        TextButton(onPressed: _delete, child: const Text('حذف')),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('إلغاء'),
      ),
      FilledButton(onPressed: _submit, child: const Text('حفظ المهمة')),
    ],
  );
}

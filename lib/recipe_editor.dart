import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as raster;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'dashboard.dart';
import 'planner.dart';
import 'recipe.dart';

class RecipeChange {
  const RecipeChange(this.recipe);

  final Recipe? recipe;
}

class RecipeEditor extends StatefulWidget {
  const RecipeEditor({super.key, this.recipe});

  final Recipe? recipe;

  @override
  State<RecipeEditor> createState() => _RecipeEditorState();
}

class _StepDraft {
  _StepDraft(this.id, [this.instructions = '']);

  final String id;
  String instructions;
}

class _RecipeEditorState extends State<RecipeEditor> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.recipe?.title);
  late final _ingredients = TextEditingController(
    text: widget.recipe?.ingredients,
  );
  late final _photos = [...?widget.recipe?.photos];
  late final _steps =
      widget.recipe?.steps
          .map((step) => _StepDraft(step.id, step.instructions))
          .toList() ??
      [_newStep()];
  final _draftId = DateTime.now().microsecondsSinceEpoch;
  int _nextStep = 0;
  bool _loadingPhoto = false;
  String? _photoError;

  _StepDraft _newStep() => _StepDraft('step-$_draftId-${_nextStep++}');

  @override
  void dispose() {
    _title.dispose();
    _ingredients.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    setState(() {
      _loadingPhoto = true;
      _photoError = null;
    });
    try {
      final selected = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 900,
        maxHeight: 900,
        imageQuality: 80,
      );
      if (selected == null || !mounted) return;
      final photo = await compute(_compressPhoto, await selected.readAsBytes());
      if (!mounted) return;
      setState(() => _photos.add(photo));
    } catch (_) {
      if (mounted) {
        setState(
          () => _photoError = 'تعذّر فتح الصورة. جرّبي صورة بصيغة JPG أو PNG.',
        );
      }
    } finally {
      if (mounted) setState(() => _loadingPhoto = false);
    }
  }

  void _moveStep(int from, int to) {
    setState(() => _steps.insert(to, _steps.removeAt(from)));
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      RecipeChange(
        Recipe(
          id: widget.recipe?.id ?? 'recipe-$_draftId',
          title: _title.text.trim(),
          ingredients: _ingredients.text.trim(),
          steps: [
            for (final step in _steps)
              RecipeStep(step.id, step.instructions.trim()),
          ],
          photos: List.unmodifiable(_photos),
        ),
      ),
    );
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الوصفة؟'),
        content: Text(
          'بتنحذف «${widget.recipe!.title}» من وصفاتك وخطط الأيام.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف الوصفة'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.pop(context, const RecipeChange(null));
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.recipe == null ? 'إضافة وصفة' : 'تعديل الوصفة'),
    content: SizedBox(
      width: 470,
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _title,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'اسم الطبخة'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'اكتبي اسم الطبخة'
                  : null,
            ),
            const SizedBox(height: 13),
            TextFormField(
              controller: _ingredients,
              minLines: 2,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'المقادير أو ملاحظات (اختياري)',
              ),
            ),
            const SizedBox(height: 16),
            Text('صور الطبخة', style: type(13, weight: FontWeight.w700)),
            const SizedBox(height: 5),
            if (_photos.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (index, photo) in _photos.indexed)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.memory(
                            photo,
                            width: 74,
                            height: 68,
                            fit: BoxFit.cover,
                          ),
                        ),
                        PositionedDirectional(
                          top: 0,
                          end: 0,
                          child: IconButton(
                            onPressed: () =>
                                setState(() => _photos.removeAt(index)),
                            tooltip: 'حذف الصورة ${arabicNumber(index + 1)}',
                            icon: const Icon(Icons.close_rounded, size: 15),
                            style: IconButton.styleFrom(
                              backgroundColor: Palette.paper,
                              foregroundColor: Palette.accent,
                              minimumSize: const Size(28, 28),
                              padding: EdgeInsets.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: _loadingPhoto ? null : _pickPhoto,
                icon: const Icon(Icons.add_a_photo_outlined, size: 17),
                label: Text(
                  _loadingPhoto ? 'جاري تجهيز الصورة…' : 'إضافة صورة من جهازي',
                ),
              ),
            ),
            if (_photoError != null)
              Text(
                _photoError!,
                style: type(11, color: Theme.of(context).colorScheme.error),
              ),
            const SizedBox(height: 13),
            Text('خطوات الطبخ', style: type(13, weight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (final (index, step) in _steps.indexed)
              Padding(
                key: ValueKey(step.id),
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  children: [
                    TextFormField(
                      initialValue: step.instructions,
                      onChanged: (value) => step.instructions = value,
                      minLines: 2,
                      maxLines: 5,
                      decoration: InputDecoration(
                        labelText: 'الخطوة ${arabicNumber(index + 1)}',
                        hintText: 'اكتبي اللي بتسوينه في هذه الخطوة',
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'اكتبي تفاصيل الخطوة'
                          : null,
                    ),
                    if (_steps.length > 1)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            onPressed: index == 0
                                ? null
                                : () => _moveStep(index, index - 1),
                            tooltip: 'رفع الخطوة ${arabicNumber(index + 1)}',
                            icon: const Icon(
                              Icons.arrow_upward_rounded,
                              size: 17,
                            ),
                          ),
                          IconButton(
                            onPressed: index == _steps.length - 1
                                ? null
                                : () => _moveStep(index, index + 1),
                            tooltip: 'تنزيل الخطوة ${arabicNumber(index + 1)}',
                            icon: const Icon(
                              Icons.arrow_downward_rounded,
                              size: 17,
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                setState(() => _steps.removeAt(index)),
                            tooltip: 'حذف الخطوة ${arabicNumber(index + 1)}',
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => setState(() => _steps.add(_newStep())),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text('إضافة خطوة'),
              ),
            ),
          ],
        ),
      ),
    ),
    actions: [
      if (widget.recipe != null)
        TextButton(onPressed: _delete, child: const Text('حذف الوصفة')),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('إلغاء'),
      ),
      FilledButton(
        onPressed: _loadingPhoto ? null : _save,
        child: const Text('حفظ الوصفة'),
      ),
    ],
  );
}

Uint8List _compressPhoto(Uint8List bytes) {
  final decoded = raster.decodeImage(bytes);
  if (decoded == null) throw const FormatException('Unsupported image');
  final original = raster.bakeOrientation(decoded);
  const maxSide = 680;
  final longest = original.width > original.height
      ? original.width
      : original.height;
  final image = longest <= maxSide
      ? original
      : raster.copyResize(
          original,
          width: original.width >= original.height ? maxSide : null,
          height: original.height > original.width ? maxSide : null,
        );
  return raster.encodeJpg(image, quality: 75);
}

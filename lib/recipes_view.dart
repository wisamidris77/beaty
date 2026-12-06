import 'package:material_ui/material_ui.dart';

import 'dashboard.dart';
import 'planner.dart';
import 'recipe.dart';

class RecipeSummary extends StatelessWidget {
  const RecipeSummary({
    super.key,
    required this.selected,
    required this.completedSteps,
    required this.hasRecipes,
    required this.onAdd,
    required this.onBrowse,
    required this.onOpen,
  });

  final Recipe? selected;
  final Set<String> completedSteps;
  final bool hasRecipes;
  final VoidCallback onAdd;
  final VoidCallback onBrowse;
  final ValueChanged<Recipe> onOpen;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SectionHeading(
        'طبخة اليوم',
        'اختاريها من وصفاتك',
        icon: Icons.restaurant_menu_rounded,
        tint: Palette.pink,
        color: Palette.clay,
      ),
      const SizedBox(height: 14),
      if (selected case final recipe?) ...[
        _RecipeCard(
          recipe: recipe,
          selected: true,
          compact: true,
          progress:
              '${arabicNumber(recipe.steps.where((step) => completedSteps.contains(step.id)).length)} من ${arabicNumber(recipe.steps.length)} خطوات',
          onOpen: () => onOpen(recipe),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: onBrowse,
            child: const Text('اختيار وصفة ثانية'),
          ),
        ),
      ] else
        _RecipeEmpty(
          text: hasRecipes
              ? 'اختاري وش بتطبخين لهذا اليوم.'
              : 'اكتبي أول وصفة بخطواتك وصورك.',
          action: hasRecipes ? 'اختيار من وصفاتي' : 'إضافة وصفة',
          icon: hasRecipes ? Icons.menu_book_rounded : Icons.add_rounded,
          onPressed: hasRecipes ? onBrowse : onAdd,
        ),
    ],
  );
}

class RecipesPage extends StatefulWidget {
  const RecipesPage({
    super.key,
    required this.recipes,
    required this.selectedId,
    required this.onAdd,
    required this.onOpen,
  });

  final List<Recipe> recipes;
  final String? selectedId;
  final VoidCallback onAdd;
  final ValueChanged<Recipe> onOpen;

  @override
  State<RecipesPage> createState() => _RecipesPageState();
}

class _RecipesPageState extends State<RecipesPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final recipes = widget.recipes;
      final query = _search.text.trim().toLowerCase();
      final matches = recipes.where(
        (recipe) =>
            recipe.title.toLowerCase().contains(query) ||
            recipe.ingredients.toLowerCase().contains(query),
      );
      final width = constraints.maxWidth;
      final columns = width >= 840
          ? 3
          : width >= 545
          ? 2
          : 1;
      const gap = 14.0;
      final cardWidth = (width - gap * (columns - 1)) / columns;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeading(
            'دفتر وصفاتي',
            'صور ومقادير وخطوات من مطبخك',
            icon: Icons.menu_book_rounded,
            tint: Palette.pink,
            color: Palette.clay,
            action: recipes.isEmpty
                ? null
                : FilledButton.icon(
                    onPressed: widget.onAdd,
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label: const Text('إضافة وصفة'),
                  ),
          ),
          const SizedBox(height: 16),
          if (recipes.isEmpty)
            _RecipeEmpty(
              text: 'دفتر الوصفات فاضي. أضيفي طبختك الأولى.',
              icon: Icons.edit_note_rounded,
              action: 'إضافة وصفة',
              onPressed: widget.onAdd,
            )
          else ...[
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'ابحثي في وصفاتك',
                prefixIcon: const Icon(Icons.search_rounded, size: 19),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded, size: 17),
                        tooltip: 'مسح البحث',
                        onPressed: () => setState(_search.clear),
                      ),
                fillColor: Palette.paper,
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            if (matches.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'ما لقينا وصفة بهذا البحث.',
                  style: type(12, color: Palette.muted),
                ),
              )
            else
              Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final recipe in matches)
                    SizedBox(
                      width: cardWidth,
                      child: _RecipeCard(
                        recipe: recipe,
                        selected: recipe.id == widget.selectedId,
                        onOpen: () => widget.onOpen(recipe),
                      ),
                    ),
                ],
              ),
          ],
        ],
      );
    },
  );
}

class _RecipeEmpty extends StatelessWidget {
  const _RecipeEmpty({
    required this.text,
    required this.action,
    required this.icon,
    required this.onPressed,
  });

  final String text;
  final String action;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(17),
    decoration: panel(
      color: const Color(0xFFFFF9F4),
      border: const Color(0xFFF0E4D9),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const IconTile(
              Icons.soup_kitchen_outlined,
              tint: Palette.pink,
              color: Palette.clay,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text, style: type(12, weight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 16),
          label: Text(action),
        ),
      ],
    ),
  );
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({
    required this.recipe,
    required this.selected,
    required this.onOpen,
    this.compact = false,
    this.progress,
  });

  final Recipe recipe;
  final bool selected;
  final VoidCallback onOpen;
  final bool compact;
  final String? progress;

  @override
  Widget build(BuildContext context) => Container(
    decoration: panel(
      radius: 16,
      border: selected ? const Color(0xFFCBD4C2) : Palette.line,
    ),
    clipBehavior: Clip.antiAlias,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (recipe.photos.isNotEmpty)
              Image.memory(
                recipe.photos.first,
                height: compact ? 110 : 158,
                width: double.infinity,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  if (recipe.photos.isEmpty) ...[
                    const IconTile(
                      Icons.soup_kitchen_outlined,
                      tint: Palette.pink,
                      color: Palette.clay,
                    ),
                    const SizedBox(width: 9),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.title,
                          style: type(14, weight: FontWeight.w800),
                        ),
                        Text(
                          progress ??
                              (selected
                                  ? 'مختارة لهذا اليوم'
                                  : 'عدد الخطوات · ${arabicNumber(recipe.steps.length)}'),
                          style: type(
                            10,
                            color: selected ? Palette.green : Palette.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Icon(
                    Icons.chevron_left_rounded,
                    color: Palette.accent,
                    size: 17,
                    textDirection: TextDirection.ltr,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class RecipeDetails extends StatefulWidget {
  const RecipeDetails({
    super.key,
    required this.recipe,
    required this.selected,
    required this.completed,
    required this.onSelect,
    required this.onProgress,
  });

  final Recipe recipe;
  final bool selected;
  final Set<String> completed;
  final ValueChanged<bool> onSelect;
  final ValueChanged<Set<String>> onProgress;

  @override
  State<RecipeDetails> createState() => _RecipeDetailsState();
}

class _RecipeDetailsState extends State<RecipeDetails> {
  late bool _selected = widget.selected;
  late final _completed = {...widget.completed};
  int _visiblePhoto = 0;

  void _toggleStep(String id, bool done) {
    setState(() {
      if (done) {
        _completed.add(id);
      } else {
        _completed.remove(id);
      }
    });
    widget.onProgress(Set.of(_completed));
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final completed = recipe.steps
        .where((step) => _completed.contains(step.id))
        .length;
    return AlertDialog(
      scrollable: true,
      title: Text(recipe.title),
      content: SizedBox(
        width: 470,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (recipe.photos.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Image.memory(
                  recipe.photos[_visiblePhoto],
                  height: 164,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  semanticLabel: 'صورة ${recipe.title}',
                ),
              ),
              if (recipe.photos.length > 1) ...[
                const SizedBox(height: 7),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final (index, photo) in recipe.photos.indexed)
                      Semantics(
                        button: true,
                        selected: index == _visiblePhoto,
                        label: 'عرض الصورة ${arabicNumber(index + 1)}',
                        child: InkWell(
                          onTap: () => setState(() => _visiblePhoto = index),
                          borderRadius: BorderRadius.circular(8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.memory(
                              photo,
                              height: 42,
                              width: 54,
                              fit: BoxFit.cover,
                              excludeFromSemantics: true,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
            ],
            if (recipe.ingredients.isNotEmpty) ...[
              Text(
                'المقادير والملاحظات',
                style: type(13, weight: FontWeight.w700),
              ),
              const SizedBox(height: 5),
              Text(recipe.ingredients, style: type(12, color: Palette.muted)),
              const SizedBox(height: 14),
            ],
            Row(
              children: [
                Expanded(
                  child: Text(
                    'الخطوات',
                    style: type(13, weight: FontWeight.w700),
                  ),
                ),
                Text(
                  '${arabicNumber(completed)} من ${arabicNumber(recipe.steps.length)}',
                  style: type(
                    11,
                    color: Palette.green,
                    weight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (final (index, step) in recipe.steps.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Material(
                  color: _completed.contains(step.id)
                      ? Palette.sage
                      : Palette.paper,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                    side: const BorderSide(color: Palette.line),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: CheckboxListTile(
                    value: _completed.contains(step.id),
                    onChanged: (value) => _toggleStep(step.id, value ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    title: Text(
                      'الخطوة ${arabicNumber(index + 1)}',
                      style: type(
                        10,
                        weight: FontWeight.w700,
                        color: Palette.muted,
                      ),
                    ),
                    subtitle: Text(step.instructions, style: type(12)),
                  ),
                ),
              ),
            const SizedBox(height: 4),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: () {
                  setState(() => _selected = !_selected);
                  widget.onSelect(_selected);
                },
                icon: Icon(
                  _selected
                      ? Icons.check_circle_outline_rounded
                      : Icons.add_rounded,
                  size: 17,
                ),
                label: Text(
                  _selected ? 'إزالة من خطة هذا اليوم' : 'اختيارها لطبخة اليوم',
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('تعديل الوصفة'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('تم'),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dashboard.dart';
import 'planner.dart';
import 'recipe.dart';
import 'recipe_editor.dart';
import 'recipes_view.dart';
import 'task_editor.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(BaytiApp(store: PlanStore(preferences)));
}

class BaytiApp extends StatelessWidget {
  const BaytiApp({super.key, required this.store});

  final PlanStore store;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'beaty',
    debugShowCheckedModeBanner: false,
    locale: const Locale('ar', 'SA'),
    supportedLocales: const [Locale('ar', 'SA')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: Palette.font,
      scaffoldBackgroundColor: Palette.canvas,
      colorScheme: ColorScheme.fromSeed(seedColor: Palette.accent).copyWith(
        primary: Palette.accent,
        onPrimary: Colors.white,
        surface: Palette.paper,
        onSurface: Palette.ink,
        outline: Palette.line,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          minimumSize: const Size(0, 36),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: type(12, weight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: type(12, weight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          textStyle: type(12, weight: FontWeight.w600),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Palette.paper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Palette.canvas,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
      ),
    ),
    home: PlannerHome(store: store),
  );
}

class PlannerHome extends StatefulWidget {
  const PlannerHome({super.key, required this.store});
  final PlanStore store;

  @override
  State<PlannerHome> createState() => _PlannerHomeState();
}

class _PlannerHomeState extends State<PlannerHome> {
  late DateTime _date = DateUtils.dateOnly(DateTime.now());
  late DayPlan _plan = widget.store.read(_date);
  late List<Recipe> _recipes = widget.store.readRecipes();
  final _scroll = ScrollController();
  int _tab = 0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _selectTab(int tab) {
    if (tab == _tab) return;
    setState(() => _tab = tab);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _save(DayPlan plan) async {
    final date = _date;
    setState(() => _plan = plan);
    try {
      if (await widget.store.save(date, plan)) return;
    } catch (_) {
      // Keep the current edits on screen if local storage is unavailable.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تعذّر حفظ التغيير على الجهاز.')),
    );
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(today.year - 3),
      lastDate: DateTime(today.year + 3, 12, 31),
      helpText: 'اختاري يوم الخطة',
      confirmText: 'عرض الخطة',
    );
    if (date == null || !mounted) return;
    _selectDate(date);
  }

  void _selectDate(DateTime date) {
    if (DateUtils.isSameDay(date, _date)) return;
    setState(() {
      _date = date;
      _plan = widget.store.read(date);
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _edit([Chore? chore]) async {
    final lastEnd = _plan.chores.fold(
      0,
      (latest, task) => task.end > latest ? task.end : latest,
    );
    final change = await showDialog<TaskChange>(
      context: context,
      builder: (_) => TaskEditor(
        chore: chore,
        suggestedStart: lastEnd > 0 && lastEnd <= 1425 ? lastEnd : 540,
      ),
    );
    if (change == null || !mounted) return;
    final updated = _plan.chores.where((item) => item.id != chore?.id);
    final edited = change.chore;
    await _save(_plan.withChores([...updated, ?edited]));
  }

  void _toggle(Chore chore) => _save(
    _plan.withChores(
      _plan.chores.map((item) => item.id == chore.id ? item.toggle() : item),
    ),
  );

  Future<void> _copyDay(List<DateTime> sources) async {
    final source = await showDialog<DateTime>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('نسخ مهام من يوم آخر'),
        content: SizedBox(
          width: 350,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final day in sources)
                ListTile(
                  title: Text('${dayLabel(day)} ${arabicNumber(day.year)}'),
                  onTap: () => Navigator.pop(context, day),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
        ],
      ),
    );
    if (source == null || !mounted || _plan.chores.isNotEmpty) return;
    final copied = widget.store
        .read(source)
        .chores
        .map((chore) => chore.forAnotherDay());
    await _save(_plan.withChores(copied));
  }

  Future<void> _editRecipe([Recipe? recipe]) async {
    final change = await showDialog<RecipeChange>(
      context: context,
      builder: (_) => RecipeEditor(recipe: recipe),
    );
    if (change == null || !mounted) return;
    final updated = _recipes.where((item) => item.id != recipe?.id);
    final edited = change.recipe;
    final next = [...updated, ?edited]
      ..sort((a, b) => a.title.compareTo(b.title));
    setState(() => _recipes = next);
    try {
      if (await widget.store.saveRecipes(next)) return;
    } catch (_) {
      // Keep edits available so the recipe can be saved again.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تعذّر حفظ الوصفات على الجهاز. جرّبي تقليل الصور.'),
      ),
    );
  }

  Future<void> _openRecipe(Recipe recipe) async {
    final edit = await showDialog<bool>(
      context: context,
      builder: (_) => RecipeDetails(
        recipe: recipe,
        selected: _plan.recipeId == recipe.id,
        completed: _plan.recipeProgress[recipe.id] ?? const {},
        onSelect: (selected) =>
            _save(_plan.withRecipe(selected ? recipe.id : null)),
        onProgress: (completed) =>
            _save(_plan.withRecipeProgress(recipe.id, completed)),
      ),
    );
    if (edit == true && mounted) await _editRecipe(recipe);
  }

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final isToday = DateUtils.isSameDay(_date, today);
    final wide = MediaQuery.sizeOf(context).width >= 800;
    final pending = _plan.chores.where((chore) => !chore.done).firstOrNull;
    final recipe = _recipes
        .where((item) => item.id == _plan.recipeId)
        .firstOrNull;
    final completed = _plan.chores.where((chore) => chore.done).length;
    final copySources = _plan.chores.isEmpty
        ? widget.store.plannedDays
              .where((day) => !DateUtils.isSameDay(day, _date))
              .toList()
        : const <DateTime>[];

    final schedule = ScheduleSection(
      chores: _plan.chores,
      pending: pending,
      recipeTitle: recipe?.title,
      onCopy: copySources.isEmpty ? null : () => _copyDay(copySources),
      onAdd: _edit,
      onEdit: _edit,
      onToggle: _toggle,
    );
    final cooking = RecipeSummary(
      selected: recipe,
      completedSteps: recipe == null
          ? const {}
          : _plan.recipeProgress[recipe.id] ?? const {},
      hasRecipes: _recipes.isNotEmpty,
      onAdd: _editRecipe,
      onBrowse: () => _selectTab(1),
      onOpen: _openRecipe,
    );

    return Scaffold(
      bottomNavigationBar: wide
          ? null
          : MobileNavigation(selected: _tab, onSelected: _selectTab),
      body: SafeArea(
        bottom: wide,
        child: Column(
          children: [
            TopBar(
              day: _date,
              wide: wide,
              selected: _tab,
              onSelected: _selectTab,
              onDate: _pickDate,
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: _scroll,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1184),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        wide ? 36 : 16,
                        wide ? 25 : 17,
                        wide ? 36 : 16,
                        32,
                      ),
                      child: _tab == 0
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: SizedBox(
                                    width: wide ? 330 : double.infinity,
                                    child: DaySwitcher(
                                      today: today,
                                      selected: _date,
                                      onSelected: _selectDate,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                DayBanner(
                                  day: _date,
                                  isToday: isToday,
                                  completed: completed,
                                  total: _plan.chores.length,
                                  pending: pending,
                                ),
                                SizedBox(height: wide ? 25 : 19),
                                if (wide)
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(flex: 7, child: schedule),
                                      const SizedBox(width: 24),
                                      Expanded(flex: 4, child: cooking),
                                    ],
                                  )
                                else ...[
                                  schedule,
                                  const SizedBox(height: 25),
                                  cooking,
                                ],
                              ],
                            )
                          : RecipesPage(
                              recipes: _recipes,
                              selectedId: _plan.recipeId,
                              onAdd: _editRecipe,
                              onOpen: _openRecipe,
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

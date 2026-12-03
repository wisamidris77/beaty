import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'recipe.dart';

enum ChoreKind {
  tidy('ترتيب', Icons.window_rounded, Color(0xFFF0EBDD), Color(0xFF785D39)),
  surfaces(
    'مسح الأسطح',
    Icons.auto_awesome_rounded,
    Color(0xFFF8E7EC),
    Color(0xFF99495D),
  ),
  sweep(
    'كنس',
    Icons.cleaning_services_rounded,
    Color(0xFFE9EEE1),
    Color(0xFF53674B),
  ),
  mop(
    'مسح الأرضيات',
    Icons.water_drop_outlined,
    Color(0xFFE5EEF0),
    Color(0xFF456B76),
  ),
  cook(
    'طبخ',
    Icons.soup_kitchen_outlined,
    Color(0xFFF7EADB),
    Color(0xFF835C37),
  ),
  laundry(
    'غسيل',
    Icons.local_laundry_service_outlined,
    Color(0xFFEEE9F5),
    Color(0xFF685682),
  ),
  other('أخرى', Icons.checklist_rounded, Color(0xFFF4ECE5), Color(0xFF756052));

  const ChoreKind(this.label, this.icon, this.tint, this.ink);
  final String label;
  final IconData icon;
  final Color tint;
  final Color ink;
}

class Chore {
  const Chore(
    this.id,
    this.title,
    this.note,
    this.start,
    this.duration,
    this.kind, {
    this.done = false,
  });

  final String id;
  final String title;
  final String note;
  final int start;
  final int duration;
  final ChoreKind kind;
  final bool done;

  int get end => start + duration;

  Chore toggle() => Chore(id, title, note, start, duration, kind, done: !done);

  Chore forAnotherDay() => Chore(id, title, note, start, duration, kind);

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'note': note,
    'start': start,
    'duration': duration,
    'kind': kind.name,
    'done': done,
  };

  factory Chore.fromJson(Map<String, dynamic> json) => Chore(
    json['id'] as String,
    json['title'] as String,
    json['note'] as String,
    json['start'] as int,
    json['duration'] as int,
    ChoreKind.values.byName(json['kind'] as String),
    done: json['done'] as bool,
  );
}

class DayPlan {
  const DayPlan({
    this.chores = const [],
    this.recipeId,
    this.recipeProgress = const {},
  });

  final List<Chore> chores;
  final String? recipeId;
  final Map<String, Set<String>> recipeProgress;

  DayPlan withChores(Iterable<Chore> updated) {
    final sorted = updated.toList()
      ..sort((a, b) {
        final byTime = a.start.compareTo(b.start);
        return byTime == 0 ? a.id.compareTo(b.id) : byTime;
      });
    return DayPlan(
      chores: sorted,
      recipeId: recipeId,
      recipeProgress: recipeProgress,
    );
  }

  DayPlan withRecipe(String? id) =>
      DayPlan(chores: chores, recipeId: id, recipeProgress: recipeProgress);

  DayPlan withRecipeProgress(String id, Set<String> completed) => DayPlan(
    chores: chores,
    recipeId: recipeId,
    recipeProgress: {...recipeProgress, id: Set.unmodifiable(completed)},
  );

  String encode() => jsonEncode({
    'chores': chores.map((chore) => chore.toJson()).toList(),
    'meal': recipeId,
    'recipeProgress': recipeProgress.map(
      (id, steps) => MapEntry(id, steps.toList()),
    ),
  });

  factory DayPlan.decode(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final progress = json['recipeProgress'] as Map<String, dynamic>? ?? {};
    return DayPlan(
      chores: (json['chores'] as List)
          .map((item) => Chore.fromJson(item as Map<String, dynamic>))
          .toList(),
      recipeId: json['meal'] as String?,
      recipeProgress: progress.map(
        (id, steps) => MapEntry(id, Set<String>.from(steps as List)),
      ),
    );
  }
}

class PlanStore {
  PlanStore(this.preferences);

  static const _recipeKey = 'bayti.recipes.v1';
  static final _dateKey = RegExp(r'^bayti\.v1\.(\d{4})-(\d{1,2})-(\d{1,2})$');
  final SharedPreferences preferences;
  final _current = <String, DayPlan>{};
  List<Recipe>? _recipes;
  Future<void>? _writes;

  String _key(DateTime day) => 'bayti.v1.${day.year}-${day.month}-${day.day}';

  DayPlan read(DateTime day) {
    final key = _key(day);
    final current = _current[key];
    if (current != null) return current;
    final saved = preferences.getString(key);
    return saved == null ? const DayPlan() : DayPlan.decode(saved);
  }

  List<DateTime> get plannedDays =>
      {...preferences.getKeys(), ..._current.keys}
          .map(_dateKey.firstMatch)
          .whereType<RegExpMatch>()
          .map(
            (match) => DateTime(
              int.parse(match[1]!),
              int.parse(match[2]!),
              int.parse(match[3]!),
            ),
          )
          .where((day) => read(day).chores.isNotEmpty)
          .toList()
        ..sort((a, b) => b.compareTo(a));

  List<Recipe> readRecipes() => _recipes ??= _loadRecipes();

  List<Recipe> _loadRecipes() {
    final saved = preferences.getString(_recipeKey);
    if (saved == null) return const [];
    return (jsonDecode(saved) as List)
        .map((item) => Recipe.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<bool> saveRecipes(List<Recipe> recipes) {
    _recipes = List.unmodifiable(recipes);
    return _write(
      _recipeKey,
      jsonEncode(recipes.map((recipe) => recipe.toJson()).toList()),
    );
  }

  Future<bool> save(DateTime day, DayPlan plan) {
    final key = _key(day);
    _current[key] = plan;
    return _write(key, plan.encode());
  }

  Future<bool> _write(String key, String value) {
    Future<bool> persist() => preferences.setString(key, value);
    final previous = _writes;
    final write = previous == null
        ? persist()
        : previous.then((_) => persist());
    _writes = write.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return write;
  }
}

String arabicNumber(Object input) =>
    input.toString().split('').map((character) {
      final digit = '0123456789'.indexOf(character);
      return digit < 0 ? character : '٠١٢٣٤٥٦٧٨٩'[digit];
    }).join();

String clockLabel(int minutes) {
  final hour = (minutes ~/ 60) % 24;
  final hour12 = hour % 12 == 0 ? 12 : hour % 12;
  final time = arabicNumber(
    '$hour12:${(minutes % 60).toString().padLeft(2, '0')}',
  );
  return '$time ${hour < 12 ? 'ص' : 'م'}';
}

String dayLabel(DateTime day) {
  const weekdays = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];
  const months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
  return '${weekdays[day.weekday - 1]}، ${arabicNumber(day.day)} ${months[day.month - 1]}';
}

import 'dart:convert';

import 'package:bayti/main.dart';
import 'package:bayti/planner.dart';
import 'package:bayti/recipe.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as raster;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const morning = Chore('glass', 'تنظيف الزجاج', '', 600, 15, ChoreKind.surfaces);
const later = Chore('towels', 'غسيل المناشف', '', 720, 20, ChoreKind.laundry);

void main() {
  late PlanStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = PlanStore(await SharedPreferences.getInstance());
  });

  testWidgets('starts empty and saves the actual start time of a new task', (
    tester,
  ) async {
    tester.view.setViewport(const Size(1280, 900));
    await tester.pumpWidget(BaytiApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('ما فيه مهام لهذا اليوم.'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('جدول البيت'))),
      TextDirection.rtl,
    );
    await tester.tap(find.text('إضافة مهمة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, morning.title);
    await tester.enterText(find.byType(TextFormField).at(1), '٢٥');
    await tester.tap(find.textContaining('تحديد البداية'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    final clockFields = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(clockFields.first, '11');
    await tester.enterText(clockFields.last, '10');
    await tester.tap(find.text('حسنًا'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ المهمة'));
    await tester.pumpAndSettle();

    final saved = store.read(DateTime.now()).chores.single;
    expect(saved.start, 670);
    expect(saved.duration, 25);
    await tester.tap(find.byTooltip('إنجاز ${morning.title}'));
    await tester.pumpAndSettle();
    expect(find.text('١ من ١'), findsOneWidget);

    await tester.tap(find.text(morning.title));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'حذف'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'حذف'));
    await tester.pumpAndSettle();
    expect(store.read(DateTime.now()).chores, isEmpty);
  });

  testWidgets(
    'copies tasks to a different day as unchecked independent tasks',
    (tester) async {
      final today = DateUtils.dateOnly(DateTime.now());
      final previous = DateTime(today.year, today.month, today.day - 1);
      await store.save(previous, DayPlan(chores: [morning.toggle(), later]));

      tester.view.setViewport(const Size(1280, 900));
      await tester.pumpWidget(BaytiApp(store: store));
      await tester.pumpAndSettle();

      expect(find.text(morning.title), findsNothing);
      await tester.tap(find.text('أمس'));
      await tester.pumpAndSettle();
      expect(find.text(morning.title), findsOneWidget);
      await tester.tap(find.text('اليوم'));
      await tester.pumpAndSettle();
      expect(find.text(morning.title), findsNothing);
      await tester.tap(find.text('نسخ مهام من يوم آخر'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text('${dayLabel(previous)} ${arabicNumber(previous.year)}'),
      );
      await tester.pumpAndSettle();

      expect(find.text(morning.title), findsOneWidget);
      expect(find.text(later.title), findsOneWidget);
      expect(store.read(today).chores.every((task) => !task.done), isTrue);
      expect(store.read(previous).chores.first.done, isTrue);
      await tester.tap(find.text('إضافة مهمة'));
      await tester.pumpAndSettle();
      expect(
        find.text('تحديد البداية · ${clockLabel(later.end)}'),
        findsOneWidget,
      );
      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('إنجاز ${later.title}'));
      await tester.pumpAndSettle();
      expect(store.read(previous).chores.last.done, isFalse);
    },
  );

  testWidgets(
    'adds a recipe, reorders its steps, assigns it and tracks progress',
    (tester) async {
      tester.view.setViewport(const Size(390, 844));
      await tester.pumpWidget(BaytiApp(store: store));
      await tester.pumpAndSettle();
      await tester.tap(find.text('وصفاتي'));
      await tester.pumpAndSettle();

      expect(
        find.text('دفتر الوصفات فاضي. أضيفي طبختك الأولى.'),
        findsOneWidget,
      );
      await tester.tap(find.text('إضافة وصفة'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'خبز البيت');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'كوب دقيق\nماء دافئ',
      );
      await tester.enterText(
        find.byType(TextFormField).at(2),
        'اخلطي الدقيق والماء.',
      );
      await tester.ensureVisible(find.text('إضافة خطوة'));
      await tester.tap(find.text('إضافة خطوة'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(3),
        'اخبزي العجين بعد ما يرتاح.',
      );
      await tester.ensureVisible(find.byTooltip('رفع الخطوة ٢'));
      await tester.tap(find.byTooltip('رفع الخطوة ٢'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('حفظ الوصفة'));
      await tester.pumpAndSettle();

      final recipe = store.readRecipes().single;
      expect(recipe.steps.map((step) => step.instructions), [
        'اخبزي العجين بعد ما يرتاح.',
        'اخلطي الدقيق والماء.',
      ]);
      await tester.enterText(find.byType(TextField), 'سلطة');
      await tester.pumpAndSettle();
      expect(find.text('خبز البيت'), findsNothing);
      await tester.enterText(find.byType(TextField), 'دقيق');
      await tester.pumpAndSettle();
      await tester.tap(find.text('خبز البيت'));
      await tester.pumpAndSettle();
      expect(find.text('كوب دقيق\nماء دافئ'), findsOneWidget);
      await tester.tap(find.text('اختيارها لطبخة اليوم'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CheckboxListTile).first);
      await tester.pumpAndSettle();
      expect(find.text('١ من ٢'), findsOneWidget);
      await tester.tap(find.text('تم'));
      await tester.pumpAndSettle();

      final now = DateTime.now();
      final restored = PlanStore(await SharedPreferences.getInstance());
      expect(restored.read(now).recipeId, recipe.id);
      expect(restored.read(now).recipeProgress[recipe.id], {
        recipe.steps.first.id,
      });
      expect(
        restored
            .read(DateTime(now.year, now.month, now.day + 1))
            .recipeProgress,
        isEmpty,
      );
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'restores recipe photos and reads plans saved by the old version',
    () async {
      final first = DateTime(2026, 12, 3);
      final second = DateTime(2026, 12, 4);
      final oldPlan = jsonEncode({
        'chores': [morning.toggle().toJson()],
        'meal': 'kabsa',
      });
      await store.preferences.setString('bayti.v1.2026-12-3', oldPlan);
      final photo = raster.encodeJpg(raster.Image(width: 2, height: 2));
      await store.saveRecipes([
        Recipe(
          id: 'saved',
          title: 'طبختي',
          steps: const [RecipeStep('first', 'أول خطوة')],
          photos: [photo],
        ),
      ]);
      final restored = PlanStore(await SharedPreferences.getInstance());

      expect(restored.read(first).chores.single.done, isTrue);
      expect(restored.read(first).recipeProgress, isEmpty);
      expect(restored.read(second).chores, isEmpty);
      expect(restored.plannedDays, [first]);
      expect(restored.readRecipes().single.photos.single, photo);
    },
  );
}

extension on TestFlutterView {
  void setViewport(Size size) {
    devicePixelRatio = 1;
    physicalSize = size;
    addTearDown(resetPhysicalSize);
    addTearDown(resetDevicePixelRatio);
  }
}

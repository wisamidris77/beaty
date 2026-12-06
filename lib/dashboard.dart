import 'package:material_ui/material_ui.dart';

import 'planner.dart';

abstract final class Palette {
  static const font = 'Alexandria';
  static const canvas = Color(0xFFF6F7F3);
  static const paper = Color(0xFFFFFEFC);
  static const ink = Color(0xFF1F3029);
  static const muted = Color(0xFF5E6D64);
  static const accent = Color(0xFF245F51);
  static const green = Color(0xFF245F51);
  static const sage = Color(0xFFE5F0E9);
  static const pink = Color(0xFFF6E9E2);
  static const clay = Color(0xFF8D4C3D);
  static const line = Color(0xFFE0E7DE);
  static const hero = Color(0xFFF8E9DF);
}

TextStyle type(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = Palette.ink,
  double height = 1.48,
}) => TextStyle(
  fontFamily: Palette.font,
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
);

BoxDecoration panel({
  Color color = Palette.paper,
  double radius = 18,
  Color border = Palette.line,
}) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: border),
);

class IconTile extends StatelessWidget {
  const IconTile(
    this.icon, {
    super.key,
    required this.tint,
    required this.color,
    this.size = 37,
  });

  final IconData icon;
  final Color tint;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: tint,
      borderRadius: BorderRadius.circular(size * .34),
    ),
    child: Icon(icon, size: size * .49, color: color),
  );
}

class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.day,
    required this.wide,
    required this.selected,
    required this.onSelected,
    required this.onDate,
  });

  final DateTime day;
  final bool wide;
  final int selected;
  final ValueChanged<int> onSelected;
  final VoidCallback onDate;

  @override
  Widget build(BuildContext context) {
    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            'assets/images/beaty-mark.png',
            width: 38,
            height: 38,
            excludeFromSemantics: true,
          ),
        ),
        const SizedBox(width: 10),
        Text('بيتي', style: type(25, weight: FontWeight.w800, height: 1.1)),
      ],
    );
    final date = Tooltip(
      message: 'اختيار التاريخ',
      child: TextButton.icon(
        onPressed: onDate,
        icon: const Icon(Icons.calendar_today_outlined, size: 15),
        label: Text(dayLabel(day)),
        style: TextButton.styleFrom(
          foregroundColor: Palette.accent,
          backgroundColor: Palette.sage,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          textStyle: type(11, weight: FontWeight.w700),
        ),
      ),
    );

    return Material(
      color: Palette.paper,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Palette.line)),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1184),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 36 : 17,
                vertical: 10,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (wide)
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: brand,
                      ),
                    )
                  else
                    brand,
                  if (wide)
                    _DesktopNavigation(
                      selected: selected,
                      onSelected: onSelected,
                    ),
                  if (wide)
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: date,
                      ),
                    )
                  else
                    Flexible(child: date),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const _navItems = [
  (Icons.event_note_outlined, Icons.event_note_rounded, 'خطة اليوم'),
  (Icons.menu_book_outlined, Icons.menu_book_rounded, 'وصفاتي'),
];

class _DesktopNavigation extends StatelessWidget {
  const _DesktopNavigation({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final (index, item) in _navItems.indexed)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Semantics(
            selected: selected == index,
            child: TextButton.icon(
              onPressed: () => onSelected(index),
              icon: Icon(selected == index ? item.$2 : item.$1, size: 18),
              label: Text(item.$3),
              style: TextButton.styleFrom(
                foregroundColor: selected == index
                    ? Palette.accent
                    : Palette.muted,
                backgroundColor: selected == index
                    ? Palette.sage
                    : Colors.transparent,
                padding: const EdgeInsets.symmetric(horizontal: 15),
              ),
            ),
          ),
        ),
    ],
  );
}

class MobileNavigation extends StatelessWidget {
  const MobileNavigation({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Material(
    color: Palette.paper,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Palette.line)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final (index, item) in _navItems.indexed)
              Expanded(
                child: Semantics(
                  selected: selected == index,
                  button: true,
                  child: InkWell(
                    onTap: () => onSelected(index),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: 47,
                            height: 25,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected == index
                                  ? Palette.sage
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              selected == index ? item.$2 : item.$1,
                              size: 18,
                              color: selected == index
                                  ? Palette.accent
                                  : Palette.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.$3,
                            style: type(
                              10,
                              weight: FontWeight.w700,
                              color: selected == index
                                  ? Palette.accent
                                  : Palette.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class DaySwitcher extends StatelessWidget {
  const DaySwitcher({
    super.key,
    required this.today,
    required this.selected,
    required this.onSelected,
  });

  final DateTime today;
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    const labels = ['أمس', 'اليوم', 'بكرة'];
    return DecoratedBox(
      decoration: panel(radius: 14),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final (index, label) in labels.indexed)
              Expanded(
                child: _dayButton(
                  label,
                  DateUtils.addDaysToDate(today, index - 1),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _dayButton(String label, DateTime date) {
    final active = DateUtils.isSameDay(selected, date);
    return Semantics(
      selected: active,
      child: TextButton(
        onPressed: () => onSelected(date),
        style: TextButton.styleFrom(
          foregroundColor: active ? Palette.accent : Palette.muted,
          backgroundColor: active ? Palette.sage : Colors.transparent,
          minimumSize: const Size(0, 33),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

class DayBanner extends StatelessWidget {
  const DayBanner({
    super.key,
    required this.day,
    required this.isToday,
    required this.completed,
    required this.total,
    required this.pending,
  });

  final DateTime day;
  final bool isToday;
  final int completed;
  final int total;
  final Chore? pending;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < 640;
      final textWidth = constraints.maxWidth * (compact ? .63 : .49);
      return ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: Palette.hero)),
            Positioned.fill(
              right: constraints.maxWidth * (compact ? .33 : .47),
              child: Image.asset(
                'assets/images/home.webp',
                fit: BoxFit.cover,
                alignment: compact
                    ? const Alignment(-.56, .27)
                    : const Alignment(-.2, .59),
                excludeFromSemantics: true,
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Palette.hero.withValues(alpha: 0),
                      Palette.hero.withValues(alpha: .30),
                      Palette.hero,
                      Palette.hero,
                    ],
                    stops: compact
                        ? const [.04, .25, .56, 1]
                        : const [.27, .38, .56, 1],
                  ),
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  compact ? 16 : 32,
                  compact ? 16 : 25,
                  0,
                  compact ? 17 : 26,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: textWidth,
                    minHeight: compact ? 115 : 120,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dayLabel(day),
                        style: type(
                          11,
                          weight: FontWeight.w700,
                          color: Palette.clay,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        isToday ? 'خطتي اليوم' : 'خطة هذا اليوم',
                        style: type(
                          compact ? 26 : 36,
                          weight: FontWeight.w800,
                          height: 1.22,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (pending case final next?)
                        Text(
                          'التالي · ${next.title}',
                          style: type(12, weight: FontWeight.w600),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        )
                      else
                        Text(
                          total > 0
                              ? 'أنجزتِ مهام هذا اليوم'
                              : 'مهام البيت وطبخة اليوم في مكان واحد.',
                          style: type(12, color: Palette.muted),
                        ),
                      if (total > 0) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: compact ? 166 : 230,
                          child: Row(
                            children: [
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: completed / total,
                                  minHeight: 5,
                                  borderRadius: BorderRadius.circular(5),
                                  backgroundColor: const Color(0xFFDCCDBF),
                                  color: Palette.accent,
                                  semanticsLabel: 'إنجاز المهام',
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${arabicNumber(completed)} من ${arabicNumber(total)}',
                                style: type(
                                  10,
                                  weight: FontWeight.w700,
                                  color: Palette.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(
    this.title,
    this.subtitle, {
    super.key,
    required this.icon,
    required this.tint,
    required this.color,
    this.action,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color tint;
  final Color color;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconTile(icon, tint: tint, color: color),
      const SizedBox(width: 9),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: type(19, weight: FontWeight.w800, height: 1.27)),
            if (subtitle.isNotEmpty)
              Text(subtitle, style: type(11, color: Palette.muted)),
          ],
        ),
      ),
      if (action != null) ...[const SizedBox(width: 6), action!],
    ],
  );
}

class ScheduleSection extends StatelessWidget {
  const ScheduleSection({
    super.key,
    required this.chores,
    required this.pending,
    required this.recipeTitle,
    this.onCopy,
    required this.onAdd,
    required this.onEdit,
    required this.onToggle,
  });

  final List<Chore> chores;
  final Chore? pending;
  final String? recipeTitle;
  final VoidCallback? onCopy;
  final VoidCallback onAdd;
  final ValueChanged<Chore> onEdit;
  final ValueChanged<Chore> onToggle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionHeading(
        'جدول البيت',
        chores.isEmpty ? '' : 'مرتّب حسب الوقت',
        icon: Icons.checklist_rounded,
        tint: Palette.sage,
        color: Palette.accent,
        action: FilledButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded, size: 17),
          label: const Text('إضافة مهمة'),
        ),
      ),
      const SizedBox(height: 11),
      if (chores.isEmpty)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
          decoration: panel(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ما فيه مهام لهذا اليوم.',
                style: type(13, weight: FontWeight.w700),
              ),
              if (onCopy != null)
                TextButton.icon(
                  onPressed: onCopy,
                  icon: const Icon(Icons.content_copy_rounded, size: 15),
                  label: const Text('نسخ مهام من يوم آخر'),
                )
              else ...[
                const SizedBox(height: 3),
                Text(
                  'ضيفي أول مهمة وحددي وقتها.',
                  style: type(11, color: Palette.muted),
                ),
              ],
            ],
          ),
        )
      else
        Material(
          color: Palette.paper,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Palette.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (index, chore) in chores.indexed) ...[
                if (index > 0) const Divider(height: 1, color: Palette.line),
                _TaskRow(
                  chore: chore,
                  subtitle: [
                    if (chore.note.isNotEmpty) chore.note,
                    if (chore.kind == ChoreKind.cook && recipeTitle != null)
                      recipeTitle!,
                  ].join(' · '),
                  next: chore.id == pending?.id,
                  onEdit: () => onEdit(chore),
                  onToggle: () => onToggle(chore),
                ),
              ],
            ],
          ),
        ),
    ],
  );
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.chore,
    required this.subtitle,
    required this.next,
    required this.onEdit,
    required this.onToggle,
  });

  final Chore chore;
  final String subtitle;
  final bool next;
  final VoidCallback onEdit;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => Material(
    color: next ? const Color(0xFFF0F7F2) : Colors.transparent,
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            label: 'تعديل ${chore.title}',
            child: InkWell(
              onTap: onEdit,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(11, 9, 0, 9),
                child: Row(
                  children: [
                    IconTile(
                      chore.kind.icon,
                      tint: chore.kind.tint,
                      color: chore.kind.ink,
                      size: 34,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            chore.title,
                            style:
                                type(
                                  13,
                                  weight: FontWeight.w700,
                                  color: chore.done
                                      ? Palette.muted
                                      : Palette.ink,
                                ).copyWith(
                                  decoration: chore.done
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                          ),
                          if (subtitle.isNotEmpty)
                            Text(
                              subtitle,
                              style: type(10, color: Palette.muted),
                            ),
                          if (next)
                            Text(
                              'ابدئي هنا',
                              style: type(
                                9,
                                color: Palette.accent,
                                weight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    SizedBox(
                      width: 64,
                      child: Column(
                        children: [
                          Text(
                            clockLabel(chore.start),
                            textAlign: TextAlign.center,
                            style: type(
                              11,
                              color: Palette.accent,
                              weight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'إلى ${clockLabel(chore.end)}',
                            textAlign: TextAlign.center,
                            style: type(9, color: Palette.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: onToggle,
          isSelected: chore.done,
          tooltip: chore.done
              ? 'إلغاء إنجاز ${chore.title}'
              : 'إنجاز ${chore.title}',
          icon: const Icon(
            Icons.radio_button_unchecked_rounded,
            color: Palette.muted,
            size: 21,
          ),
          selectedIcon: const Icon(
            Icons.check_circle_rounded,
            color: Palette.accent,
            size: 21,
          ),
        ),
      ],
    ),
  );
}

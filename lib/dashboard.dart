import 'package:material_ui/material_ui.dart';

import 'planner.dart';

abstract final class Palette {
  static const font = 'Alexandria';
  static const canvas = Color(0xFFFAF8F4);
  static const paper = Color(0xFFFFFDFA);
  static const ink = Color(0xFF333129);
  static const muted = Color(0xFF6D645B);
  static const accent = Color(0xFF97465D);
  static const pink = Color(0xFFF7E7EB);
  static const green = Color(0xFF52654B);
  static const sage = Color(0xFFEDF0E5);
  static const line = Color(0xFFECE5DB);
}

TextStyle type(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = Palette.ink,
  double height = 1.5,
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
    this.size = 39,
  });
  final IconData icon;
  final Color tint;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: tint,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, size: size * .50, color: color),
  );
}

class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.day,
    required this.isToday,
    required this.wide,
    required this.selected,
    required this.onSelected,
    required this.onDate,
  });

  final DateTime day;
  final bool isToday;
  final bool wide;
  final int selected;
  final ValueChanged<int> onSelected;
  final VoidCallback onDate;

  @override
  Widget build(BuildContext context) {
    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const IconTile(
          Icons.home_rounded,
          tint: Palette.pink,
          color: Palette.accent,
          size: 39,
        ),
        const SizedBox(width: 9),
        Text('بيتي', style: type(23, weight: FontWeight.w800, height: 1.15)),
      ],
    );
    final date = OutlinedButton.icon(
      onPressed: onDate,
      icon: const Icon(Icons.calendar_today_outlined, size: 15),
      label: Text(wide || !isToday ? dayLabel(day) : 'اليوم'),
      style: OutlinedButton.styleFrom(
        foregroundColor: Palette.muted,
        backgroundColor: Palette.paper,
        side: const BorderSide(color: Palette.line),
        padding: EdgeInsets.symmetric(horizontal: wide ? 14 : 10, vertical: 10),
        textStyle: type(wide ? 12 : 10.5, weight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    return Container(
      decoration: const BoxDecoration(
        color: Palette.paper,
        border: Border(bottom: BorderSide(color: Palette.line)),
      ),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1184),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 36 : 16,
            vertical: wide ? 12 : 9,
          ),
          child: wide
              ? Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: brand,
                      ),
                    ),
                    _Navigation(selected: selected, onSelected: onSelected),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: date,
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [brand, date],
                ),
        ),
      ),
    );
  }
}

class _Navigation extends StatelessWidget {
  const _Navigation({
    required this.selected,
    required this.onSelected,
    this.centered = false,
  });

  final int selected;
  final ValueChanged<int> onSelected;
  final bool centered;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: centered ? MainAxisSize.max : MainAxisSize.min,
    mainAxisAlignment: centered
        ? MainAxisAlignment.center
        : MainAxisAlignment.start,
    children: [
      _item(0, Icons.event_note_outlined, 'خطة اليوم'),
      SizedBox(width: centered ? 12 : 5),
      _item(1, Icons.restaurant_menu_rounded, 'وصفاتي'),
    ],
  );

  Widget _item(int index, IconData icon, String label) => Semantics(
    selected: selected == index,
    child: TextButton.icon(
      onPressed: () => onSelected(index),
      icon: Icon(icon, size: 17),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: selected == index ? Palette.accent : Palette.muted,
        backgroundColor: selected == index ? Palette.pink : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        textStyle: type(12, weight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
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
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 4),
    decoration: const BoxDecoration(
      color: Palette.paper,
      border: Border(top: BorderSide(color: Palette.line)),
    ),
    child: _Navigation(
      selected: selected,
      onSelected: onSelected,
      centered: true,
    ),
  );
}

class DayBanner extends StatelessWidget {
  const DayBanner({
    super.key,
    required this.day,
    required this.isToday,
    required this.completed,
    required this.total,
  });

  final DateTime day;
  final bool isToday;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < 600;
      final verySmall = constraints.maxWidth < 360;
      const peach = Color(0xFFFBECE5);
      return ClipRRect(
        borderRadius: BorderRadius.circular(compact ? 21 : 25),
        child: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: peach)),
            Positioned.fill(
              right: constraints.maxWidth * (compact ? .24 : .39),
              child: Image.asset(
                'assets/images/home.webp',
                fit: BoxFit.cover,
                alignment: compact
                    ? const Alignment(-.44, .58)
                    : const Alignment(-.13, .58),
                excludeFromSemantics: true,
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      peach.withValues(alpha: 0),
                      peach.withValues(alpha: compact ? .72 : .23),
                      peach,
                      peach,
                    ],
                    stops: compact
                        ? const [.04, .37, .63, 1]
                        : const [.27, .46, .60, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                compact ? 17 : 39,
                compact ? 18 : 26,
                14,
                compact ? 18 : 25,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.wb_sunny_outlined,
                        color: Palette.accent,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isToday ? 'خطة اليوم' : dayLabel(day),
                        style: type(
                          compact ? 10 : 12,
                          weight: FontWeight.w700,
                          color: Palette.accent,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: compact ? 7 : 8),
                  Text(
                    compact ? 'بيت مرتّب،\nويوم أهدى' : 'بيت مرتّب، ويوم أهدى',
                    style: type(
                      verySmall
                          ? 24
                          : compact
                          ? 28
                          : 40,
                      weight: FontWeight.w800,
                      height: 1.31,
                    ),
                  ),
                  SizedBox(height: compact ? 6 : 7),
                  Text(
                    compact
                        ? 'رتّبي مهامك واختاري\nطبخة اليوم.'
                        : 'رتّبي مهام البيت واختاري طبخة اليوم.',
                    style: type(compact ? 11 : 13, color: Palette.muted),
                  ),
                  SizedBox(height: compact ? 13 : 18),
                  _Progress(
                    completed: completed,
                    total: total,
                    compact: compact,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _Progress extends StatelessWidget {
  const _Progress({
    required this.completed,
    required this.total,
    required this.compact,
  });

  final int completed;
  final int total;
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    width: compact ? 158 : 248,
    padding: EdgeInsets.symmetric(
      horizontal: compact ? 9 : 12,
      vertical: compact ? 8 : 9,
    ),
    decoration: panel(
      color: const Color(0xFFFFF9F5),
      border: const Color(0xFFF2DED3),
      radius: 12,
    ),
    child: Column(
      children: [
        Row(
          children: [
            Icon(
              Icons.task_alt_rounded,
              size: compact ? 13 : 16,
              color: Palette.green,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                'الإنجاز',
                style: type(compact ? 10 : 11, weight: FontWeight.w700),
              ),
            ),
            Text(
              '${arabicNumber(completed)} من ${arabicNumber(total)}',
              style: type(10, weight: FontWeight.w600, color: Palette.muted),
            ),
          ],
        ),
        const SizedBox(height: 5),
        LinearProgressIndicator(
          value: total == 0 ? 0 : completed / total,
          minHeight: 4,
          borderRadius: BorderRadius.circular(8),
          backgroundColor: const Color(0xFFECE1D9),
          color: Palette.green,
          semanticsLabel: 'إنجاز المهام',
        ),
      ],
    ),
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
            Text(title, style: type(19, weight: FontWeight.w800, height: 1.35)),
            const SizedBox(height: 3),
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
        'رتّبي مهام هذا اليوم بالوقت',
        icon: Icons.event_note_outlined,
        tint: Palette.sage,
        color: Palette.green,
        action: FilledButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded, size: 17),
          label: const Text('إضافة مهمة'),
        ),
      ),
      const SizedBox(height: 14),
      if (chores.isEmpty)
        Container(
          padding: const EdgeInsets.all(24),
          decoration: panel(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const IconTile(
                    Icons.playlist_add_check_rounded,
                    tint: Palette.sage,
                    color: Palette.green,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'ما فيه مهام لهذا اليوم.',
                      style: type(13, weight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              if (onCopy != null) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: onCopy,
                  icon: const Icon(Icons.content_copy_rounded, size: 15),
                  label: const Text('نسخ مهام من يوم آخر'),
                ),
              ],
            ],
          ),
        )
      else ...[
        if (pending == null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'خلصتي كل مهام اليوم!',
              style: type(14, weight: FontWeight.w700, color: Palette.green),
            ),
          ),
        for (final chore in chores)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _TaskRow(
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
          ),
      ],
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
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < 480;
      final background = next ? const Color(0xFFFFF9FA) : Palette.paper;
      return DecoratedBox(
        decoration: panel(
          color: background,
          radius: 14,
          border: next ? const Color(0xFFE4B8C6) : Palette.line,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  label: 'تعديل ${chore.title}',
                  button: true,
                  child: InkWell(
                    onTap: onEdit,
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 8 : 12,
                        vertical: compact ? 10 : 11,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: compact ? 55 : 68,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  clockLabel(chore.start),
                                  textAlign: TextAlign.center,
                                  style: type(
                                    compact ? 10.5 : 12,
                                    weight: FontWeight.w700,
                                    color: next ? Palette.accent : Palette.ink,
                                  ),
                                ),
                                Text(
                                  'إلى ${clockLabel(chore.end)}',
                                  textAlign: TextAlign.center,
                                  style: type(
                                    compact ? 8.5 : 9,
                                    color: Palette.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 31,
                            margin: EdgeInsetsDirectional.only(
                              end: compact ? 7 : 11,
                            ),
                            color: Palette.line,
                          ),
                          IconTile(
                            chore.kind.icon,
                            tint: chore.kind.tint,
                            color: chore.kind.ink,
                            size: compact ? 32 : 39,
                          ),
                          SizedBox(width: compact ? 7 : 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  chore.title,
                                  style:
                                      type(
                                        compact ? 12 : 13,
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
                                    style: type(
                                      compact ? 9.5 : 11,
                                      color: Palette.muted,
                                    ),
                                  ),
                                if (next && compact)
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
                          if (next && !compact) ...[
                            const SizedBox(width: 6),
                            const _Tag('ابدئي هنا'),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.only(end: compact ? 1 : 5),
                child: IconButton(
                  onPressed: onToggle,
                  isSelected: chore.done,
                  tooltip: chore.done
                      ? 'إلغاء إنجاز ${chore.title}'
                      : 'إنجاز ${chore.title}',
                  icon: Icon(
                    Icons.radio_button_unchecked_rounded,
                    color: next ? Palette.accent : const Color(0xFF9B887F),
                    size: 21,
                  ),
                  selectedIcon: const Icon(
                    Icons.check_circle_rounded,
                    size: 21,
                    color: Palette.green,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: Palette.pink,
      borderRadius: BorderRadius.circular(7),
    ),
    child: Text(
      text,
      style: type(9, weight: FontWeight.w700, color: Palette.accent),
    ),
  );
}

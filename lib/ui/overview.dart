// Android builds use the Material widgets bundled with the Flutter SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'components.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key, required this.now, required this.openWeek});

  final DateTime now;
  final VoidCallback openWeek;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final weekday = [
      s.monday,
      s.tuesday,
      s.wednesday,
      s.thursday,
      s.friday,
      s.saturday,
      s.sunday,
    ][now.weekday - 1];
    return PageList(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.inverseSurface,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.wb_sunny_outlined,
                  color: colors.inversePrimary,
                  size: 32,
                ),
                const SizedBox(height: 24),
                Text(
                  DateFormat('dd.MM.yyyy').format(now),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.inversePrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  weekday,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: colors.onInverseSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        SectionTitle(s.schedule),
        EmptyCard(
          icon: Icons.event_available_outlined,
          title: s.noLessons,
          description: s.todayHint,
          action: OutlinedButton.icon(
            onPressed: openWeek,
            icon: const Icon(Icons.calendar_view_week_outlined),
            label: Text(s.week),
          ),
        ),
      ],
    );
  }
}

class WeekPage extends StatefulWidget {
  const WeekPage({super.key, required this.now});

  final DateTime now;

  @override
  State<WeekPage> createState() => _WeekPageState();
}

class _WeekPageState extends State<WeekPage> {
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final now = widget.now;
    final start = DateTime(
      now.year,
      now.month,
      now.day - now.weekday + 1 + 7 * _offset,
    );
    final end = DateTime(start.year, start.month, start.day + 5);
    final date = DateFormat('dd.MM');
    final days = [s.mon, s.tue, s.wed, s.thu, s.fri, s.sat];
    return PageList(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: s.previousWeek,
                      onPressed: () => setState(() => _offset--),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        '${date.format(start)} — ${date.format(end)}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: s.nextWeek,
                      onPressed: () => setState(() => _offset++),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                Row(
                  children: [
                    for (final (index, day) in days.indexed)
                      Expanded(
                        child: _Day(
                          day,
                          DateTime(
                            start.year,
                            start.month,
                            start.day + index,
                          ).day,
                          active: _offset == 0 && now.weekday == index + 1,
                        ),
                      ),
                  ],
                ),
                if (_offset != 0)
                  TextButton(
                    onPressed: () => setState(() => _offset = 0),
                    child: Text(s.currentWeek),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        EmptyCard(
          icon: Icons.calendar_view_week_outlined,
          title: s.noSchedule,
          description: s.weekHint,
        ),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day(this.name, this.number, {required this.active});

  final String name;
  final int number;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: active,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 1),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: active ? colors.primaryContainer : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(name, style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 3),
            Text(
              '$number',
              style: TextStyle(
                color: active ? colors.onPrimaryContainer : colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

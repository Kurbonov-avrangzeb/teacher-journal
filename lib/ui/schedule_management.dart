// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/teaching_models.dart';
import 'components.dart';
import 'journal_view_model.dart';
import 'schedule_editor.dart';
import 'teaching_content.dart';

Future<void> editSchedule(
  BuildContext context,
  JournalViewModel model,
  DateTime anchor, {
  required bool recurring,
  ScheduleRule? rule,
  int? groupId,
  int? subjectId,
}) async {
  final config = await model.teaching.calendar(anchor);
  final available = (await model.teaching.availableGroups())
      .where(
        (group) =>
            (groupId == null || group.groupId == groupId) &&
            (subjectId == null || group.subjectId == subjectId),
      )
      .toList();
  if (!context.mounted) return;
  final s = context.strings;
  if (available.isEmpty && rule == null) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(s.groupSubjectsRequired)));
    return;
  }
  final today = dayOnly(schoolNow());
  var start = rule == null && recurring
      ? config.year.start
      : rule != null && anchor.isBefore(today)
      ? today
      : dayOnly(anchor);
  if (rule != null) {
    if (start.isBefore(rule.range.start)) start = rule.range.start;
    if (start.isAfter(rule.range.end)) return;
  }
  final end = rule == null
      ? config.year.end
      : (rule.range.end.isBefore(start) ? config.year.end : rule.range.end);
  final groups = {
    for (final group in available) group.id: group,
    for (final group in rule?.groups ?? <TeachingGroup>[])
      if (group.isActive) group.id: group,
  }.values.toList();
  await openScheduleEditor(
    context,
    ScheduleEditor(
      title: !recurring
          ? s.oneOff
          : rule == null
          ? s.newRule
          : s.editRule,
      mode: recurring ? ScheduleEditMode.recurring : ScheduleEditMode.oneTime,
      defaultDate: start,
      otherModeDate: rule == null
          ? (recurring ? dayOnly(anchor) : config.year.start)
          : null,
      endDate: end.isBefore(start) ? start : end,
      initialTime:
          rule?.time ??
          config.bells.firstOrNull ??
          const LessonTime(1, 480, 525),
      weekday:
          rule?.weekday ??
          (config.days.contains(anchor.weekday) ? anchor.weekday : null),
      room: rule?.room ?? '',
      groups: groups,
      initialGroups:
          rule?.groups
              .where((group) => group.isActive)
              .map((group) => group.id)
              .toSet() ??
          (available.length == 1 ? {available.single.id} : const {}),
      bells: config.bells,
      workDays: config.days,
      editingRule: rule != null,
      earliestDate: rule == null ? null : today,
      onSave: (draft) => model.updateTeaching((db) async {
        if (draft.mode == ScheduleEditMode.recurring) {
          await db.saveRule(
            weekday: draft.weekday,
            range: draft.range,
            time: draft.time,
            room: draft.room,
            groupSubjects: draft.groupIds,
            previousId: rule?.id,
            additionalWeekdays: draft.additionalWeekdays,
          );
        } else {
          await db.addLesson(
            draft.range.start,
            draft.time,
            draft.room,
            draft.groupIds,
          );
        }
      }),
    ),
  );
}

class GroupSchedulePage extends StatelessWidget {
  const GroupSchedulePage(
    this.model,
    this.groupId,
    this.name, {
    this.subjectId,
    this.archived = false,
    super.key,
  });
  final JournalViewModel model;
  final int groupId;
  final String name;
  final int? subjectId;
  final bool archived;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: SafeArea(
        child: TeachingContent<List<ScheduleRule>>(
          model: model,
          query: (groupId, subjectId),
          load: () => model.teaching.rules(
            DateRange(DateTime(1900), DateTime(2200)),
            groupId: groupId,
            subjectId: subjectId,
          ),
          builder: (context, rules) => PageList(
            children: [
              if (!archived)
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    onPressed: () => editSchedule(
                      context,
                      model,
                      dayOnly(schoolNow()),
                      recurring: true,
                      groupId: groupId,
                      subjectId: subjectId,
                    ),
                    icon: const Icon(LucideIcons.plus),
                    label: Text(s.assignSchedule),
                  ),
                ),
              const SizedBox(height: 14),
              SectionTitle(s.rules),
              if (rules.isEmpty) Text(s.noRules),
              for (final rule in rules)
                RuleCard(model, rule, archived: archived),
            ],
          ),
        ),
      ),
    );
  }
}

class RuleCard extends StatelessWidget {
  const RuleCard(this.model, this.rule, {this.archived = false, super.key});
  final JournalViewModel model;
  final ScheduleRule rule;
  final bool archived;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final today = dayOnly(schoolNow());
    final editable =
        !archived &&
        !rule.range.end.isBefore(today) &&
        rule.groups.any((group) => group.isActive);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          title: Text(
            rule.groups.map((item) => item.subjectName).toSet().join(', '),
          ),
          subtitle: Text(
            [
              '${dayNames(context)[rule.weekday - 1]} · ${rule.time.label}',
              rule.groups.map((item) => item.groupName).join(', '),
              '${fullDate(rule.range.start)} — ${fullDate(rule.range.end)}',
            ].join('\n'),
          ),
          onTap: () => _manage(context, editable),
          trailing: IconButton(
            tooltip: s.recordActions,
            icon: const Icon(LucideIcons.ellipsisVertical),
            onPressed: () => _manage(context, editable),
          ),
        ),
      ),
    );
  }

  Future<void> _manage(BuildContext context, bool editable) async {
    final s = context.strings;
    final history = await model.teaching.ruleHasHistory(rule.id);
    if (!context.mounted) return;
    final action = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(
          '${dayNames(context)[rule.weekday - 1]} · ${rule.time.label}',
        ),
        children: [
          if (history)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
              child: Text(s.historyArchiveHint),
            ),
          if (editable)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, 'edit'),
              child: Text(s.editRule),
            ),
          if (editable)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, 'stop'),
              child: Text(s.stopRule),
            ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'delete'),
            child: Text(
              s.deleteForever,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
    if (action == null || !context.mounted) return;
    final today = dayOnly(schoolNow());
    if (action == 'edit') {
      await editSchedule(context, model, today, recurring: true, rule: rule);
      return;
    }
    DateTime? date;
    if (action == 'stop') {
      date = await pickDay(context, today, earliest: today);
      if (date == null || !context.mounted) return;
    }
    if (!await confirmAction(
          context,
          action == 'stop' ? s.stopRuleDetails : s.deleteRuleDetails,
        ) ||
        !context.mounted)
      return;
    final ok = await model.updateTeaching(
      (db) =>
          date == null ? db.deleteRule(rule.id) : db.stopRule(rule.id, date),
    );
    if (!ok && context.mounted) showSaveError(context);
  }
}

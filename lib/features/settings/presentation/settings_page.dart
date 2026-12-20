import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/daybook.dart';
import '../../../core/notifications/reminders.dart';
import '../../../core/security/auth_page.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/journal_ui.dart';
import '../../journal/data/journal_repository.dart';
import '../../reflection/data/reflection_service.dart';
import '../../reflection/presentation/model_panel.dart';
import '../data/backups.dart';
import '../data/preferences.dart';
import 'data_settings.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.backups,
    required this.reminders,
    required this.journal,
  });
  final Backups backups;
  final Reminders reminders;
  final JournalRepository journal;
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool busy = false;
  PreferencesCubit get prefs => context.read<PreferencesCubit>();
  Future<void> guard(
    Future<void> Function() operation, {
    bool notification = false,
  }) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await operation();
    } catch (_) {
      if (mounted) {
        context.message(
          notification
              ? context.strings.permissions
              : context.strings.writeError,
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> choose(String key, Map<Object, String> choices) async {
    final selected = await showModalBottomSheet<Object>(
      context: context,
      useSafeArea: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final entry in choices.entries)
              ListTile(
                title: Text(entry.value),
                selected: prefs.state[key] == entry.key,
                onTap: () => Navigator.pop(ctx, entry.key),
              ),
          ],
        ),
      ),
    );
    if (selected != null && mounted) {
      await guard(() => prefs.update(key, selected));
    }
  }

  Future<void> toggle(bool enabled) => guard(() async {
    if (!enabled && await widget.backups.hasLocks()) {
      if (mounted) context.message(context.strings.unlockFirst);
      return;
    }
    if (!mounted || !await authenticate(context) || !mounted) return;
    if (!enabled) {
      await prefs.security.disablePin();
      await prefs.load();
    }
  });

  Future<void> reminders(int minutes, bool nudges) => guard(() async {
    final p = prefs;
    await widget.reminders.apply(
      context.strings,
      minutes,
      nudges,
      request: minutes >= 0 || nudges,
    );
    await p.update('daily', minutes);
    await p.update('nudges', nudges);
  }, notification: true);
  Future<void> pickTime(int minutes, bool nudge) async {
    final initial = minutes < 0 ? 1230 : minutes;
    final value = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    );
    if (value != null && mounted) {
      await reminders(value.hour * 60 + value.minute, nudge);
    }
  }

  Widget section(String title) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(T.xs, T.edge, T.xs, T.sm),
    child: Text(
      title.toUpperCase(),
      style: context.type.labelMedium!.copyWith(
        color: context.tokens.muted,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
  List<Widget> _privacy(PreferencesCubit p) {
    final s = context.strings;
    final delays = {
      0: s.immediate,
      for (final n in [1, 5, 15, 30]) n: s.minutes(n),
    };
    return [
      section(s.privacy),
      SettingsGroup(
        children: [
          SettingsRow(
            icon: 'lock',
            title: s.lock,
            subtitle: s.pin,
            trailing: Switch(value: p.protected, onChanged: toggle),
          ),
          SettingsRow(
            icon: 'key',
            title: s.change,
            onTap: p.protected
                ? () => authenticate(context, change: true)
                : null,
          ),
          if (p.protected)
            SettingsRow(
              icon: 'pinLock',
              title: s.delayLabel,
              subtitle: delays[p.delay],
              onTap: () => choose('delay', delays),
            ),
          SettingsRow(
            icon: 'hidden',
            title: s.hide,
            trailing: Switch(
              value: p.hide,
              onChanged: (v) => guard(() => p.update('hide', v)),
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _model() {
    final s = context.strings;
    return [
      section(s.aiSection),
      SettingsGroup(
        children: [
          Padding(
            padding: const EdgeInsets.all(T.edge),
            child: ModelPanel(context.read<ReflectionService>().model),
          ),
          SettingsRow(
            icon: 'weekly',
            title: s.weekly,
            trailing: Switch(
              value: prefs.state['weekly'] != false,
              onChanged: (v) => guard(() => prefs.update('weekly', v)),
            ),
          ),
          SettingsRow(
            icon: 'offline',
            title: s.offline,
            trailing: const Switch(value: true, onChanged: null),
          ),
        ],
      ),
      const SizedBox(height: T.sm),
      Text(
        s.disclaimer,
        style: context.type.labelMedium!.copyWith(color: context.tokens.muted),
      ),
    ];
  }

  List<Widget> _reminderSettings(Map<String, Object> state) {
    final s = context.strings;
    final daily = state['daily'] as int? ?? -1;
    final nudge = state['nudges'] == true;
    return [
      section(s.reminders),
      SettingsGroup(
        children: [
          SettingsRow(
            icon: 'bell',
            title: s.daily,
            subtitle: daily < 0
                ? s.off
                : TimeOfDay(
                    hour: daily ~/ 60,
                    minute: daily % 60,
                  ).format(context),
            onTap: () => pickTime(daily, nudge),
            trailing: Switch(
              value: daily >= 0,
              onChanged: (v) =>
                  v ? pickTime(daily, nudge) : reminders(-1, nudge),
            ),
          ),
          SettingsRow(
            icon: 'nudge',
            title: s.nudges,
            trailing: Switch(
              value: nudge,
              onChanged: (v) => reminders(daily, v),
            ),
          ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PreferencesCubit>();
    final state = p.state;
    final s = context.strings;
    final theme = {'system': s.system, 'light': s.light, 'dark': s.dark};
    final language = {'system': s.system, 'en': s.english, 'km': s.khmer};
    return SafeArea(
      child: AbsorbPointer(
        absorbing: busy,
        child: ListView(
          padding: const EdgeInsets.all(T.edge),
          children: [
            Text(s.settings, style: context.type.headlineMedium),
            if (busy) const LinearProgressIndicator(),
            ..._privacy(p),
            ..._model(),
            ..._reminderSettings(state),
            section(s.appearance),
            SettingsGroup(
              children: [
                SettingsRow(
                  icon: 'appearance',
                  title: s.theme,
                  subtitle: theme[state['theme'] ?? 'system'],
                  onTap: () => choose('theme', theme),
                ),
                SettingsRow(
                  icon: 'globe',
                  title: s.language,
                  subtitle: language[state['language'] ?? 'system'],
                  onTap: () => choose('language', language),
                ),
              ],
            ),
            section(s.yourData),
            DataSettings(
              backups: widget.backups,
              reminders: widget.reminders,
              journal: widget.journal,
            ),
            const SizedBox(height: T.xl),
          ],
        ),
      ),
    );
  }
}

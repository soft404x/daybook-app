import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/notifications/reminders.dart';
import '../core/security/auth_page.dart';
import '../features/onboarding/presentation/onboarding.dart';
import '../features/settings/data/preferences.dart';
import '../shared/widgets/journal_ui.dart';
import 'theme/daybook.dart';

class Session extends StatefulWidget {
  const Session({super.key, required this.child, this.reminders});
  final Reminders? reminders;
  final Widget child;
  @override
  State<Session> createState() => _SessionState();
}

class _SessionState extends State<Session> with WidgetsBindingObserver {
  late final PreferencesCubit prefs;
  bool ready = false, failed = false, locked = true, obscured = false;
  Stopwatch? away;
  @override
  void initState() {
    super.initState();
    prefs = context.read<PreferencesCubit>();
    WidgetsBinding.instance.addObserver(this);
    unawaited(load());
  }

  Future<void> load() async {
    try {
      await prefs.load();
      if (mounted) {
        setState(() {
          ready = true;
          locked = prefs.protected;
          failed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!ready) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      away ??= Stopwatch()..start();
      if (prefs.hide || prefs.protected) setState(() => obscured = true);
    } else if (state == AppLifecycleState.resumed) {
      refresh();
      final elapsed = away?.elapsed;
      away = null;
      setState(() {
        obscured = false;
        if (prefs.protected &&
            elapsed != null &&
            elapsed >= Duration(minutes: prefs.delay)) {
          locked = true;
        }
      });
    }
  }

  String? reminderLocale;
  void refresh() {
    if (!mounted || !ready || widget.reminders == null) return;
    unawaited(widget.reminders!.refresh(context.strings, prefs));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<PreferencesCubit>();
    if (!ready) {
      return Material(child: failed ? LoadProblem(load) : const NoteSkeleton());
    }
    if (reminderLocale != context.strings.localeName) {
      reminderLocale = context.strings.localeName;
      WidgetsBinding.instance.addPostFrameCallback((_) => refresh());
    }
    final auth = locked && prefs.protected;
    final welcome = !prefs.onboarded;
    final blocked = auth || welcome || obscured;
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: blocked,
          child: ExcludeFocus(excluding: blocked, child: widget.child),
        ),
        if (auth)
          Overlay.wrap(
            child: PinPage(
              mode: PinMode.verify,
              success: () => setState(() => locked = false),
            ),
          )
        else if (welcome)
          const Onboarding(),
        if (obscured) ColoredBox(color: context.tokens.background),
      ],
    );
  }
}

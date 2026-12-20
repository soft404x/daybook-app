import 'dart:async';
import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as zones;
import 'package:timezone/timezone.dart' as tz;

import '../../app/l10n/strings.dart';
import '../../features/journal/data/journal_repository.dart';
import '../../features/settings/data/preferences.dart';

class Reminders {
  Reminders(this.journal);
  final JournalRepository journal;
  StreamSubscription<DateTime?>? _activity;
  Future<void> _pending = Future.value();
  Future<void> _queue = Future.value();
  bool _requesting = false;

  Future<void> _enqueue(Future<void> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.catchError((Object _) {});
    return result;
  }

  Future<void> dispose() async {
    if (_activity == null) return;
    await _activity?.cancel();
    _activity = null;
    await _pending;
  }

  Future<void> refresh(Strings s, PreferencesCubit prefs) async {
    final time = prefs.state['daily'] as int? ?? -1;
    final nudge = prefs.state['nudges'] == true;
    if (_requesting || (time < 0 && !nudge)) return;
    try {
      await apply(s, time, nudge);
    } catch (_) {
      // Only prompt for permission in response to a Settings action.
    }
  }

  static tz.TZDateTime? nudgeTime(
    tz.TZDateTime now,
    DateTime? last,
    int daily,
  ) {
    if (last == null) return null;
    final local = tz.TZDateTime.from(last, now.location);
    final target = tz.TZDateTime(
      now.location,
      local.year,
      local.month,
      local.day + 1,
      21,
      daily == 1260 ? 30 : 0,
    );
    return target.isAfter(now) && !local.isAfter(now) ? target : null;
  }

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  Future<void> _init() async {
    if (_ready) return;
    zones.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_journal'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
    );
    _ready = true;
  }

  static tz.TZDateTime next(tz.TZDateTime now, int minutes) {
    final first = tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      now.day,
      minutes ~/ 60,
      minutes % 60,
    );
    return first.isAfter(now)
        ? first
        : tz.TZDateTime(
            now.location,
            now.year,
            now.month,
            now.day + 1,
            minutes ~/ 60,
            minutes % 60,
          );
  }

  Future<void> apply(
    Strings s,
    int minutes,
    bool nudge, {
    bool request = false,
  }) async {
    _requesting = request;
    try {
      await _enqueue(() => _schedule(s, minutes, nudge, request));
    } finally {
      _requesting = false;
    }
  }

  Future<void> _schedule(
    Strings s,
    int minutes,
    bool nudge,
    bool request,
  ) async {
    await _init();
    if (minutes < 0 && !nudge) {
      await _cancel();
      return;
    }
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (request) {
      if (Platform.isIOS) {
        final ios = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        if (await ios?.requestPermissions(alert: true, sound: true) != true) {
          throw StateError('Notifications disabled');
        }
      } else if (await android?.requestNotificationsPermission() != true) {
        throw StateError('Notifications disabled');
      }
    }
    if (android != null &&
        await android.canScheduleExactNotifications() != true) {
      if (!request || await android.requestExactAlarmsPermission() != true) {
        throw StateError('Exact alarm permission required');
      }
    }
    final name = await PreferencesCubit.device.invokeMethod<String>('timeZone');
    final local = tz.getLocation(name!);
    final now = tz.TZDateTime.now(local);
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'daybook.daily',
        s.reminders,
        importance: Importance.high,
        visibility: NotificationVisibility.private,
      ),
      iOS: const DarwinNotificationDetails(),
    );
    Future<void> schedule(int id, tz.TZDateTime? time, String body) async {
      if (time == null) {
        await _plugin.cancel(id: id);
        return;
      }
      await _plugin.zonedSchedule(
        id: id,
        title: s.app,
        body: body,
        scheduledDate: time,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: id == 1 ? DateTimeComponents.time : null,
      );
    }

    await schedule(1, minutes < 0 ? null : next(now, minutes), s.remindText);
    await dispose();
    if (!nudge) {
      await _plugin.cancel(id: 2);
      return;
    }
    final stream = journal.activity().map((rows) {
      final now = DateTime.now();
      DateTime? latest;
      for (final row in rows) {
        if (!row.createdAt.isAfter(now) &&
            (latest == null || row.createdAt.isAfter(latest))) {
          latest = row.createdAt;
        }
      }
      return latest;
    }).distinct();
    final initial = Completer<void>();
    _activity = stream.listen(
      (last) {
        _pending = _pending
            .then(
              (_) => schedule(
                2,
                nudgeTime(tz.TZDateTime.now(local), last, minutes),
                s.nudgeText,
              ),
            )
            .then((_) {
              if (!initial.isCompleted) initial.complete();
            })
            .catchError((Object error) {
              if (!initial.isCompleted) initial.completeError(error);
            });
      },
      onError: (Object error) {
        if (!initial.isCompleted) initial.completeError(error);
      },
    );
    await initial.future;
  }

  Future<bool> allowProgress() async {
    await _init();
    if (Platform.isIOS) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true) ??
          false;
    }
    return await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission() ??
        false;
  }

  Future<void> progress(String title, int? value) async {
    if (!_ready) return;
    if (value == null) {
      await _plugin.cancel(id: 3);
      return;
    }
    await _plugin.show(
      id: 3,
      title: title,
      body: '$value%',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'daybook.model',
          title,
          showProgress: true,
          maxProgress: 100,
          progress: value,
          onlyAlertOnce: true,
          ongoing: true,
          importance: Importance.low,
          playSound: false,
          enableVibration: false,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: false,
          presentBanner: false,
          presentList: true,
          presentSound: false,
        ),
      ),
    );
  }

  Future<void> cancel() => _enqueue(_cancel);
  Future<void> _cancel() async {
    await dispose();
    await _init();
    await _plugin.cancel(id: 1);
    await _plugin.cancel(id: 2);
  }
}

import 'dart:async';
import 'dart:convert';

import 'package:llamadart/llamadart.dart';

import '../../../core/db/database.dart';
import '../domain/reflection_engine.dart';
import '../domain/rules.dart';
import 'model_manager.dart';

abstract interface class LocalGenerator {
  Future<bool> get available;
  Future<String> generate(String prompt);
  void cancel();
}

// llama.cpp runs on llamadart's native worker. Only a verified local file
// is passed to the runtime, never a model ID, URL or download callback.
class PhoneGenerator implements LocalGenerator {
  PhoneGenerator(this.manager);
  final ModelManager manager;
  LlamaEngine? _engine;
  bool _busy = false, _cancelled = false;
  @override
  Future<bool> get available async =>
      !_busy && await manager.localPath() != null;
  @override
  void cancel() {
    _cancelled = true;
    _engine?.cancelGeneration();
  }

  @override
  Future<String> generate(String prompt) async {
    if (_busy) throw StateError('Busy');
    _busy = true;
    _cancelled = false;
    try {
      final path = await manager.localPath();
      if (path == null) throw StateError('Unavailable');
      final engine = _engine = await LlamaEngine.load(
        LlamaModel(ModelSource.path(path)),
        params: const ModelParams(contextSize: 3072, gpuLayers: 0),
      );
      if (_cancelled || !manager.installed) throw StateError('Cancelled');
      return await engine.create([
        LlamaChatMessage.fromText(role: LlamaChatRole.user, text: prompt),
      ], params: const GenerationParams(maxTokens: 512)).text();
    } finally {
      try {
        await _engine?.dispose();
      } finally {
        _engine = null;
        _busy = false;
      }
    }
  }
}

class LocalLlmEngine implements ReflectionEngine {
  LocalLlmEngine(this.generator, {this.timeout = const Duration(seconds: 30)});
  final LocalGenerator generator;
  final Duration timeout;
  bool _running = false;
  @override
  Future<bool> get isReady async => !_running && await generator.available;
  static bool safe(String value) =>
      !danger(value) &&
      !RegExp(
        r'https?:|www\.|<|>|\b(?:medical|medication|therapy|diagnos\w*|depress\w*|disorder|anxiety|treatment|prescri\w*|therapist|must|should|doctor|pills?|dosage|drugs?)\b|វេជ្ជ|ព្យាបាល|ថ្នាំ|ជំងឺ|រោគ',
        caseSensitive: false,
      ).hasMatch(value);
  Future<List<WeeklyInsight>> _ask(
    List<Entry> rows, {
    bool weekly = false,
  }) async {
    if (_running ||
        rows.isEmpty ||
        rows.any((e) => e.isLocked || danger(content(e)))) {
      throw const FormatException();
    }
    _running = true;
    final s = language(rows);
    final actions = [s.detailStep, s.repeatJoy, s.lightStep];
    final notes = [
      for (final e in rows.take(7))
        {
          'day': e.createdAt.weekday,
          'mood': e.mood?.score,
          'note': String.fromCharCodes(
            content(e).runes.take(weekly ? 160 : 900),
          ),
        },
    ];
    final shape = weekly
        ? '[{"type":"pattern|win|idea","headline":"...","body":"...","action":0}]'
        : '{"body":"...","action":0}';
    final prompt =
        '${s.localPrompt} $shape\n${jsonEncode(actions)}\n${jsonEncode(notes)}';
    bool expired = false;
    String field(dynamic v, int limit) {
      if (v is! String ||
          !RegExp(r'[a-zA-Zក-៿]').hasMatch(v) ||
          v.trim().isEmpty ||
          v.length > limit ||
          khmer(v) != (s.localeName == 'km') ||
          !safe(v)) {
        throw const FormatException();
      }
      return v.trim();
    }

    WeeklyInsight read(dynamic item) {
      if (item is! Map || item.length != (weekly ? 4 : 2)) {
        throw const FormatException();
      }
      final body = field(item['body'], 420);
      final sentences = RegExp(r'[.!?។]+(?:\s|$)').allMatches(body).length;
      if (RegExp(
        r'\b(?:try|take|stop|avoid|consider|seek|recommend|need to|you can|talk to)\b|សូម|គួរ|ត្រូវតែ',
        caseSensitive: false,
      ).hasMatch(body)) {
        throw const FormatException();
      }
      if (sentences < 2 || sentences > 3 || !RegExp(r'[.!?។]$').hasMatch(body)) {
        throw const FormatException();
      }
      final action = actions[item['action'] as int];
      return WeeklyInsight(
        weekly
            ? InsightType.values.byName(item['type'] as String)
            : InsightType.idea,
        weekly ? field(item['headline'], 90) : '',
        body,
        action,
      );
    }

    Future<List<WeeklyInsight>> run() async {
      for (var i = 0; i < 2 && !expired; i++) {
        try {
          final raw = await generator.generate(
            i == 0 ? prompt : '$prompt\n${s.localPrompt} $shape',
          );
          final data = jsonDecode(raw);
          if (!weekly) return [read(data)];
          if (data is! List || data.isEmpty || data.length > 5) {
            throw const FormatException();
          }
          return data.map(read).toList();
        } catch (_) {
          if (i == 1) rethrow;
        }
      }
      throw const FormatException();
    }

    try {
      return await run().timeout(
        timeout,
        onTimeout: () {
          expired = true;
          generator.cancel();
          throw TimeoutException('Local inference');
        },
      );
    } finally {
      _running = false;
    }
  }

  @override
  Future<EntryReflection> reflectOnEntry(Entry entry) async =>
      (await _ask([entry])).first;
  @override
  Future<List<WeeklyInsight>> weeklyInsights(List<Entry> week) =>
      _ask(week, weekly: true);
  @override
  Future<String> weekSummary(List<Entry> week) async =>
      (await _ask(week, weekly: true)).first.body;
}

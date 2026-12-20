import 'dart:convert';

import '../../../core/db/database.dart';

abstract class ReflectionEngine {
  Future<bool> get isReady;
  Future<EntryReflection> reflectOnEntry(Entry entry);
  Future<List<WeeklyInsight>> weeklyInsights(List<Entry> week);
  Future<String> weekSummary(List<Entry> week);
}

class EntryReflection {
  const EntryReflection(this.body, this.action);
  final String body, action;
  String encode() => jsonEncode({'body': body, 'action': action});
  static EntryReflection decode(String raw) {
    try {
      final map = jsonDecode(raw) as Map;
      return EntryReflection(map['body'] as String, map['action'] as String);
    } catch (_) {
      return EntryReflection(raw, '');
    }
  }
}

class WeeklyInsight extends EntryReflection {
  const WeeklyInsight(this.type, this.headline, super.body, super.action);
  final InsightType type;
  final String headline;
}

bool khmer(String text) => RegExp(r'[ក-៿]').hasMatch(text);
String content(Entry e) => '${e.title}\n${e.body}';
bool danger(String text) {
  final normalized = text
      .toLowerCase()
      .replaceAll(RegExp(r'[\u200b-\u200f]'), '')
      .replaceAll(RegExp(r"[^a-zក-៿]+"), ' ');
  return RegExp(
    r'suicid|kill (myself|me|him|her|them|someone)|end (my life|it all)|take my (own )?life|want to die|can t go on|don t want to wake up|can t keep myself safe|better off dead|end it tonight|want it all to end|wish i (was|were) dead|don t want to (live|be alive|be here anymore)|don t feel safe|wish i wouldn t wake up|i might die|planning to die|going to die|want to stop living|hurt (myself|someone|me)|harm myself|self harm|hurting myself|harming myself|cut myself|overdos|in (immediate )?danger|going to attack|being followed|someone is following me|he hit me|she hit me|trying to kill|want to disappear|not safe|unsafe|threaten(ed|ing) (to kill|me)|being (abused|attacked)|សម្លាប់ខ្លួន|សំលាប់ខ្លួន|ចង់ស្លាប់|មិនចង់រស់|ធ្វើបាបខ្លួន|គ្រោះថ្នាក់|មិនមានសុវត្ថិភាព|ចង់បញ្ចប់ជីវិត',
  ).hasMatch(normalized);
}

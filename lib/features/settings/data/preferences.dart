import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/security/protection.dart';

abstract interface class Preferences {
  Future<Map<String, Object>> load();
  Future<void> set(String key, Object value);
  Future<void> clear();
}

class DevicePreferences implements Preferences {
  final _prefs = SharedPreferencesAsync();
  @override
  Future<Map<String, Object>> load() async {
    final result = await _prefs.getAll();
    return {
      for (final entry in result.entries)
        if (entry.key.startsWith('daybook.'))
          entry.key.substring(8): entry.value!,
    };
  }

  @override
  Future<void> set(String key, Object value) async {
    final name = 'daybook.$key';
    if (value is int) {
      await _prefs.setInt(name, value);
    } else if (value is bool) {
      await _prefs.setBool(name, value);
    } else {
      await _prefs.setString(name, value as String);
    }
  }

  @override
  Future<void> clear() async {
    final keys = await load();
    if (keys.isNotEmpty) {
      await _prefs.clear(allowList: keys.keys.map((k) => 'daybook.$k').toSet());
    }
  }
}

class MemoryPreferences implements Preferences {
  final _values = <String, Object>{};
  @override
  Future<Map<String, Object>> load() async => Map.of(_values);
  @override
  Future<void> set(String key, Object value) async {
    _values[key] = value;
  }

  @override
  Future<void> clear() async => _values.clear();
}

class PreferencesCubit extends Cubit<Map<String, Object>> {
  PreferencesCubit(this.prefs, this.security, {this.native = true}) : super({});
  static const device = MethodChannel('daybook/device');
  final Preferences prefs;
  final Protection security;
  final bool native;
  bool get protected => state['protected'] == true;
  bool get hide => state['hide'] != false;
  int get delay => state['delay'] as int? ?? 0;
  bool get onboarded => state['welcome'] == true;
  Future<void> load() async {
    final values = await prefs.load();
    values['protected'] = await security.configured;
    if (native) {
      await device.invokeMethod<void>('privateScreen', values['hide'] != false);
    }
    emit(values);
  }

  Future<void> update(String key, Object value) async {
    if (key == 'hide' && native) {
      await device.invokeMethod<void>('privateScreen', value);
    }
    await prefs.set(key, value);
    emit({...state, key: value});
  }

  Future<void> setPin(String pin) async {
    await security.setPin(pin);
    emit({...state, 'protected': true});
  }

  Future<void> reset() async {
    await prefs.clear();
    await security.erase();
    await load();
  }
}

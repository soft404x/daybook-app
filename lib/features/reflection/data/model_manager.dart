import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';

import '../../../app/l10n/strings.dart';
import '../../../core/notifications/reminders.dart';
import '../../settings/data/preferences.dart';

enum ModelStatus {
  absent,
  downloading,
  paused,
  installed,
  memory,
  wifi,
  unsupported,
  permission,
  failed,
}

typedef ModelState = ({ModelStatus status, int percent});

class ModelManager extends Cubit<ModelState> {
  ModelManager(this.notifications, this.prefs)
    : super((status: ModelStatus.absent, percent: 0)) {
    initialized = _inspect();
  }
  static const name = 'Qwen2.5 0.5B';
  static const size = 491400032;
  static const digest =
      '74a4da8c9fdbcd15bd1f6d01d621410d31c6fc00986f5eb687824e7b93d7a9db';
  static final url = Uri.https(
    'huggingface.co',
    '/Qwen/Qwen2.5-0.5B-Instruct-GGUF/resolve/9217f5db79a29953eb74d5343926648285ec7e67/qwen2.5-0.5b-instruct-q4_k_m.gguf',
  );
  final Reminders notifications;
  final PreferencesCubit prefs;
  late final Future<void> initialized;
  File? _model;
  File get _part => File('${_model!.path}.part');
  HttpClient? _client;
  bool _pause = false;
  Future<void>? _task;
  bool get wifiOnly => prefs.state['wifiOnly'] != false;
  bool get installed => state.status == ModelStatus.installed;
  void _set(ModelStatus status, [int bytes = 0]) {
    if (!isClosed) emit((status: status, percent: bytes * 100 ~/ size));
  }

  Future<void> _inspect() async {
    if (!prefs.native) return;
    try {
      final dir = await getApplicationSupportDirectory();
      _model = File('${dir.path}/qwen-0.5b-q4.gguf');
      if (await _model!.exists() && await _model!.length() == size) {
        _set(ModelStatus.installed, size);
      } else if (await _part.exists()) {
        _set(ModelStatus.paused, await _part.length());
      }
    } catch (_) {
      _set(ModelStatus.failed);
    }
  }

  Future<Map<String, dynamic>> resources() async =>
      await PreferencesCubit.device.invokeMapMethod<String, dynamic>(
        'resources',
      ) ??
      {};
  Future<String?> localPath() async {
    await initialized;
    if (!installed) return null;
    final info = await resources();
    return info['supported'] == true &&
            info['ram'] >= 2000000000 &&
            await _model!.exists()
        ? _model!.path
        : null;
  }

  Future<void> remove() async {
    await initialized;
    pause();
    await _task;
    if (_model != null) {
      for (final file in [_model!, _part]) {
        if (await file.exists()) await file.delete();
      }
    }
    _set(ModelStatus.absent);
  }

  void pause() {
    _pause = true;
    _client?.close(force: true);
  }

  Future<void> start(Strings s) {
    if (_task != null) return _task!;
    _pause = false;
    return _task = _download(s).whenComplete(() {
      _task = null;
    });
  }

  static Future<bool> verify(String path, {String expected = digest}) =>
      Isolate.run(() async {
        final sink = Sha256().newHashSink();
        await for (final bytes in File(path).openRead()) {
          sink.add(bytes);
        }
        sink.close();
        final hash = await sink.hash();
        return hash.bytes
                .map((b) => b.toRadixString(16).padLeft(2, '0'))
                .join() ==
            expected;
      });
  Future<void> _download(Strings s) async {
    await initialized;
    if (installed) return;
    if (_model == null) {
      await _inspect();
      if (_model == null || installed) return;
    }
    var offset = 0;
    var notified = false;
    try {
      if (await _part.exists()) offset = await _part.length();
      if (offset > size) {
        await _part.delete();
        offset = 0;
      }
      _set(ModelStatus.downloading, offset);
      final info = await resources();
      if (info['supported'] != true) {
        return _set(ModelStatus.unsupported, offset);
      }
      if (info['free'] < 700000000 - offset || info['ram'] < 2000000000) {
        return _set(ModelStatus.memory, offset);
      }
      if (wifiOnly && info['wifi'] != true) {
        return _set(ModelStatus.wifi, offset);
      }
      if (!await notifications.allowProgress()) {
        return _set(ModelStatus.permission, offset);
      }
      notified = true;
      await notifications.progress(s.modelProgress, state.percent);
      if (wifiOnly && (await resources())['wifi'] != true) {
        return _set(ModelStatus.wifi, offset);
      }
      if (offset < size && !_pause) {
        final client = _client = HttpClient()
          ..connectionTimeout = const Duration(seconds: 20)
          ..autoUncompress = false;
        final request = await client.getUrl(url);
        request.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
        if (offset > 0) request.headers.set('Range', 'bytes=$offset-');
        final response = await request.close().timeout(
          const Duration(seconds: 30),
        );
        if (response.statusCode == 200) {
          offset = 0;
        } else if (response.statusCode != 206 ||
            !validRange(response.headers.value('content-range'), offset)) {
          throw const FormatException();
        }
        if (response.contentLength >= 0 &&
            response.contentLength != size - offset) {
          throw const FormatException();
        }
        final out = await _part.open(
          mode: offset == 0 ? FileMode.write : FileMode.append,
        );
        final check = Stopwatch()..start();
        try {
          await for (final chunk in response.timeout(
            const Duration(seconds: 30),
          )) {
            if (_pause) break;
            if (wifiOnly && check.elapsedMilliseconds >= 750) {
              if ((await resources())['wifi'] != true) {
                return _set(ModelStatus.wifi, offset);
              }
              check.reset();
            }
            if (offset + chunk.length > size) throw const FormatException();
            await out.writeFrom(chunk);
            offset += chunk.length;
            if (offset * 100 ~/ size != state.percent) {
              _set(ModelStatus.downloading, offset);
              await notifications.progress(s.modelProgress, state.percent);
            }
          }
        } finally {
          await out.close();
        }
      }
      if (_pause) return _set(ModelStatus.paused, offset);
      if (offset != size) throw const FormatException();
      if (!await verify(_part.path)) {
        await _part.delete();
        offset = 0;
        throw const FormatException();
      }
      if (_pause) return _set(ModelStatus.paused, offset);
      await _part.rename(_model!.path);
      _set(ModelStatus.installed, size);
    } catch (_) {
      _set(_pause ? ModelStatus.paused : ModelStatus.failed, offset);
    } finally {
      _client?.close(force: true);
      _client = null;
      if (notified) {
        try {
          await notifications.progress(s.modelProgress, null);
        } catch (_) {
          /* OS discarded notification */
        }
      }
    }
  }

  static bool validRange(String? header, int offset) =>
      header == 'bytes $offset-${size - 1}/$size';
  @override
  Future<void> close() async {
    pause();
    await _task;
    await super.close();
  }
}

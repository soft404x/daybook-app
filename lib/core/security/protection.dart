import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

class DeviceStore implements SecretStore {
  const DeviceStore();
  static const _store = FlutterSecureStorage();
  @override
  Future<String?> read(String key) => _store.read(key: key);
  @override
  Future<void> write(String key, String value) =>
      _store.write(key: key, value: value);
  @override
  Future<void> remove(String key) => _store.delete(key: key);
}

class EphemeralStore implements SecretStore {
  final _values = <String, String>{};
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }
}

List<int> randomSalt() {
  final rng = Random.secure();
  return List.generate(16, (_) => rng.nextInt(256));
}

Future<List<int>> derive(String input, List<int> salt) => Isolate.run(() async {
  final algorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 600000,
    bits: 256,
  );
  final key = await algorithm.deriveKey(
    secretKey: SecretKey(utf8.encode(input)),
    nonce: salt,
  );
  return key.extractBytes();
});

class Envelope {
  Envelope(this.key);
  final SecretKey key;
  static final _cipher = AesGcm.with256bits();
  Future<String> seal(String text, String context) async {
    final box = await _cipher.encrypt(
      utf8.encode(text),
      secretKey: key,
      aad: utf8.encode(context),
    );
    return base64Encode(box.concatenation());
  }

  Future<String> open(String encoded, String context) async {
    final box = SecretBox.fromConcatenation(
      base64Decode(encoded),
      nonceLength: 12,
      macLength: 16,
    );
    return utf8.decode(
      await _cipher.decrypt(box, secretKey: key, aad: utf8.encode(context)),
    );
  }
}

class Protection {
  Protection(this.store);
  final SecretStore store;
  static const _pin = 'daybook.pin.v1',
      _data = 'daybook.data.v1',
      _attempts = 'daybook.failures';
  Future<bool> get configured async => await store.read(_pin) != null;

  Future<void> setPin(String pin) async {
    if (!RegExp(r'^[0-9]{4}$').hasMatch(pin)) throw const FormatException();
    final salt = randomSalt();
    final digest = await derive(pin, salt);
    await store.write(
      _pin,
      jsonEncode([base64Encode(salt), base64Encode(digest)]),
    );
    await store.remove(_attempts);
  }

  Future<bool> verify(String pin) async {
    final raw = await store.read(_pin);
    if (raw == null) return false;
    final failures = jsonDecode(await store.read(_attempts) ?? '[0,0]') as List;
    if (DateTime.now().millisecondsSinceEpoch < (failures.last as int)) {
      throw const PinDelay();
    }
    final record = jsonDecode(raw) as List;
    final actual = await derive(pin, base64Decode(record.first as String));
    final match =
        SecretKeyData(actual) ==
        SecretKeyData(base64Decode(record.last as String));
    if (match) {
      await store.remove(_attempts);
      return true;
    }
    final n = (failures.first as int) + 1;
    final wait = n < 5 ? 0 : 30 * (1 << min(n - 5, 5));
    await store.write(
      _attempts,
      jsonEncode([
        n,
        DateTime.now().add(Duration(seconds: wait)).millisecondsSinceEpoch,
      ]),
    );
    return false;
  }

  Future<Envelope>? _creating;
  Future<Envelope> envelope({bool create = false}) async {
    final existing = await store.read(_data);
    if (existing != null) return Envelope(SecretKey(base64Decode(existing)));
    if (!create) throw StateError('Key unavailable');
    return _creating ??= _create().whenComplete(() {
      _creating = null;
    });
  }

  Future<Envelope> _create() async {
    final key = await AesGcm.with256bits().newSecretKey();
    await store.write(_data, base64Encode(await key.extractBytes()));
    return Envelope(key);
  }

  Future<void> disablePin() async {
    await store.remove(_pin);
    await store.remove(_attempts);
  }

  Future<void> erase() async {
    for (final name in [_data, _pin, _attempts]) {
      await store.remove(name);
    }
  }
}

class PinDelay implements Exception {
  const PinDelay();
}

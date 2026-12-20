import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/db/database.dart';
import '../../../core/security/vault.dart';
import '../../../shared/models/note.dart';
import '../../journal/data/journal_repository.dart';

enum SaveState { clean, dirty, saved, busy, failed, photoError, done }

class EditorCubit extends Cubit<({SaveState status, int revision})> {
  EditorCubit(
    this.repository,
    EntryDetails? initial, {
    DateTime? selectedDate,
    int? folderId,
  }) : super((status: SaveState.clean, revision: 0)) {
    final entry = initial?.entry;
    originalId = entry == null
        ? null
        : entry.draft
        ? entry.draftOf
        : entry.id;
    draftId = entry?.draft == true ? entry!.id : null;
    collectionId = entry == null ? folderId : entry.collectionId;
    final now = DateTime.now();
    date =
        entry?.createdAt ??
        (selectedDate == null
            ? now
            : DateTime(
                selectedDate.year,
                selectedDate.month,
                selectedDate.day,
                now.hour,
                now.minute,
                now.second,
              ));
    title = entry?.title ?? '';
    reflection = entry?.aiReflection;
    body = entry?.body ?? '';
    mood = entry?.mood;
    color = entry?.noteColor ?? NoteColor.yellow;
    tags = [...?initial?.tags];
    photo = initial?.photo;
  }
  final JournalRepository repository;
  void _set(SaveState status) => emit((status: status, revision: _revision));
  late final int? originalId, collectionId;
  late final DateTime date;
  late int? draftId;
  late String title, body;
  String? reflection;
  Entry get snapshot => Entry(
    id: originalId ?? 0,
    title: title,
    body: body,
    mood: mood,
    noteColor: color,
    createdAt: date,
    updatedAt: date,
    isLocked: false,
    draft: true,
    aiReflection: reflection,
  );
  int voiceRevision = 0;
  void appendVoice(String words) {
    voiceRevision++;
    change(body: body.isEmpty ? words : '${body.trimRight()} $words');
  }

  void remember(String value) {
    if (isClosed || busy) return;
    reflection = value;
    change();
  }

  late NoteColor color;
  late Mood? mood;
  late List<String> tags;
  Uint8List? photo;
  Timer? _timer;
  int _revision = 0, _written = 0;
  Future<void> _writes = Future.value();
  bool get busy =>
      state.status == SaveState.busy || state.status == SaveState.done;
  bool get canSave =>
      title.trim().isNotEmpty || body.trim().isNotEmpty || photo != null;
  int get wordCount => RegExp(r'\S+').allMatches(body).length;

  void change({String? title, String? body, NoteColor? color, Mood? mood}) {
    if (busy) return;
    if (title != null || body != null || mood != null) reflection = null;
    this.title = title ?? this.title;
    this.body = body ?? this.body;
    this.color = color ?? this.color;
    if (mood != null) this.mood = this.mood == mood ? null : mood;
    _revision++;
    _set(SaveState.dirty);
    // A bounded interval also saves during continuous typing.
    _timer ??= Timer(const Duration(seconds: 3), () {
      _timer = null;
      unawaited(flush());
    });
  }

  void addTag(String input) {
    final name = input.trim().replaceFirst(RegExp('^#+'), '').trim();
    if (name.isEmpty ||
        tags.any((s) => s.toLowerCase() == name.toLowerCase())) {
      return;
    }
    tags.add(name);
    change();
  }

  void removeTag(String name) {
    tags.remove(name);
    change();
  }

  void removePhoto() {
    photo = null;
    change();
  }

  Future<void> pickPhoto() async {
    try {
      final files = await FilePicker.pickFiles(type: FileType.image);
      if (files.isEmpty) return;
      final file = files.single;
      const limit = 10000000;
      if ((await file.length() ?? limit) >= limit) {
        throw const FormatException();
      }
      final bytes = await file.readAsBytes();
      if (bytes.length >= limit) throw const FormatException();
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 1);
      codec.dispose();
      if (isClosed || busy) return;
      photo = bytes;
      change();
    } catch (_) {
      if (!isClosed && !busy) _set(SaveState.photoError);
    } finally {
      try {
        await FilePicker.clearTemporaryFiles();
      } catch (_) {
        // Some platforms provide direct read access without a picker cache.
      }
    }
  }

  Future<void> flush() => _queue(finish: false);
  bool locked = false;
  Future<void> finish({
    bool publish = false,
    bool discard = false,
    Vault? vault,
  }) {
    if (busy || publish && !canSave) return Future.value();
    _timer?.cancel();
    _timer = null;
    _set(SaveState.busy);
    return _queue(
      finish: true,
      publish: publish,
      discard: discard,
      vault: vault,
    );
  }

  // Serialize timer, lifecycle and explicit writes. Never let an older
  // autosave recreate a draft after the final transaction has completed.
  Future<void> _queue({
    required bool finish,
    Vault? vault,
    bool publish = false,
    bool discard = false,
  }) {
    if (!finish && busy) return _writes;
    return _writes = _writes.then((_) async {
      if (isClosed) return;
      final version = _revision;
      try {
        if (discard) {
          if (draftId != null) await repository.delete(draftId!);
        } else if (publish || _written != version) {
          if (!publish && !canSave && tags.isEmpty && originalId == null) {
            if (draftId != null) await repository.delete(draftId!);
            draftId = null;
          } else {
            final id = await repository.save(
              lockWith: vault,
              reflection: reflection,
              id: publish ? originalId ?? draftId : draftId,
              title: title,
              body: body,
              color: color,
              mood: mood,
              tags: List.of(tags),
              collectionId: collectionId,
              createdAt: date,
              draft: !publish,
              draftOf: publish ? null : originalId,
              replaceDraft: publish && originalId != null ? draftId : null,
              photo: Value(photo),
            );
            if (!publish) draftId = id;
          }
          _written = version;
        }
        if (isClosed) return;
        if (finish) {
          locked = vault != null;
          _set(SaveState.done);
        } else if (!busy && version == _revision && draftId != null) {
          _set(SaveState.saved);
        }
      } catch (_) {
        if (!isClosed && (finish || !busy)) _set(SaveState.failed);
      }
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}

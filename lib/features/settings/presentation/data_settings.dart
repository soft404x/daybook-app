import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/daybook.dart';
import '../../../core/notifications/reminders.dart';
import '../../../core/security/auth_page.dart';
import '../../../core/security/locked_notes.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/journal_ui.dart';
import '../../journal/data/journal_repository.dart';
import '../../reflection/data/reflection_service.dart';
import '../data/backups.dart';
import '../data/journal_pdf.dart';
import '../data/preferences.dart';

enum _Format { encrypted, plain, pdf }

class DataSettings extends StatefulWidget {
  const DataSettings({
    super.key,
    required this.backups,
    required this.journal,
    required this.reminders,
  });
  final Backups backups;
  final JournalRepository journal;
  final Reminders reminders;
  @override
  State<DataSettings> createState() => _DataSettingsState();
}

class _DataSettingsState extends State<DataSettings> {
  bool busy = false;
  Future<void> run(Future<bool> Function() action) async {
    if (busy) return;
    setState(() => busy = true);
    final s = context.strings;
    try {
      if (context.read<PreferencesCubit>().protected &&
          !await authenticate(context)) {
        return;
      }
      if (!mounted) return;
      if (await action() && mounted) context.message(s.completed);
    } catch (_) {
      if (mounted) context.message(s.backupError);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<String?> password({bool creating = false}) async {
    final s = context.strings;
    var value = '', again = '';
    return showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => AlertDialog(
          title: Text(s.passwordLabel),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (creating) Text(s.passwordHint),
              TextField(
                autofocus: true,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(labelText: s.passwordLabel),
                onChanged: (v) => update(() => value = v),
              ),
              if (creating)
                TextField(
                  obscureText: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(labelText: s.repeatPassword),
                  onChanged: (v) => update(() => again = v),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(s.cancel),
            ),
            FilledButton(
              onPressed:
                  value.isEmpty ||
                      creating && (value.length < 12 || value != again)
                  ? null
                  : () => Navigator.pop(ctx, value),
              child: Text(s.continueAction),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> export() async {
    final s = context.strings;
    final locked = await widget.backups.hasLocks();
    if (!mounted) return false;
    final format = await showModalBottomSheet<_Format>(
      context: context,
      useSafeArea: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(s.encryptedBackup),
              onTap: () => Navigator.pop(ctx, _Format.encrypted),
            ),
            if (!locked)
              ListTile(
                title: Text(s.plainBackup),
                onTap: () => Navigator.pop(ctx, _Format.plain),
              ),
            ListTile(
              title: Text(s.pdfExport),
              subtitle: Text(s.pdfHint),
              onTap: () => Navigator.pop(ctx, _Format.pdf),
            ),
          ],
        ),
      ),
    );
    if (format == null || !mounted) return false;
    String? pass;
    if (format == _Format.encrypted) {
      pass = await password(creating: true);
      if (pass == null) return false;
    } else if (!await confirmAction(context, s.exportBackup, s.plainWarning)) {
      return false;
    }
    final pdf = format == _Format.pdf;
    final Uint8List bytes = pdf
        ? await journalPdf(widget.journal, s.localeName)
        : await widget.backups.export(password: pass);
    if (!mounted) return false;
    final result = await FilePicker.saveFile(
      fileName: pdf ? 'Daybook.pdf' : 'Daybook.json',
      bytes: bytes,
      mimeType: pdf ? 'application/pdf' : 'application/json',
    );
    return result != null;
  }

  Future<bool> restore() async {
    final s = context.strings;
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (files.isEmpty || !mounted) return false;
    final Json input;
    try {
      if ((await files.single.length() ?? Backups.maxSize + 1) >
          Backups.maxSize) {
        throw const FormatException();
      }
      input = widget.backups.parse(await files.single.readAsBytes());
    } finally {
      try {
        await FilePicker.clearTemporaryFiles();
      } catch (_) {
        /* Direct readers have no cache. */
      }
    }
    if (!mounted) return false;
    String? pass;
    if (input.containsKey('sealed')) {
      pass = await password();
      if (pass == null || !mounted) return false;
    }
    if (!mounted ||
        !await confirmAction(context, s.importBackup, s.replaceWarning)) {
      return false;
    }
    await widget.backups.restore(
      input,
      password: pass,
      setupPin: () async => mounted && await authenticate(context),
    );
    return true;
  }

  Future<bool> erase() async {
    final prefs = context.read<PreferencesCubit>();
    final s = context.strings;
    if (!await confirmAction(context, s.deleteAll, s.deleteWarning)) {
      return false;
    }
    if (!mounted) return false;
    await context.read<ReflectionService>().model.remove();
    if (prefs.native) await widget.reminders.cancel();
    await widget.backups.erase();
    await prefs.reset();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Column(
      children: [
        if (busy) const LinearProgressIndicator(),
        AbsorbPointer(
          absorbing: busy,
          child: SettingsGroup(
            children: [
              SettingsRow(
                icon: 'export',
                title: s.exportBackup,
                subtitle: s.backupHint,
                onTap: () => run(export),
              ),
              SettingsRow(
                icon: 'import',
                title: s.importBackup,
                onTap: () => run(restore),
              ),
              SettingsRow(
                icon: 'delete',
                title: s.deleteAll,
                onTap: () => run(erase),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

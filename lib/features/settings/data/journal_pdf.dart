import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../journal/data/journal_repository.dart';

// Render with Flutter's bundled fonts so Khmer shaping matches the journal.
Future<Uint8List> journalPdf(JournalRepository journal, String locale) async {
  final entries = await journal.published();
  if (entries.isEmpty) throw StateError('Empty journal');
  final doc = pw.Document();
  const width = 1000.0, height = 1450.0;
  await initializeDateFormatting(locale);
  final date = DateFormat.yMMMMd(locale).add_jm();
  for (final e in entries) {
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        style: const TextStyle(
          fontFamily: 'Inter',
          fontFamilyFallback: ['Noto Sans Khmer'],
          fontSize: 28,
          height: 1.5,
          color: Color(0xff111113),
        ),
        children: [
          TextSpan(
            text: '${date.format(e.createdAt)}\n',
            style: const TextStyle(fontSize: 23),
          ),
          TextSpan(
            text: '${e.title}\n\n',
            style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
          ),
          TextSpan(text: e.body),
        ],
      ),
    )..layout(maxWidth: width);
    final lines = painter.computeLineMetrics();
    var start = 0.0;
    for (var i = 0; i < lines.length; i++) {
      final bottom = lines[i].baseline + lines[i].descent;
      if (i + 1 < lines.length &&
          bottom + lines[i + 1].height - start < height) {
        continue;
      }
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder)
        ..clipRect(Rect.fromLTWH(0, 0, width, bottom - start));
      painter.paint(canvas, Offset(0, -start));
      final picture = recorder.endRecording();
      final image = await picture.toImage(width.toInt(), height.toInt());
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      picture.dispose();
      final page = pw.MemoryImage(bytes!.buffer.asUint8List());
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (_) => pw.Image(page, fit: pw.BoxFit.contain),
        ),
      );
      start = bottom;
    }
    painter.dispose();
  }
  return doc.save();
}

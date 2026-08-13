import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../data/store.dart';
import '../logic/finance_logic.dart';
import '../logic/trip_calc.dart';
import '../models/finance.dart';
import '../models/travel.dart';
import '../widgets/format.dart';

// ---------- util umum ----------

/// Bersihkan karakter non-ASCII agar aman untuk font PDF bawaan (Helvetica).
String _ascii(String s) => s
    .replaceAll('–', '-')
    .replaceAll('—', '-')
    .replaceAll('•', '-')
    .replaceAll('✓', 'v')
    .replaceAll('⚠', '!')
    .replaceAll('→', '->')
    .replaceAll(RegExp(r'[^\x00-\x7F]'), '');

const _teal = PdfColor.fromInt(0xFF3E6B63);
const _gold = PdfColor.fromInt(0xFFA98518);
const _ink = PdfColor.fromInt(0xFF3A342A);
const _soft = PdfColor.fromInt(0xFF8A8172);
const _line = PdfColor.fromInt(0xFFE7DFCC);
const _incomeC = PdfColor.fromInt(0xFF4E7A5A);
const _expenseC = PdfColor.fromInt(0xFFB5544E);

String _slug(String s) {
  final r = s.replaceAll(RegExp(r'[^\w]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  return r.isEmpty ? 'rumahkita' : (r.length > 40 ? r.substring(0, 40) : r);
}

Future<String> _writeTemp(List<int> bytes, String filename) async {
  final dir = await getTemporaryDirectory();
  final f = File('${dir.path}/$filename');
  await f.writeAsBytes(bytes, flush: true);
  return f.path;
}

Future<void> _sharePdf(Uint8List bytes, String filename) async {
  await Printing.sharePdf(bytes: bytes, filename: filename);
}

Future<void> _shareFile(List<int> bytes, String filename) async {
  final path = await _writeTemp(bytes, filename);
  await Share.shareXFiles([XFile(path)]);
}

/// Render halaman pertama PDF → JPG lalu bagikan.
Future<void> _shareAsJpg(Uint8List pdfBytes, String filename) async {
  await for (final page in Printing.raster(pdfBytes, pages: [0], dpi: 150)) {
    final png = await page.toPng();
    final decoded = img.decodePng(png);
    if (decoded == null) break;
    final jpg = img.encodeJpg(decoded, quality: 92);
    await _shareFile(jpg, filename);
    return;
  }
}

// ---------- komponen PDF ----------

pw.Widget _pdfHeader(String title, String subtitle) => pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(18),
      decoration: const pw.BoxDecoration(color: _teal),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text(_ascii(title),
            style: pw.TextStyle(
                color: PdfColors.white,
                fontSize: 20,
                fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        pw.Text(_ascii(subtitle),
            style: const pw.TextStyle(
                color: PdfColor.fromInt(0xFFDDECE8), fontSize: 11)),
      ]),
    );

pw.Widget _sectionTitle(String t) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 16, bottom: 8),
      child: pw.Text(_ascii(t),
          style: pw.TextStyle(
              fontSize: 14, fontWeight: pw.FontWeight.bold, color: _ink)),
    );

pw.Widget _footer() => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 24),
      child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Text('RumahKita - Anchor of Serenity',
            style: pw.TextStyle(fontSize: 9, color: _soft)),
        pw.Text('dibuat ${_ascii(tanggal(DateTime.now()))}',
            style: pw.TextStyle(fontSize: 9, color: _soft)),
      ]),
    );

pw.Widget _kvRow(String k, String v, {PdfColor? color, bool bold = false}) =>
    pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Text(_ascii(k), style: pw.TextStyle(fontSize: 11, color: _soft)),
        pw.Text(_ascii(v),
            style: pw.TextStyle(
                fontSize: bold ? 13 : 11,
                color: color ?? _ink,
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
      ]),
    );

// ================= ANGGARAN =================

pw.Document _budgetDoc(AppState s, int year, int month) {
  final calc = s.calc;
  final range = calc.periodLabel(year, month);
  final masuk = calc.totalIncome(year, month);
  final keluar = calc.totalExpense(year, month);
  final saldo = masuk - keluar;

  final rows = <(TxCategory, int)>[];
  for (final c in s.categories.where((c) => c.type == TxType.expense)) {
    final v = calc.expenseByCategory(c.id, year, month);
    if (v > 0) rows.add((c, v));
  }
  rows.sort((a, b) => b.$2.compareTo(a.$2));

  // transaksi periode (non-travel)
  final txs = calc.txInMonth(year, month).toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  final doc = pw.Document();
  final hpad = const pw.EdgeInsets.symmetric(horizontal: 20);
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.only(bottom: 24),
    build: (ctx) => [
      _pdfHeader('Laporan Anggaran', '$range  -  ${bulan[month - 1]} $year'),
      pw.Padding(
        padding: hpad,
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
          _sectionTitle('Ringkasan'),
          _kvRow('Pemasukan', rupiah(masuk), color: _incomeC),
          _kvRow('Pengeluaran', rupiah(keluar), color: _expenseC),
          pw.Divider(color: _line),
          _kvRow('Saldo periode', rupiah(saldo),
              bold: true, color: saldo >= 0 ? _incomeC : _expenseC),
          _sectionTitle('Pengeluaran per Kategori'),
          if (rows.isEmpty)
            pw.Text('Belum ada pengeluaran periode ini.',
                style: pw.TextStyle(fontSize: 11, color: _soft)),
        ]),
      ),
      if (rows.isNotEmpty)
        pw.Padding(
          padding: hpad,
          child: pw.Table(
            border: pw.TableBorder(horizontalInside: pw.BorderSide(color: _line)),
            columnWidths: {
              0: const pw.FlexColumnWidth(3),
              1: const pw.FlexColumnWidth(1),
              2: const pw.FlexColumnWidth(2),
            },
            children: [
              for (final r in rows)
                pw.TableRow(children: [
                  _cell(r.$1.name),
                  _cell(keluar > 0 ? '${(r.$2 / keluar * 100).round()}%' : '-',
                      align: pw.TextAlign.center),
                  _cell(rupiah(r.$2), align: pw.TextAlign.right, bold: true),
                ]),
            ],
          ),
        ),
      pw.Padding(padding: hpad, child: _sectionTitle('Transaksi')),
      if (txs.isEmpty)
        pw.Padding(
          padding: hpad,
          child: pw.Text('Belum ada transaksi periode ini.',
              style: pw.TextStyle(fontSize: 11, color: _soft)),
        )
      else
        pw.Padding(
          padding: hpad,
          child: pw.Table(
            border: pw.TableBorder(horizontalInside: pw.BorderSide(color: _line)),
            columnWidths: {
              0: const pw.FlexColumnWidth(2),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(3),
              3: const pw.FlexColumnWidth(2),
            },
            children: [
              pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFF1EADB)),
                  children: [
                    _cell('Tanggal', bold: true),
                    _cell('Kategori', bold: true),
                    _cell('Catatan', bold: true),
                    _cell('Nominal', bold: true, align: pw.TextAlign.right),
                  ]),
              for (final t in txs)
                pw.TableRow(children: [
                  _cell(tanggal(t.date)),
                  _cell(calc.catById(t.categoryId)?.name ?? '-'),
                  _cell(t.note),
                  _cell(
                      '${calc.isIncome(t) ? '+' : '-'}${rupiah(t.amount)}',
                      align: pw.TextAlign.right,
                      color: calc.isIncome(t) ? _incomeC : _expenseC),
                ]),
            ],
          ),
        ),
      pw.Padding(padding: hpad, child: _footer()),
    ],
  ));
  return doc;
}

pw.Widget _cell(String s,
        {bool bold = false,
        pw.TextAlign align = pw.TextAlign.left,
        PdfColor? color}) =>
    pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 2),
      child: pw.Text(_ascii(s),
          textAlign: align,
          style: pw.TextStyle(
              fontSize: 10,
              color: color ?? _ink,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
    );

Future<void> exportBudgetPdf(AppState s, int year, int month) async {
  final bytes = await _budgetDoc(s, year, month).save();
  await _sharePdf(bytes, 'Anggaran-${bulan[month - 1]}-$year.pdf');
}

Future<void> exportBudgetJpg(AppState s, int year, int month) async {
  final bytes = await _budgetDoc(s, year, month).save();
  await _shareAsJpg(bytes, 'Anggaran-${bulan[month - 1]}-$year.jpg');
}

Future<void> exportBudgetXls(AppState s, int year, int month) async {
  final calc = s.calc;
  final masuk = calc.totalIncome(year, month);
  final keluar = calc.totalExpense(year, month);
  final rows = <(TxCategory, int)>[];
  for (final c in s.categories.where((c) => c.type == TxType.expense)) {
    final v = calc.expenseByCategory(c.id, year, month);
    if (v > 0) rows.add((c, v));
  }
  rows.sort((a, b) => b.$2.compareTo(a.$2));
  final txs = calc.txInMonth(year, month).toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  final sb = StringBuffer();
  _xlsOpen(sb);
  // Sheet Ringkasan
  _xlsSheet(sb, 'Ringkasan', [
    ['RumahKita - Anggaran', '${bulan[month - 1]} $year'],
    [],
    ['Pemasukan', masuk],
    ['Pengeluaran', keluar],
    ['Saldo', masuk - keluar],
  ]);
  // Sheet Per Kategori
  _xlsSheet(sb, 'Per Kategori', [
    ['Kategori', 'Nominal', 'Persen'],
    ...rows.map((r) => [
          r.$1.name,
          r.$2,
          keluar > 0 ? '${(r.$2 / keluar * 100).round()}%' : '-'
        ]),
  ]);
  // Sheet Transaksi
  _xlsSheet(sb, 'Transaksi', [
    ['Tanggal', 'Tipe', 'Kategori', 'Catatan', 'Nominal', 'Oleh'],
    ...txs.map((t) => [
          tanggal(t.date),
          calc.isIncome(t) ? 'Masuk' : 'Keluar',
          calc.catById(t.categoryId)?.name ?? '-',
          t.note,
          t.amount,
          t.by,
        ]),
  ]);
  _xlsClose(sb);
  await _shareFile(
      utf8.encode(sb.toString()), 'Anggaran-${bulan[month - 1]}-$year.xls');
}

// ================= TRAVEL =================

pw.Document _tripPlanDoc(AppState s, Trip t) {
  final byDay = <String, List<Segment>>{};
  for (final sg in t.segments) {
    final k = '${sg.date.year}-${sg.date.month}-${sg.date.day}';
    (byDay[k] ??= []).add(sg);
  }
  final days = byDay.keys.toList()
    ..sort((a, b) =>
        byDay[a]!.first.date.compareTo(byDay[b]!.first.date));
  final est = tripEstTotal(t);
  final act = tripActualTotal(s.transactions, t);

  final doc = pw.Document();
  final hpad = const pw.EdgeInsets.symmetric(horizontal: 20);
  doc.addPage(pw.MultiPage(
    margin: const pw.EdgeInsets.only(bottom: 24),
    build: (ctx) => [
      _pdfHeader('Rencana Perjalanan',
          '${t.dest}   -   ${tanggal(t.start)} - ${tanggal(t.end)}  (${tripDurasiHari(t.start, t.end)} hari)'),
      pw.Padding(
        padding: hpad,
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
          _kvRow('Total estimasi', rupiah(est), bold: true),
          if (act > 0) _kvRow('Aktual', rupiah(act), color: _incomeC),
        ]),
      ),
      for (var i = 0; i < days.length; i++) ...[
        pw.Padding(
            padding: hpad,
            child: _sectionTitle(
                'Hari ${i + 1} - ${tanggal(byDay[days[i]]!.first.date)}')),
        for (final sg in byDay[days[i]]!)
          pw.Padding(
            padding: hpad,
            child: pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 8),
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: _line),
                  borderRadius: pw.BorderRadius.circular(8)),
              child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Expanded(
                            child: pw.Text(_ascii(sg.activity),
                                style: pw.TextStyle(
                                    fontSize: 12,
                                    fontWeight: pw.FontWeight.bold,
                                    color: _ink)),
                          ),
                          if (segEst(sg) > 0)
                            pw.Text(rupiah(segEst(sg)),
                                style: pw.TextStyle(
                                    fontSize: 11,
                                    color: _gold,
                                    fontWeight: pw.FontWeight.bold)),
                        ]),
                    pw.SizedBox(height: 3),
                    pw.Text(
                        _ascii([
                          if (sg.startTime != null)
                            jam(sg.startTime!.h, sg.startTime!.m),
                          sg.location
                        ].where((x) => x.isNotEmpty).join(' - ')),
                        style: pw.TextStyle(fontSize: 10, color: _soft)),
                  ]),
            ),
          ),
      ],
      pw.Padding(padding: hpad, child: _footer()),
    ],
  ));
  return doc;
}

pw.Document _tripPrepDoc(AppState s, Trip t) {
  var total = 0, done = 0;
  for (final sg in t.segments) {
    for (final p in sg.prep) {
      total++;
      if (p.done) done++;
    }
  }
  final doc = pw.Document();
  final hpad = const pw.EdgeInsets.symmetric(horizontal: 20);
  doc.addPage(pw.MultiPage(
    margin: const pw.EdgeInsets.only(bottom: 24),
    build: (ctx) => [
      _pdfHeader('Persiapan Perjalanan', '${t.dest}   -   siap $done / $total'),
      for (final sg in t.segments) ...[
        pw.Padding(
            padding: hpad,
            child:
                _sectionTitle(sg.activity.isEmpty ? 'Agenda' : sg.activity)),
        if (sg.prep.isEmpty)
          pw.Padding(
            padding: hpad,
            child: pw.Text('(belum ada barang bawaan)',
                style: pw.TextStyle(fontSize: 10, color: _soft)),
          )
        else
          for (final p in sg.prep)
            pw.Padding(
              padding: pw.EdgeInsets.only(
                  left: 20, right: 20, top: 3, bottom: 3),
              child: pw.Row(children: [
                pw.Container(
                  width: 12,
                  height: 12,
                  decoration: pw.BoxDecoration(
                    color: p.done ? _incomeC : PdfColors.white,
                    border: pw.Border.all(
                        color: p.done ? _incomeC : _soft, width: 1.2),
                    borderRadius: pw.BorderRadius.circular(3),
                  ),
                  child: p.done
                      ? pw.Center(
                          child: pw.Text('v',
                              style: const pw.TextStyle(
                                  color: PdfColors.white, fontSize: 8)))
                      : null,
                ),
                pw.SizedBox(width: 8),
                pw.Text(_ascii(p.text),
                    style: pw.TextStyle(
                        fontSize: 11, color: p.done ? _soft : _ink)),
              ]),
            ),
      ],
      pw.Padding(padding: hpad, child: _footer()),
    ],
  ));
  return doc;
}

/// [which] = 'plan' | 'prep'. [fmt] = 'pdf' | 'jpg'.
Future<void> exportTripVisual(
    AppState s, Trip t, String which, String fmt) async {
  final doc = which == 'prep' ? _tripPrepDoc(s, t) : _tripPlanDoc(s, t);
  final bytes = await doc.save();
  final base = '${which == 'prep' ? 'Persiapan' : 'Rencana'}-${_slug(t.dest)}';
  if (fmt == 'jpg') {
    await _shareAsJpg(bytes, '$base.jpg');
  } else {
    await _sharePdf(bytes, '$base.pdf');
  }
}

Future<void> exportTripXls(AppState s, Trip t) async {
  final sb = StringBuffer();
  _xlsOpen(sb);
  // Rencana
  final planRows = <List<dynamic>>[
    ['Tanggal', 'Jam', 'Aktivitas', 'Lokasi', 'Estimasi'],
  ];
  final segs = [...t.segments]..sort((a, b) => a.date.compareTo(b.date));
  for (final sg in segs) {
    planRows.add([
      tanggal(sg.date),
      sg.startTime != null ? jam(sg.startTime!.h, sg.startTime!.m) : '-',
      sg.activity,
      sg.location,
      segEst(sg),
    ]);
  }
  _xlsSheet(sb, 'Rencana', planRows);
  // Persiapan
  final prepRows = <List<dynamic>>[
    ['Agenda', 'Barang', 'Status'],
  ];
  for (final sg in segs) {
    for (final p in sg.prep) {
      prepRows.add([sg.activity, p.text, p.done ? 'Siap' : 'Belum']);
    }
  }
  _xlsSheet(sb, 'Persiapan', prepRows);
  _xlsClose(sb);
  await _shareFile(utf8.encode(sb.toString()), 'Trip-${_slug(t.dest)}.xls');
}

// ---------- SpreadsheetML (.xls) ----------

String _xmlEsc(Object? v) => (v == null ? '' : v.toString())
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

void _xlsOpen(StringBuffer sb) {
  sb.write('<?xml version="1.0"?>\n');
  sb.write('<?mso-application progid="Excel.Sheet"?>\n');
  sb.write('<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" '
      'xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet">\n');
}

void _xlsClose(StringBuffer sb) => sb.write('</Workbook>');

void _xlsSheet(StringBuffer sb, String name, List<List<dynamic>> rows) {
  sb.write('<Worksheet ss:Name="${_xmlEsc(name)}"><Table>\n');
  for (final row in rows) {
    sb.write('<Row>');
    for (final cell in row) {
      if (cell is num) {
        sb.write('<Cell><Data ss:Type="Number">$cell</Data></Cell>');
      } else {
        sb.write('<Cell><Data ss:Type="String">${_xmlEsc(cell)}</Data></Cell>');
      }
    }
    sb.write('</Row>\n');
  }
  sb.write('</Table></Worksheet>\n');
}

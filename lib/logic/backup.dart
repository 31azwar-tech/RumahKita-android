import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/store.dart';
import '../models/finance.dart';

String _iso(DateTime d) => d.toIso8601String();

Map<String, dynamic> _catJson(TxCategory c) => {
      'id': c.id,
      'name': c.name,
      'type': c.type == TxType.income ? 'income' : 'expense',
      'icon': c.icon,
      'color': c.color,
      'countsAsDaily': c.countsAsDaily,
      'limit': c.limit,
    };

Map<String, dynamic> _txJson(Tx t) => {
      'id': t.id,
      'categoryId': t.categoryId,
      'amount': t.amount,
      'date': _iso(t.date),
      'note': t.note,
      'by': t.by,
      'tripId': t.tripId,
    };

/// Bangun cadangan lengkap sebagai peta JSON.
Map<String, dynamic> buildBackupMap(AppState s) {
  return {
    'app': 'RumahKita',
    'version': '1.0',
    'exportedAt': _iso(DateTime.now()),
    'categories': s.categories.map(_catJson).toList(),
    'transactions': s.transactions.map(_txJson).toList(),
    'monthlyBudget': s.monthlyBudget,
    'goals': s.goals
        .map((g) => {
              'id': g.id,
              'title': g.title,
              'target': g.target,
              'saved': g.saved,
              'deadline': g.deadline == null ? null : _iso(g.deadline!),
            })
        .toList(),
    'matrix': s.matrix
        .map((m) => {
              'id': m.id,
              'title': m.title,
              'amount': m.amount,
              'quadrant': m.quadrant,
              'year': m.year,
              'month': m.month,
              'done': m.done,
              'by': m.by,
            })
        .toList(),
    'events': s.events
        .map((e) => {
              'id': e.id,
              'title': e.title,
              'date': _iso(e.date),
              'categoryId': e.categoryId,
              'note': e.note,
              'biaya': e.biaya,
              'done': e.done,
              'by': e.by,
            })
        .toList(),
    'maintenance': s.maintenance
        .map((m) => {
              'id': m.id,
              'name': m.name,
              'intervalN': m.intervalN,
              'intervalUnit': m.intervalUnit,
              'last': _iso(m.last),
              'biaya': m.biaya,
              'done': m.done,
              'by': m.by,
            })
        .toList(),
    'trips': s.trips
        .map((t) => {
              'id': t.id,
              'dest': t.dest,
              'note': t.note,
              'start': _iso(t.start),
              'end': _iso(t.end),
              'by': t.by,
              'segments': t.segments
                  .map((sg) => {
                        'id': sg.id,
                        'date': _iso(sg.date),
                        'location': sg.location,
                        'transport': sg.transport,
                        'activity': sg.activity,
                        'estItems': sg.estItems
                            .map((e) => {
                                  'id': e.id,
                                  'categoryId': e.categoryId,
                                  'amount': e.amount,
                                })
                            .toList(),
                        'prep': sg.prep
                            .map((p) => {
                                  'id': p.id,
                                  'text': p.text,
                                  'done': p.done,
                                })
                            .toList(),
                      })
                  .toList(),
            })
        .toList(),
    'settings': s.settings.toMap(),
  };
}

/// Tulis cadangan JSON ke file sementara lalu bagikan.
Future<void> exportBackupJson(AppState s) async {
  final json = const JsonEncoder.withIndent('  ').convert(buildBackupMap(s));
  final dir = await getTemporaryDirectory();
  final ts = DateTime.now();
  final name =
      'RumahKita-backup-${ts.year}${ts.month.toString().padLeft(2, '0')}${ts.day.toString().padLeft(2, '0')}.json';
  final file = File('${dir.path}/$name');
  await file.writeAsString(json);
  await Share.shareXFiles([XFile(file.path)],
      subject: 'Cadangan data RumahKita');
}

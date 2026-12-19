import 'package:intl/intl.dart';

import '../../domain/entities/visit.dart';

class VisitCsvEncoder {
  const VisitCsvEncoder();

  static const headers = [
    'Visit ID',
    'Shop Name',
    'Outcome',
    'Note',
    'Visit Date',
    'Visit Time',
    'Sync Status',
  ];

  String encode(List<Visit> visits) {
    final dateFormat = DateFormat('yyyy-MM-dd');
    final timeFormat = DateFormat('HH:mm');
    final rows = <List<String>>[
      headers,
      ...visits.map(
        (visit) => [
          visit.id,
          visit.shopName,
          visit.outcome.label,
          visit.note ?? '',
          dateFormat.format(visit.createdAt.toLocal()),
          timeFormat.format(visit.createdAt.toLocal()),
          visit.syncStatus.label,
        ],
      ),
    ];
    return '${rows.map((row) => row.map(_escape).join(',')).join('\r\n')}\r\n';
  }

  String _escape(String value) {
    final mustQuote = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!mustQuote) return value;
    return '"${value.replaceAll('"', '""')}"';
  }
}

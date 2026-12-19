import 'package:flutter_test/flutter_test.dart';

import 'package:field_visit_tracker/features/visits/data/services/visit_csv_encoder.dart';
import 'package:field_visit_tracker/features/visits/domain/entities/visit.dart';

void main() {
  const encoder = VisitCsvEncoder();

  test('writes all required columns and sync statuses', () {
    final visit = Visit(
      id: 'uuid-1',
      shopName: 'ABC Store',
      outcome: VisitOutcome.successful,
      note: 'Order confirmed',
      createdAt: DateTime(2026, 12, 18, 10, 30),
      syncStatus: SyncStatus.pending,
    );

    final csv = encoder.encode([visit]);

    expect(csv.split('\r\n').first,
        'Visit ID,Shop Name,Outcome,Note,Visit Date,Visit Time,Sync Status');
    expect(csv, contains('uuid-1,ABC Store,Successful,Order confirmed,2026-12-18,10:30,Pending'));
  });

  test('escapes commas, quotes, and newlines using CSV quoting rules', () {
    final visit = Visit(
      id: 'uuid-2',
      shopName: 'Market, "North"',
      outcome: VisitOutcome.followUpRequired,
      note: 'Call tomorrow\nAsk for "Sam"',
      createdAt: DateTime(2026, 12, 18, 12, 15),
      syncStatus: SyncStatus.failed,
    );

    final csv = encoder.encode([visit]);

    expect(csv, contains('"Market, ""North"""'));
    expect(csv, contains('"Call tomorrow\nAsk for ""Sam"""'));
    expect(csv, contains(',Failed\r\n'));
  });


  test('includes pending, synced, and failed visits in one export', () {
    final statuses = [SyncStatus.pending, SyncStatus.synced, SyncStatus.failed];
    final visits = statuses.indexed.map((entry) {
      final (index, status) = entry;
      return Visit(
        id: 'uuid-$index',
        shopName: 'Shop $index',
        outcome: VisitOutcome.shopClosed,
        createdAt: DateTime(2026, 12, 18, 9 + index),
        syncStatus: status,
      );
    }).toList();

    final csv = encoder.encode(visits);
    expect(csv, contains(',Pending\r\n'));
    expect(csv, contains(',Synced\r\n'));
    expect(csv, contains(',Failed\r\n'));
  });

  test('empty export contains the header row only', () {
    expect(encoder.encode([]),
        'Visit ID,Shop Name,Outcome,Note,Visit Date,Visit Time,Sync Status\r\n');
  });
}

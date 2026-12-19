import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:field_visit_tracker/features/visits/data/services/csv_file_generator.dart';
import 'package:field_visit_tracker/features/visits/domain/entities/visit.dart';

void main() {
  test('writes a UTF-8 CSV with a date-specific filename', () async {
    final temporaryDirectory = await Directory.systemTemp.createTemp('field-visits-');
    addTearDown(() => temporaryDirectory.delete(recursive: true));

    final generator = CsvFileGenerator(
      directoryOverride: temporaryDirectory,
    );
    final visit = Visit(
      id: 'uuid-utf8',
      shopName: 'किराना Store',
      outcome: VisitOutcome.successful,
      note: 'Offline saved',
      createdAt: DateTime(2026, 12, 18, 10, 30),
      syncStatus: SyncStatus.synced,
    );

    final path = await generator.generate(DateTime(2026, 12, 18), [visit]);
    final file = File(path);
    final content = utf8.decode(await file.readAsBytes());

    expect(file.uri.pathSegments.last, 'visits_2026-12-18.csv');
    expect(content, contains('किराना Store'));
    expect(content, contains(',Synced\r\n'));
  });
}

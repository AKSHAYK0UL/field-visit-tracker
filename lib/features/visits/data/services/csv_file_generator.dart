import 'dart:io';
import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/visit.dart';
import 'visit_csv_encoder.dart';

// Writes the CSV to the app's temporary cache directory and returns the path.
// No storage permission is required — the file is shared to the user's chosen
// destination via the platform share sheet.
class CsvFileGenerator {
  CsvFileGenerator({
    VisitCsvEncoder encoder = const VisitCsvEncoder(),
    Directory? directoryOverride,
  })  : _encoder = encoder,
        _directoryOverride = directoryOverride;

  final VisitCsvEncoder _encoder;
  final Directory? _directoryOverride;

  Future<String> generate(DateTime date, List<Visit> visits) async {
    final directory = _directoryOverride ?? await getTemporaryDirectory();
    final fileName = 'visits_${DateFormat('yyyy-MM-dd').format(date)}.csv';
    final file = File(path.join(directory.path, fileName));
    await file.writeAsString(
      _encoder.encode(visits),
      encoding: utf8,
      flush: true,
    );
    return file.path;
  }
}

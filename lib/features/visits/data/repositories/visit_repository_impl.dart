import 'dart:async';

import 'package:logger/logger.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/visit.dart';
import '../../domain/repositories/visit_repository.dart';
import '../datasources/visit_local_data_source.dart';
import '../datasources/visit_remote_data_source.dart';
import '../models/visit_model.dart';
import '../services/csv_file_generator.dart';

class VisitRepositoryImpl implements VisitRepository {
  VisitRepositoryImpl({
    required VisitLocalDataSource localDataSource,
    required VisitRemoteDataSource remoteDataSource,
    required CsvFileGenerator csvFileGenerator,
    required Logger logger,
  })  : _local = localDataSource,
        _remote = remoteDataSource,
        _csvFileGenerator = csvFileGenerator,
        _logger = logger;

  final VisitLocalDataSource _local;
  final VisitRemoteDataSource _remote;
  final CsvFileGenerator _csvFileGenerator;
  final Logger _logger;
  Future<SyncSummary>? _activeSync;

  @override
  Stream<List<Visit>> watchVisitsForDate(DateTime date) => _local
      .watchVisitsForDate(date)
      .map((models) => models.map((model) => model.toEntity()).toList(growable: false));

  @override
  Future<List<Visit>> getVisitsForDate(DateTime date) async {
    final models = await _local.getVisitsForDate(date);
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<Visit?> getVisitById(String id) async =>
      (await _local.getVisitById(id))?.toEntity();

  @override
  Future<Visit> createVisit({
    required String shopName,
    required VisitOutcome outcome,
    String? note,
  }) async {
    final cleanedName = shopName.trim();
    final cleanedNote = note?.trim();
    if (cleanedName.isEmpty) {
      throw const InvalidVisitException('Shop name is required.');
    }

    final model = VisitModel(
      id: const Uuid().v4(),
      shopName: cleanedName,
      outcome: outcome,
      note: cleanedNote == null || cleanedNote.isEmpty ? null : cleanedNote,
      createdAt: DateTime.now().toLocal(),
      syncStatus: SyncStatus.pending,
    );

    // The local insert is the commit point. No remote call is awaited here.
    await _local.insertVisit(model);
    return model.toEntity();
  }

  @override
  Future<Visit> updateVisit({
    required String id,
    required String shopName,
    required VisitOutcome outcome,
    String? note,
  }) async {
    final cleanedName = shopName.trim();
    final cleanedNote = note?.trim();
    if (cleanedName.isEmpty) {
      throw const InvalidVisitException('Shop name is required.');
    }

    final existing = await _local.getVisitById(id);
    if (existing == null) {
      throw CacheException('Visit not found.');
    }

    final updated = VisitModel(
      id: existing.id,
      shopName: cleanedName,
      outcome: outcome,
      note: cleanedNote == null || cleanedNote.isEmpty ? null : cleanedNote,
      createdAt: existing.createdAt,
      syncStatus: SyncStatus.pending,
    );

    await _local.updateVisit(updated);
    return updated.toEntity();
  }

  @override
  Future<void> deleteVisit(String id) => _local.deleteVisit(id);

  @override
  Future<SyncSummary> syncPendingVisits() =>
      _syncForStatuses({SyncStatus.pending});

  @override
  Future<SyncSummary> retryFailedVisits() =>
      _syncForStatuses({SyncStatus.pending, SyncStatus.failed});

  Future<SyncSummary> _syncForStatuses(Set<SyncStatus> statuses) {
    final running = _activeSync;
    if (running != null) return running;
    final future = _performSync(statuses);
    _activeSync = future;
    return future.whenComplete(() => _activeSync = null);
  }

  Future<SyncSummary> _performSync(Set<SyncStatus> statuses) async {
    var synced = 0;
    var failed = 0;
    final visits = await _local.getVisitsWithStatuses(statuses);

    for (final visit in visits) {
      try {
        await _remote.syncVisit(visit);
        await _local.updateSyncStatus(
          id: visit.id,
          status: SyncStatus.synced,
          syncedAt: DateTime.now().toLocal(),
        );
        synced++;
      } catch (error, stackTrace) {
        _logger.e(
          'Visit ${visit.id} synchronization failed; local record retained.',
          error: error,
          stackTrace: stackTrace,
        );
        try {
          await _local.updateSyncStatus(
            id: visit.id,
            status: SyncStatus.failed,
          );
        } catch (localError, localStackTrace) {
          // The original visit remains in SQLite; log a failure to update status.
          _logger.e(
            'Unable to persist failed sync status for ${visit.id}.',
            error: localError,
            stackTrace: localStackTrace,
          );
        }
        failed++;
      }
    }
    return SyncSummary(synced: synced, failed: failed);
  }

  @override
  Future<void> setSyncFailureMode(bool enabled) async {
    if (_remote is! SyncFailureController) {
      throw StateError('Sync failure simulation is only available with the fake API.');
    }
    (_remote as SyncFailureController).setFailureMode(enabled);
  }

  @override
  Future<String> exportVisitsByDate(DateTime date) async {
    final visits = await getVisitsForDate(date);
    if (visits.isEmpty) throw NoVisitsForDateException(date);
    return _csvFileGenerator.generate(date, visits);
  }
}

import 'package:equatable/equatable.dart';

enum VisitOutcome {
  successful,
  notInterested,
  shopClosed,
  followUpRequired,
}

extension VisitOutcomeLabel on VisitOutcome {
  String get label => switch (this) {
        VisitOutcome.successful => 'Successful',
        VisitOutcome.notInterested => 'Not Interested',
        VisitOutcome.shopClosed => 'Shop Closed',
        VisitOutcome.followUpRequired => 'Follow-up Required',
      };

  static VisitOutcome fromLabel(String value) => VisitOutcome.values.firstWhere(
        (outcome) => outcome.label == value,
        orElse: () => VisitOutcome.successful,
      );
}

enum SyncStatus { pending, synced, failed }

extension SyncStatusLabel on SyncStatus {
  String get label => switch (this) {
        SyncStatus.pending => 'Pending',
        SyncStatus.synced => 'Synced',
        SyncStatus.failed => 'Failed',
      };
}

class Visit extends Equatable {
  const Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.createdAt,
    required this.syncStatus,
    this.note,
    this.syncedAt,
  });

  final String id;
  final String shopName;
  final VisitOutcome outcome;
  final String? note;
  final DateTime createdAt;
  final SyncStatus syncStatus;
  final DateTime? syncedAt;

  @override
  List<Object?> get props => [
        id,
        shopName,
        outcome,
        note,
        createdAt,
        syncStatus,
        syncedAt,
      ];
}

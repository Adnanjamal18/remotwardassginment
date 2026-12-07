import 'package:equatable/equatable.dart';

enum ExportStatus { idle, authenticating, exporting, success, empty, failure }

class ExportState extends Equatable {
  const ExportState({
    this.status = ExportStatus.idle,
    this.exportedPath,
    this.exportedCount = 0,
    this.errorMessage,
  });

  final ExportStatus status;
  final String? exportedPath;
  final int exportedCount;
  final String? errorMessage;

  @override
  List<Object?> get props => [
        status,
        exportedPath,
        exportedCount,
        errorMessage,
      ];
}


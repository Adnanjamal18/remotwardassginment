import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/services/biometric_service.dart';
import '../../data/services/csv_export_service.dart';
import '../../data/services/database_service.dart';
import 'export_event.dart';
import 'export_state.dart';

class ExportBloc extends Bloc<ExportEvent, ExportState> {
  ExportBloc({
    required BiometricService biometricService,
    required DatabaseService databaseService,
    required CsvExportService csvExportService,
  }) : this._(biometricService, databaseService, csvExportService);

  ExportBloc._(
    this._biometricService,
    this._databaseService,
    this._csvExportService,
  ) : super(const ExportState()) {
    on<ExportCsvRequested>(_onExportCsvRequested);
    on<ExportStatusReset>(_onExportStatusReset);
  }

  final BiometricService _biometricService;
  final DatabaseService _databaseService;
  final CsvExportService _csvExportService;

  Future<void> _onExportCsvRequested(
    ExportCsvRequested event,
    Emitter<ExportState> emit,
  ) async {
    emit(const ExportState(status: ExportStatus.authenticating));
    try {
      final authenticated = await _biometricService.authenticateOwner(
        reason: 'Verify fingerprint or device password to export feedback CSV',
      );
      if (!authenticated) {
        emit(
          const ExportState(
            status: ExportStatus.failure,
            errorMessage: 'Authentication cancelled or failed.',
          ),
        );
        return;
      }

      emit(const ExportState(status: ExportStatus.exporting));
      final entries = await _databaseService.getAllFeedback();
      if (entries.isEmpty) {
        emit(
          const ExportState(
            status: ExportStatus.empty,
            errorMessage: 'No feedback entries available to export yet.',
          ),
        );
        return;
      }

      final path = await _csvExportService.exportEntries(entries);
      emit(
        ExportState(
          status: ExportStatus.success,
          exportedPath: path,
          exportedCount: entries.length,
        ),
      );
    } catch (e) {
      emit(
        ExportState(
          status: ExportStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onExportStatusReset(
    ExportStatusReset event,
    Emitter<ExportState> emit,
  ) {
    emit(const ExportState());
  }
}

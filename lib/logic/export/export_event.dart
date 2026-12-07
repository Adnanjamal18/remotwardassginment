import 'package:equatable/equatable.dart';

sealed class ExportEvent extends Equatable {
  const ExportEvent();

  @override
  List<Object?> get props => [];
}

class ExportCsvRequested extends ExportEvent {
  const ExportCsvRequested();
}

class ExportStatusReset extends ExportEvent {
  const ExportStatusReset();
}


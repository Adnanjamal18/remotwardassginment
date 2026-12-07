import 'package:get_it/get_it.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/biometric_service.dart';
import '../../data/services/csv_export_service.dart';
import '../../data/services/database_service.dart';
import '../../data/services/device_info_service.dart';
import '../../data/services/storage_service.dart';
import '../../logic/auth/auth_bloc.dart';
import '../../logic/export/export_bloc.dart';
import '../../logic/feedback_form/feedback_form_bloc.dart';

final GetIt getIt = GetIt.instance;

void setupServiceLocator() {
  if (!getIt.isRegistered<AuthService>()) {
    getIt.registerLazySingleton<AuthService>(() => AuthService());
  }
  if (!getIt.isRegistered<DatabaseService>()) {
    getIt.registerLazySingleton<DatabaseService>(() => DatabaseService());
  }
  if (!getIt.isRegistered<StorageService>()) {
    getIt.registerLazySingleton<StorageService>(() => StorageService());
  }
  if (!getIt.isRegistered<BiometricService>()) {
    getIt.registerLazySingleton<BiometricService>(() => BiometricService());
  }
  if (!getIt.isRegistered<DeviceInfoService>()) {
    getIt.registerLazySingleton<DeviceInfoService>(() => DeviceInfoService());
  }
  if (!getIt.isRegistered<CsvExportService>()) {
    getIt.registerLazySingleton<CsvExportService>(
      () => CsvExportService(storageService: getIt<StorageService>()),
    );
  }

  if (!getIt.isRegistered<AuthBloc>()) {
    getIt.registerFactory<AuthBloc>(
      () => AuthBloc(authService: getIt<AuthService>()),
    );
  }
  if (!getIt.isRegistered<FeedbackFormBloc>()) {
    getIt.registerFactory<FeedbackFormBloc>(
      () => FeedbackFormBloc(
        databaseService: getIt<DatabaseService>(),
        storageService: getIt<StorageService>(),
        deviceInfoService: getIt<DeviceInfoService>(),
      ),
    );
  }
  if (!getIt.isRegistered<ExportBloc>()) {
    getIt.registerFactory<ExportBloc>(
      () => ExportBloc(
        biometricService: getIt<BiometricService>(),
        databaseService: getIt<DatabaseService>(),
        csvExportService: getIt<CsvExportService>(),
      ),
    );
  }
}


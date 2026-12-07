import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remoteward/data/models/feedback_entry.dart';
import 'package:remoteward/data/models/media_attachment.dart';
import 'package:remoteward/data/services/auth_service.dart';
import 'package:remoteward/data/services/biometric_service.dart';
import 'package:remoteward/data/services/csv_export_service.dart';
import 'package:remoteward/data/services/database_service.dart';
import 'package:remoteward/data/services/device_info_service.dart';
import 'package:remoteward/data/services/storage_service.dart';
import 'package:remoteward/logic/auth/auth_bloc.dart';
import 'package:remoteward/logic/auth/auth_event.dart';
import 'package:remoteward/logic/auth/auth_state.dart';
import 'package:remoteward/logic/export/export_bloc.dart';
import 'package:remoteward/logic/export/export_event.dart';
import 'package:remoteward/logic/export/export_state.dart';
import 'package:remoteward/logic/feedback_form/feedback_form_bloc.dart';
import 'package:remoteward/logic/feedback_form/feedback_form_event.dart';
import 'package:remoteward/logic/feedback_form/feedback_form_state.dart';

class _MockAuthService extends Mock implements AuthService {}

class _MockDatabaseService extends Mock implements DatabaseService {}

class _MockStorageService extends Mock implements StorageService {}

class _MockDeviceInfoService extends Mock implements DeviceInfoService {}

class _MockBiometricService extends Mock implements BiometricService {}

class _MockCsvExportService extends Mock implements CsvExportService {}

class _FakeFeedbackEntry extends Fake implements FeedbackEntry {}

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeFeedbackEntry());
  });

  group('AuthBloc', () {
    late _MockAuthService authService;

    setUp(() {
      authService = _MockAuthService();
    });

    blocTest<AuthBloc, AuthState>(
      'emits unauthenticated when currentUser is null',
      build: () {
        when(() => authService.currentUser).thenReturn(null);
        return AuthBloc(authService: authService);
      },
      act: (bloc) => bloc.add(const AuthCheckRequested()),
      expect: () => [const AuthState(status: AuthStatus.unauthenticated)],
    );
  });

  group('FeedbackFormBloc', () {
    late _MockDatabaseService databaseService;
    late _MockStorageService storageService;
    late _MockDeviceInfoService deviceInfoService;

    setUp(() {
      databaseService = _MockDatabaseService();
      storageService = _MockStorageService();
      deviceInfoService = _MockDeviceInfoService();
    });

    blocTest<FeedbackFormBloc, FeedbackFormState>(
      'updates draft fields and submits entry to database',
      build: () {
        when(
          () => storageService.saveMediaToDownloads(
            sourceFilePath: any(named: 'sourceFilePath'),
            targetFileName: any(named: 'targetFileName'),
          ),
        ).thenAnswer((_) async => 'Downloads/RemoteWard/Media/img.png');
        when(() => deviceInfoService.getDeviceSummary())
            .thenAnswer((_) async => 'Pixel 8');
        when(() => databaseService.insertFeedback(any()))
            .thenAnswer((_) async => 1);

        return FeedbackFormBloc(
          databaseService: databaseService,
          storageService: storageService,
          deviceInfoService: deviceInfoService,
        );
      },
      act: (bloc) {
        bloc.add(
          const FeedbackUserDetailsUpdated(
            name: 'Jane',
            email: 'jane@example.com',
            contact: '1234567',
          ),
        );
        bloc.add(
          const FeedbackBugDetailsUpdated(
            title: 'UI Glitch',
            description: 'Button overlaps header on small screens.',
            severity: 'Medium',
          ),
        );
        bloc.add(
          const FeedbackMediaAdded(
            MediaAttachment(
              sourcePath: '/tmp/img.png',
              fileName: 'img.png',
              type: MediaType.image,
            ),
          ),
        );
        bloc.add(
          const FeedbackSubmitted(
            deviceOwnerName: 'Adnan',
            deviceOwnerEmail: 'adnan@example.com',
          ),
        );
      },
      expect: () => [
        const FeedbackFormState(
          userName: 'Jane',
          userEmail: 'jane@example.com',
          userContact: '1234567',
        ),
        const FeedbackFormState(
          userName: 'Jane',
          userEmail: 'jane@example.com',
          userContact: '1234567',
          bugTitle: 'UI Glitch',
          bugDescription: 'Button overlaps header on small screens.',
          bugSeverity: 'Medium',
        ),
        const FeedbackFormState(
          userName: 'Jane',
          userEmail: 'jane@example.com',
          userContact: '1234567',
          bugTitle: 'UI Glitch',
          bugDescription: 'Button overlaps header on small screens.',
          bugSeverity: 'Medium',
          attachments: [
            MediaAttachment(
              sourcePath: '/tmp/img.png',
              fileName: 'img.png',
              type: MediaType.image,
            ),
          ],
        ),
        const FeedbackFormState(
          userName: 'Jane',
          userEmail: 'jane@example.com',
          userContact: '1234567',
          bugTitle: 'UI Glitch',
          bugDescription: 'Button overlaps header on small screens.',
          bugSeverity: 'Medium',
          attachments: [
            MediaAttachment(
              sourcePath: '/tmp/img.png',
              fileName: 'img.png',
              type: MediaType.image,
            ),
          ],
          status: FeedbackFormStatus.submitting,
        ),
        const FeedbackFormState(
          userName: 'Jane',
          userEmail: 'jane@example.com',
          userContact: '1234567',
          bugTitle: 'UI Glitch',
          bugDescription: 'Button overlaps header on small screens.',
          bugSeverity: 'Medium',
          attachments: [
            MediaAttachment(
              sourcePath: '/tmp/img.png',
              fileName: 'img.png',
              type: MediaType.image,
            ),
          ],
          status: FeedbackFormStatus.submitted,
        ),
      ],
    );
  });

  group('ExportBloc', () {
    late _MockBiometricService biometricService;
    late _MockDatabaseService databaseService;
    late _MockCsvExportService csvExportService;

    setUp(() {
      biometricService = _MockBiometricService();
      databaseService = _MockDatabaseService();
      csvExportService = _MockCsvExportService();
    });

    blocTest<ExportBloc, ExportState>(
      'emits failure when biometric authentication is rejected',
      build: () {
        when(
          () => biometricService.authenticateOwner(reason: any(named: 'reason')),
        ).thenAnswer((_) async => false);
        return ExportBloc(
          biometricService: biometricService,
          databaseService: databaseService,
          csvExportService: csvExportService,
        );
      },
      act: (bloc) => bloc.add(const ExportCsvRequested()),
      expect: () => [
        const ExportState(status: ExportStatus.authenticating),
        const ExportState(
          status: ExportStatus.failure,
          errorMessage: 'Authentication cancelled or failed.',
        ),
      ],
    );

    blocTest<ExportBloc, ExportState>(
      'exports entries when authenticated and data exists',
      build: () {
        when(
          () => biometricService.authenticateOwner(reason: any(named: 'reason')),
        ).thenAnswer((_) async => true);
        when(() => databaseService.getAllFeedback()).thenAnswer(
          (_) async => [
            FeedbackEntry(
              deviceOwnerName: 'Adnan',
              deviceOwnerEmail: 'adnan@example.com',
              userName: 'Jane',
              userEmail: 'jane@example.com',
              userContact: '1234567',
              bugTitle: 'Bug',
              bugDescription: 'Details here',
              bugSeverity: 'High',
              userDevice: 'Pixel 8',
              mediaLinks: const [],
              createdAt: DateTime(2026, 12, 6),
            ),
          ],
        );
        when(() => csvExportService.exportEntries(any()))
            .thenAnswer((_) async => 'Downloads/RemoteWard/export.csv');
        return ExportBloc(
          biometricService: biometricService,
          databaseService: databaseService,
          csvExportService: csvExportService,
        );
      },
      act: (bloc) => bloc.add(const ExportCsvRequested()),
      expect: () => [
        const ExportState(status: ExportStatus.authenticating),
        const ExportState(status: ExportStatus.exporting),
        const ExportState(
          status: ExportStatus.success,
          exportedPath: 'Downloads/RemoteWard/export.csv',
          exportedCount: 1,
        ),
      ],
    );
  });
}


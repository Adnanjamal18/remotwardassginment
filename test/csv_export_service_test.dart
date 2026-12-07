import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remoteward/data/models/feedback_entry.dart';
import 'package:remoteward/data/services/csv_export_service.dart';
import 'package:remoteward/data/services/storage_service.dart';

class _MockStorageService extends Mock implements StorageService {}

void main() {
  late _MockStorageService storageService;
  late CsvExportService csvExportService;

  setUp(() {
    storageService = _MockStorageService();
    csvExportService = CsvExportService(storageService: storageService);
  });

  test('builds CSV with exact 5 required columns and saves via StorageService',
      () async {
    final entries = [
      FeedbackEntry(
        id: 1,
        deviceOwnerName: 'Adnan',
        deviceOwnerEmail: 'adnan@example.com',
        userName: 'Jane Doe',
        userEmail: 'jane@example.com',
        userContact: '+15550199',
        bugTitle: 'Login flicker',
        bugDescription: 'Button flickers once on resume.',
        bugSeverity: 'Low',
        userDevice: 'Samsung S24 (Android 14)',
        mediaLinks: const ['Downloads/RemoteWard/Media/shot.png'],
        createdAt: DateTime(2026, 12, 6),
      ),
    ];

    final csvText = csvExportService.buildCsvContent(entries);
    expect(
      csvText,
      contains(
        'Device Owner,User Details,Bug/Issue,User Device,Description and Media Links',
      ),
    );
    expect(csvText, contains('Adnan (adnan@example.com)'));
    expect(csvText, contains('Jane Doe | jane@example.com | +15550199'));
    expect(csvText, contains('[Low] Login flicker'));
    expect(csvText, contains('Samsung S24 (Android 14)'));
    expect(
      csvText,
      contains('Button flickers once on resume. | Media: Downloads/RemoteWard/Media/shot.png'),
    );

    when(
      () => storageService.saveCsvToDownloads(
        csvContent: any(named: 'csvContent'),
        fileName: any(named: 'fileName'),
      ),
    ).thenAnswer((_) async => 'Downloads/RemoteWard/remoteward_feedback.csv');

    final result = await csvExportService.exportEntries(entries);
    expect(result, 'Downloads/RemoteWard/remoteward_feedback.csv');
    verify(
      () => storageService.saveCsvToDownloads(
        csvContent: any(named: 'csvContent'),
        fileName: any(named: 'fileName'),
      ),
    ).called(1);
  });
}


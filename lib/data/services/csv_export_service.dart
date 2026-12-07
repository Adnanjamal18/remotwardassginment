import 'package:csv/csv.dart';
import '../models/feedback_entry.dart';
import 'storage_service.dart';

class CsvExportService {
  CsvExportService({required StorageService storageService})
      : this._(storageService);

  CsvExportService._(this._storageService);

  final StorageService _storageService;

  static const List<String> headers = [
    'Device Owner',
    'User Details',
    'Bug/Issue',
    'User Device',
    'Description and Media Links',
  ];

  String buildCsvContent(List<FeedbackEntry> entries) {
    final rows = <List<String>>[
      headers,
      ...entries.map((entry) {
        final owner = '${entry.deviceOwnerName} (${entry.deviceOwnerEmail})';
        final userDetails =
            '${entry.userName} | ${entry.userEmail} | ${entry.userContact}';
        final bugIssue = '[${entry.bugSeverity}] ${entry.bugTitle}';
        final userDevice = entry.userDevice;
        final mediaPart = entry.mediaLinks.isEmpty
            ? 'No media attached'
            : entry.mediaLinks.join(', ');
        final descriptionAndMedia = '${entry.bugDescription} | Media: $mediaPart';

        return [
          owner,
          userDetails,
          bugIssue,
          userDevice,
          descriptionAndMedia,
        ];
      }),
    ];

    return const CsvEncoder().convert(rows);
  }

  Future<String> exportEntries(List<FeedbackEntry> entries) async {
    final content = buildCsvContent(entries);
    final timestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    final fileName = 'remoteward_feedback_$timestamp.csv';
    return _storageService.saveCsvToDownloads(
      csvContent: content,
      fileName: fileName,
    );
  }
}

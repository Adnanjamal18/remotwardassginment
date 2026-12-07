import 'package:flutter_test/flutter_test.dart';
import 'package:remoteward/data/models/feedback_entry.dart';
import 'package:remoteward/data/services/database_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late DatabaseService databaseService;

  setUp(() {
    databaseService = DatabaseService(
      databaseFactory: databaseFactoryFfi,
      customDbPath: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await databaseService.close();
  });

  test('inserts and retrieves feedback entries', () async {
    final entry = FeedbackEntry(
      deviceOwnerName: 'Adnan',
      deviceOwnerEmail: 'adnan@example.com',
      userName: 'Jane Doe',
      userEmail: 'jane@example.com',
      userContact: '+15550199',
      bugTitle: 'Crash on export',
      bugDescription: 'App crashed when tapping export without permission.',
      bugSeverity: 'High',
      userDevice: 'Google Pixel 8 (Android 15)',
      mediaLinks: const ['content://downloads/rw_img_1.png'],
      createdAt: DateTime(2026, 12, 6, 10, 30),
    );

    final id = await databaseService.insertFeedback(entry);
    expect(id, greaterThan(0));

    final entries = await databaseService.getAllFeedback();
    expect(entries.length, 1);
    expect(entries.first.userName, 'Jane Doe');
    expect(entries.first.bugTitle, 'Crash on export');
    expect(entries.first.mediaLinks, ['content://downloads/rw_img_1.png']);

    final count = await databaseService.getFeedbackCount();
    expect(count, 1);

    await databaseService.clearAllFeedback();
    expect(await databaseService.getFeedbackCount(), 0);
  });
}


import 'package:equatable/equatable.dart';

class FeedbackEntry extends Equatable {
  const FeedbackEntry({
    this.id,
    required this.deviceOwnerName,
    required this.deviceOwnerEmail,
    required this.userName,
    required this.userEmail,
    required this.userContact,
    required this.bugTitle,
    required this.bugDescription,
    required this.bugSeverity,
    required this.userDevice,
    required this.mediaLinks,
    required this.createdAt,
  });

  final int? id;
  final String deviceOwnerName;
  final String deviceOwnerEmail;
  final String userName;
  final String userEmail;
  final String userContact;
  final String bugTitle;
  final String bugDescription;
  final String bugSeverity;
  final String userDevice;
  final List<String> mediaLinks;
  final DateTime createdAt;

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'device_owner_name': deviceOwnerName,
      'device_owner_email': deviceOwnerEmail,
      'user_name': userName,
      'user_email': userEmail,
      'user_contact': userContact,
      'bug_title': bugTitle,
      'bug_description': bugDescription,
      'bug_severity': bugSeverity,
      'user_device': userDevice,
      'media_links': mediaLinks.join(' | '),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory FeedbackEntry.fromMap(Map<String, Object?> map) {
    final rawLinks = (map['media_links'] as String?) ?? '';
    final links = rawLinks.isEmpty
        ? <String>[]
        : rawLinks.split(' | ').where((e) => e.isNotEmpty).toList();

    return FeedbackEntry(
      id: map['id'] as int?,
      deviceOwnerName: (map['device_owner_name'] as String?) ?? '',
      deviceOwnerEmail: (map['device_owner_email'] as String?) ?? '',
      userName: (map['user_name'] as String?) ?? '',
      userEmail: (map['user_email'] as String?) ?? '',
      userContact: (map['user_contact'] as String?) ?? '',
      bugTitle: (map['bug_title'] as String?) ?? '',
      bugDescription: (map['bug_description'] as String?) ?? '',
      bugSeverity: (map['bug_severity'] as String?) ?? 'Medium',
      userDevice: (map['user_device'] as String?) ?? 'Unknown Device',
      mediaLinks: links,
      createdAt: DateTime.tryParse((map['created_at'] as String?) ?? '') ??
          DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        deviceOwnerName,
        deviceOwnerEmail,
        userName,
        userEmail,
        userContact,
        bugTitle,
        bugDescription,
        bugSeverity,
        userDevice,
        mediaLinks,
        createdAt,
      ];
}


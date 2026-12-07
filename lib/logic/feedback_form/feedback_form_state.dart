import 'package:equatable/equatable.dart';
import '../../data/models/media_attachment.dart';

enum FeedbackFormStatus { editing, submitting, submitted, failure }

class FeedbackFormState extends Equatable {
  const FeedbackFormState({
    this.userName = '',
    this.userEmail = '',
    this.userContact = '',
    this.bugTitle = '',
    this.bugDescription = '',
    this.bugSeverity = 'Medium',
    this.attachments = const [],
    this.status = FeedbackFormStatus.editing,
    this.errorMessage,
  });

  final String userName;
  final String userEmail;
  final String userContact;
  final String bugTitle;
  final String bugDescription;
  final String bugSeverity;
  final List<MediaAttachment> attachments;
  final FeedbackFormStatus status;
  final String? errorMessage;

  FeedbackFormState copyWith({
    String? userName,
    String? userEmail,
    String? userContact,
    String? bugTitle,
    String? bugDescription,
    String? bugSeverity,
    List<MediaAttachment>? attachments,
    FeedbackFormStatus? status,
    String? errorMessage,
  }) {
    return FeedbackFormState(
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userContact: userContact ?? this.userContact,
      bugTitle: bugTitle ?? this.bugTitle,
      bugDescription: bugDescription ?? this.bugDescription,
      bugSeverity: bugSeverity ?? this.bugSeverity,
      attachments: attachments ?? this.attachments,
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        userName,
        userEmail,
        userContact,
        bugTitle,
        bugDescription,
        bugSeverity,
        attachments,
        status,
        errorMessage,
      ];
}


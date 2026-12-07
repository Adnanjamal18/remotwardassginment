import 'package:equatable/equatable.dart';
import '../../data/models/media_attachment.dart';

sealed class FeedbackFormEvent extends Equatable {
  const FeedbackFormEvent();

  @override
  List<Object?> get props => [];
}

class FeedbackUserDetailsUpdated extends FeedbackFormEvent {
  const FeedbackUserDetailsUpdated({
    required this.name,
    required this.email,
    required this.contact,
  });

  final String name;
  final String email;
  final String contact;

  @override
  List<Object?> get props => [name, email, contact];
}

class FeedbackBugDetailsUpdated extends FeedbackFormEvent {
  const FeedbackBugDetailsUpdated({
    required this.title,
    required this.description,
    required this.severity,
  });

  final String title;
  final String description;
  final String severity;

  @override
  List<Object?> get props => [title, description, severity];
}

class FeedbackMediaAdded extends FeedbackFormEvent {
  const FeedbackMediaAdded(this.attachment);

  final MediaAttachment attachment;

  @override
  List<Object?> get props => [attachment];
}

class FeedbackMediaRemoved extends FeedbackFormEvent {
  const FeedbackMediaRemoved(this.index);

  final int index;

  @override
  List<Object?> get props => [index];
}

class FeedbackSubmitted extends FeedbackFormEvent {
  const FeedbackSubmitted({
    required this.deviceOwnerName,
    required this.deviceOwnerEmail,
  });

  final String deviceOwnerName;
  final String deviceOwnerEmail;

  @override
  List<Object?> get props => [deviceOwnerName, deviceOwnerEmail];
}

class FeedbackFormReset extends FeedbackFormEvent {
  const FeedbackFormReset();
}


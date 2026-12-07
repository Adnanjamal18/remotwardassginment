import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/feedback_entry.dart';
import '../../data/models/media_attachment.dart';
import '../../data/services/database_service.dart';
import '../../data/services/device_info_service.dart';
import '../../data/services/storage_service.dart';
import 'feedback_form_event.dart';
import 'feedback_form_state.dart';

class FeedbackFormBloc extends Bloc<FeedbackFormEvent, FeedbackFormState> {
  FeedbackFormBloc({
    required DatabaseService databaseService,
    required StorageService storageService,
    required DeviceInfoService deviceInfoService,
  }) : this._(databaseService, storageService, deviceInfoService);

  FeedbackFormBloc._(
    this._databaseService,
    this._storageService,
    this._deviceInfoService,
  ) : super(const FeedbackFormState()) {
    on<FeedbackUserDetailsUpdated>(_onUserDetailsUpdated);
    on<FeedbackBugDetailsUpdated>(_onBugDetailsUpdated);
    on<FeedbackMediaAdded>(_onMediaAdded);
    on<FeedbackMediaRemoved>(_onMediaRemoved);
    on<FeedbackSubmitted>(_onSubmitted);
    on<FeedbackFormReset>(_onReset);
  }

  final DatabaseService _databaseService;
  final StorageService _storageService;
  final DeviceInfoService _deviceInfoService;

  void _onUserDetailsUpdated(
    FeedbackUserDetailsUpdated event,
    Emitter<FeedbackFormState> emit,
  ) {
    emit(
      state.copyWith(
        userName: event.name.trim(),
        userEmail: event.email.trim(),
        userContact: event.contact.trim(),
        status: FeedbackFormStatus.editing,
      ),
    );
  }

  void _onBugDetailsUpdated(
    FeedbackBugDetailsUpdated event,
    Emitter<FeedbackFormState> emit,
  ) {
    emit(
      state.copyWith(
        bugTitle: event.title.trim(),
        bugDescription: event.description.trim(),
        bugSeverity: event.severity,
        status: FeedbackFormStatus.editing,
      ),
    );
  }

  void _onMediaAdded(
    FeedbackMediaAdded event,
    Emitter<FeedbackFormState> emit,
  ) {
    final updated = List<MediaAttachment>.from(state.attachments)
      ..add(event.attachment);
    emit(
      state.copyWith(
        attachments: updated,
        status: FeedbackFormStatus.editing,
      ),
    );
  }

  void _onMediaRemoved(
    FeedbackMediaRemoved event,
    Emitter<FeedbackFormState> emit,
  ) {
    if (event.index < 0 || event.index >= state.attachments.length) {
      return;
    }
    final updated = List<MediaAttachment>.from(state.attachments)
      ..removeAt(event.index);
    emit(
      state.copyWith(
        attachments: updated,
        status: FeedbackFormStatus.editing,
      ),
    );
  }

  Future<void> _onSubmitted(
    FeedbackSubmitted event,
    Emitter<FeedbackFormState> emit,
  ) async {
    emit(state.copyWith(status: FeedbackFormStatus.submitting, errorMessage: null));
    try {
      final savedUris = <String>[];
      for (final attachment in state.attachments) {
        final uri = await _storageService.saveMediaToDownloads(
          sourceFilePath: attachment.sourcePath,
          targetFileName: attachment.fileName,
        );
        savedUris.add(uri);
      }

      final deviceSummary = await _deviceInfoService.getDeviceSummary();

      final entry = FeedbackEntry(
        deviceOwnerName: event.deviceOwnerName,
        deviceOwnerEmail: event.deviceOwnerEmail,
        userName: state.userName,
        userEmail: state.userEmail,
        userContact: state.userContact,
        bugTitle: state.bugTitle,
        bugDescription: state.bugDescription,
        bugSeverity: state.bugSeverity,
        userDevice: deviceSummary,
        mediaLinks: savedUris,
        createdAt: DateTime.now(),
      );

      await _databaseService.insertFeedback(entry);
      emit(state.copyWith(status: FeedbackFormStatus.submitted));
    } catch (e) {
      emit(
        state.copyWith(
          status: FeedbackFormStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onReset(
    FeedbackFormReset event,
    Emitter<FeedbackFormState> emit,
  ) {
    emit(const FeedbackFormState());
  }
}

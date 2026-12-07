import 'package:equatable/equatable.dart';

enum MediaType { image, video }

class MediaAttachment extends Equatable {
  const MediaAttachment({
    required this.sourcePath,
    required this.fileName,
    required this.type,
    this.savedUri,
  });

  final String sourcePath;
  final String fileName;
  final MediaType type;
  final String? savedUri;

  MediaAttachment copyWith({
    String? sourcePath,
    String? fileName,
    MediaType? type,
    String? savedUri,
  }) {
    return MediaAttachment(
      sourcePath: sourcePath ?? this.sourcePath,
      fileName: fileName ?? this.fileName,
      type: type ?? this.type,
      savedUri: savedUri ?? this.savedUri,
    );
  }

  @override
  List<Object?> get props => [sourcePath, fileName, type, savedUri];
}


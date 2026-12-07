import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/media_attachment.dart';

class MediaPreviewTile extends StatelessWidget {
  const MediaPreviewTile({
    super.key,
    required this.attachment,
    required this.onRemove,
  });

  final MediaAttachment attachment;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: attachment.type == MediaType.image
              ? Image.file(
                  File(attachment.sourcePath),
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _fallbackIcon(),
                )
              : _fallbackIcon(isVideo: true),
        ),
        title: Text(
          attachment.fileName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          attachment.type == MediaType.image ? 'Image attachment' : 'Video attachment',
          style: const TextStyle(color: AppTheme.mutedInk, fontSize: 12),
        ),
        trailing: IconButton(
          onPressed: onRemove,
          icon: const Icon(Icons.close_rounded, color: AppTheme.mutedInk),
          tooltip: 'Remove attachment',
        ),
      ),
    );
  }

  Widget _fallbackIcon({bool isVideo = false}) {
    return Container(
      width: 48,
      height: 48,
      color: AppTheme.primarySoft,
      child: Icon(
        isVideo ? Icons.videocam_rounded : Icons.image_rounded,
        color: AppTheme.primary,
      ),
    );
  }
}

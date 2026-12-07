import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/media_attachment.dart';
import '../../logic/auth/auth_bloc.dart';
import '../../logic/feedback_form/feedback_form_bloc.dart';
import '../../logic/feedback_form/feedback_form_event.dart';
import '../../logic/feedback_form/feedback_form_state.dart';
import '../widgets/animated_primary_button.dart';
import '../widgets/media_preview_tile.dart';
import '../widgets/step_progress_bar.dart';

class MediaCollectionScreen extends StatefulWidget {
  const MediaCollectionScreen({super.key});

  @override
  State<MediaCollectionScreen> createState() => _MediaCollectionScreenState();
}

class _MediaCollectionScreenState extends State<MediaCollectionScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      imageQuality: 88,
    );
    if (file == null || !mounted) {
      return;
    }
    final name = 'rw_img_${DateTime.now().millisecondsSinceEpoch}${p.extension(file.path)}';
    context.read<FeedbackFormBloc>().add(
          FeedbackMediaAdded(
            MediaAttachment(
              sourcePath: file.path,
              fileName: name,
              type: MediaType.image,
            ),
          ),
        );
  }

  Future<void> _pickVideo(ImageSource source) async {
    final file = await _picker.pickVideo(source: source);
    if (file == null || !mounted) {
      return;
    }
    final name = 'rw_vid_${DateTime.now().millisecondsSinceEpoch}${p.extension(file.path)}';
    context.read<FeedbackFormBloc>().add(
          FeedbackMediaAdded(
            MediaAttachment(
              sourcePath: file.path,
              fileName: name,
              type: MediaType.video,
            ),
          ),
        );
  }

  void _onSubmit() {
    final auth = context.read<AuthBloc>().state;
    context.read<FeedbackFormBloc>().add(
          FeedbackSubmitted(
            deviceOwnerName: auth.ownerName,
            deviceOwnerEmail: auth.ownerEmail,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FeedbackFormBloc, FeedbackFormState>(
      listener: (context, state) {
        if (state.status == FeedbackFormStatus.submitted) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.thankYou,
            (route) => false,
          );
        } else if (state.status == FeedbackFormStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppTheme.danger,
            ),
          );
        }
      },
      builder: (context, state) {
        final isSubmitting = state.status == FeedbackFormStatus.submitting;

        return Scaffold(
          appBar: AppBar(title: const Text('Attach Media')),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const StepProgressBar(
                    currentStep: 3,
                    label: 'Screenshots & Videos',
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Add visual context',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Attach screenshots, photos, or screen recordings. Files are stored safely in Downloads.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.mutedInk,
                        ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _MediaActionCard(
                          icon: Icons.photo_library_outlined,
                          label: 'Gallery Image',
                          onTap: isSubmitting
                              ? null
                              : () => _pickImage(ImageSource.gallery),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MediaActionCard(
                          icon: Icons.camera_alt_outlined,
                          label: 'Take Photo',
                          onTap: isSubmitting
                              ? null
                              : () => _pickImage(ImageSource.camera),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _MediaActionCard(
                          icon: Icons.video_library_outlined,
                          label: 'Gallery Video',
                          onTap: isSubmitting
                              ? null
                              : () => _pickVideo(ImageSource.gallery),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MediaActionCard(
                          icon: Icons.videocam_outlined,
                          label: 'Record Video',
                          onTap: isSubmitting
                              ? null
                              : () => _pickVideo(ImageSource.camera),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: state.attachments.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.collections_outlined,
                                  size: 44,
                                  color: AppTheme.mutedInk.withValues(alpha: 0.5),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'No media attached yet (optional)',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(color: AppTheme.mutedInk),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            itemCount: state.attachments.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              return MediaPreviewTile(
                                attachment: state.attachments[index],
                                onRemove: () {
                                  context
                                      .read<FeedbackFormBloc>()
                                      .add(FeedbackMediaRemoved(index));
                                },
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 16),
                  AnimatedPrimaryButton(
                    label: 'Submit Feedback',
                    icon: Icons.check_circle_outline_rounded,
                    isLoading: isSubmitting,
                    onPressed: _onSubmit,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MediaActionCard extends StatelessWidget {
  const _MediaActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: AppTheme.primary),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

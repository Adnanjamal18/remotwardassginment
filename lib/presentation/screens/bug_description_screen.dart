import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../logic/feedback_form/feedback_form_bloc.dart';
import '../../logic/feedback_form/feedback_form_event.dart';
import '../widgets/animated_primary_button.dart';
import '../widgets/step_progress_bar.dart';

class BugDescriptionScreen extends StatefulWidget {
  const BugDescriptionScreen({super.key});

  @override
  State<BugDescriptionScreen> createState() => _BugDescriptionScreenState();
}

class _BugDescriptionScreenState extends State<BugDescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late String _severity;

  static const List<String> _severities = ['Low', 'Medium', 'High', 'Critical'];

  @override
  void initState() {
    super.initState();
    final draft = context.read<FeedbackFormBloc>().state;
    _titleController = TextEditingController(text: draft.bugTitle);
    _descriptionController = TextEditingController(text: draft.bugDescription);
    _severity = draft.bugSeverity;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    context.read<FeedbackFormBloc>().add(
          FeedbackBugDetailsUpdated(
            title: _titleController.text,
            description: _descriptionController.text,
            severity: _severity,
          ),
        );
    Navigator.of(context).pushNamed(AppRoutes.mediaCollection);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bug Description')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const StepProgressBar(
                  currentStep: 2,
                  label: 'Bug or Issue Details',
                ),
                const SizedBox(height: 24),
                Text(
                  'Describe the issue',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Provide a concise title, severity level, and steps to reproduce.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.mutedInk,
                      ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Issue Title',
                    hintText: 'App freezes when opening settings',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter an issue title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  'Severity',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: _severities.map((level) {
                    final selected = _severity == level;
                    return ChoiceChip(
                      label: Text(level),
                      selected: selected,
                      selectedColor: AppTheme.primarySoft,
                      labelStyle: TextStyle(
                        color: selected ? AppTheme.primary : AppTheme.ink,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide(
                        color: selected ? AppTheme.primary : AppTheme.border,
                      ),
                      onSelected: (_) {
                        setState(() => _severity = level);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 6,
                  minLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Detailed Description',
                    hintText: 'What happened, what did you expect, and how can we reproduce it?',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 10) {
                      return 'Please provide at least 10 characters of detail';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                AnimatedPrimaryButton(
                  label: 'Continue to Media',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: _onNext,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


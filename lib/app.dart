import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/service_locator.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'logic/auth/auth_bloc.dart';
import 'logic/auth/auth_event.dart';
import 'logic/export/export_bloc.dart';
import 'logic/feedback_form/feedback_form_bloc.dart';

class RemoteWardApp extends StatelessWidget {
  const RemoteWardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => getIt<AuthBloc>()..add(const AuthCheckRequested()),
        ),
        BlocProvider<FeedbackFormBloc>(
          create: (_) => getIt<FeedbackFormBloc>(),
        ),
        BlocProvider<ExportBloc>(
          create: (_) => getIt<ExportBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'RemoteWard Feedback',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        initialRoute: AppRoutes.login,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}


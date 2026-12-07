import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remoteward/core/theme/app_theme.dart';
import 'package:remoteward/data/services/auth_service.dart';
import 'package:remoteward/logic/auth/auth_bloc.dart';
import 'package:remoteward/presentation/screens/google_login_screen.dart';

class _MockAuthService extends Mock implements AuthService {}

void main() {
  testWidgets('GoogleLoginScreen renders sign in CTA', (tester) async {
    final authService = _MockAuthService();
    when(() => authService.currentUser).thenReturn(null);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: BlocProvider(
          create: (_) => AuthBloc(authService: authService),
          child: const GoogleLoginScreen(),
        ),
      ),
    );

    expect(find.text('RemoteWard\nFeedback'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
  });
}

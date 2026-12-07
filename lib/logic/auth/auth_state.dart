import 'package:equatable/equatable.dart';

enum AuthStatus { unknown, unauthenticated, loading, authenticated, failure }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.ownerName = '',
    this.ownerEmail = '',
    this.ownerPhotoUrl,
    this.errorMessage,
  });

  final AuthStatus status;
  final String ownerName;
  final String ownerEmail;
  final String? ownerPhotoUrl;
  final String? errorMessage;

  AuthState copyWith({
    AuthStatus? status,
    String? ownerName,
    String? ownerEmail,
    String? ownerPhotoUrl,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      ownerName: ownerName ?? this.ownerName,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      ownerPhotoUrl: ownerPhotoUrl ?? this.ownerPhotoUrl,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        ownerName,
        ownerEmail,
        ownerPhotoUrl,
        errorMessage,
      ];
}


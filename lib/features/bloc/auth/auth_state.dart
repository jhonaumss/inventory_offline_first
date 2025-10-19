import 'package:equatable/equatable.dart';
import 'package:inventory_onffline_first/domain/entities/user.dart';

abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Estado inicial
class AuthInitial extends AuthState {}

/// Mientras se procesa login/logout o check
class AuthLoading extends AuthState {}

/// Usuario autenticado
class AuthAuthenticated extends AuthState {
  final UserEntity user;

  AuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user];
}

/// Usuario no autenticado
class AuthUnauthenticated extends AuthState {}

/// Error en autenticación
class AuthError extends AuthState {
  final String message;

  AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

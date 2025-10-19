import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Verifica si hay un usuario logueado localmente
class AuthCheckRequested extends AuthEvent {}

/// Inicia sesión
class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  AuthLoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

/// Cierra sesión
class AuthLogoutRequested extends AuthEvent {}

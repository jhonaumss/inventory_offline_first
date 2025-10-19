part of 'user_bloc.dart';

abstract class UserState extends Equatable {
  const UserState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial
class UserInitial extends UserState {}

/// Mientras se cargan los usuarios
class UserLoading extends UserState {}

/// Usuarios cargados correctamente
class UserLoaded extends UserState {
  final List<UserEntity> users;
  const UserLoaded(this.users);

  @override
  List<Object?> get props => [users];
}

/// Error en operaciones de usuario
class UserError extends UserState {
  final String message;
  const UserError(this.message);

  @override
  List<Object?> get props => [message];
}

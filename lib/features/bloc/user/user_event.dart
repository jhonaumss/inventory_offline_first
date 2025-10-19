part of 'user_bloc.dart';

abstract class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

/// Cargar todos los usuarios (sync = true para forzar sincronización remoto → local)
class LoadUsersEvent extends UserEvent {
  final bool sync;
  const LoadUsersEvent({this.sync = false});

  @override
  List<Object?> get props => [sync];
}

/// Agregar un usuario
class AddUserEvent extends UserEvent {
  final UserEntity user;
  const AddUserEvent(this.user);

  @override
  List<Object?> get props => [user];
}

class UpdateUserEvent extends UserEvent {
  final UserEntity user;
  const UpdateUserEvent(this.user);

  @override
  List<Object?> get props => [user];
}

/// Eliminar un usuario por userId
class DeleteUserEvent extends UserEvent {
  final String id;
  const DeleteUserEvent(this.id);

  @override
  List<Object?> get props => [id];
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:inventory_onffline_first/domain/entities/user.dart';
import 'package:inventory_onffline_first/domain/usecases/user/add_user.dart';
import 'package:inventory_onffline_first/domain/usecases/user/delete_user.dart';
import 'package:inventory_onffline_first/domain/usecases/user/get_users_.dart';
import 'package:inventory_onffline_first/domain/usecases/user/update_user.dart';

part 'user_event.dart';
part 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final GetUsers getUsers;
  final AddUser addUser;
  final DeleteUser deleteUser;
  final UpdateUser updateUser;

  UserBloc({
    required this.getUsers,
    required this.addUser,
    required this.deleteUser,
    required this.updateUser,
  }) : super(UserInitial()) {
    on<LoadUsersEvent>(_onLoadUsers);
    on<AddUserEvent>(_onAddUser);
    on<DeleteUserEvent>(_onDeleteUser);
    on<UpdateUserEvent>(_onUpdateUser);
  }

  Future<void> _onLoadUsers(
    LoadUsersEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    try {
      final users = await getUsers(sync: event.sync);
      emit(UserLoaded(users));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _onAddUser(AddUserEvent event, Emitter<UserState> emit) async {
    await addUser(event.user);
    add(const LoadUsersEvent());
  }

  Future<void> _onUpdateUser(
    UpdateUserEvent event,
    Emitter<UserState> emit,
  ) async {
    await updateUser(event.user);
    add(const LoadUsersEvent());
  }

  Future<void> _onDeleteUser(
    DeleteUserEvent event,
    Emitter<UserState> emit,
  ) async {
    await deleteUser(event.id);
    add(const LoadUsersEvent());
  }
}

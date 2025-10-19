import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inventory_onffline_first/domain/entities/user.dart';
import 'package:inventory_onffline_first/features/bloc/user/user_bloc.dart';

class UserFormPage extends StatefulWidget {
  final UserEntity? user;
  const UserFormPage({super.key, this.user});

  @override
  State<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController usernameCtrl;
  late TextEditingController emailCtrl;
  late TextEditingController passwordCtrl;
  String? selectedRole;

  final List<String> roles = ['administrador', 'geerente', 'vendedor'];

  @override
  void initState() {
    super.initState();
    usernameCtrl = TextEditingController(text: widget.user?.username ?? '');
    emailCtrl = TextEditingController(text: widget.user?.email ?? '');
    passwordCtrl = TextEditingController();
    selectedRole = widget.user?.role ?? 'vendedor';
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.user != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar usuario' : 'Nuevo usuario'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: usernameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre de usuario',
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Campo obligatorio' : null,
              ),
              TextFormField(
                controller: emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Campo obligatorio' : null,
              ),
              if (!isEditing)
                TextFormField(
                  controller: passwordCtrl,
                  decoration: const InputDecoration(labelText: 'Contraseña'),
                  obscureText: true,
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Campo obligatorio' : null,
                ),
              DropdownButtonFormField<String>(
                initialValue: selectedRole,
                decoration: const InputDecoration(labelText: 'Rol'),
                items: roles
                    .map(
                      (role) =>
                          DropdownMenuItem(value: role, child: Text(role)),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() => selectedRole = value);
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: Icon(isEditing ? Icons.save : Icons.add),
                label: Text(isEditing ? 'Actualizar' : 'Guardar'),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final user = UserEntity(
                      id: widget.user?.id,
                      username: usernameCtrl.text,
                      email: emailCtrl.text,
                      password: passwordCtrl.text,
                      role: selectedRole!,
                    );

                    if (isEditing) {
                      // no tienes evento UpdateUser aún, pero puedes agregarlo luego
                      context.read<UserBloc>().add(AddUserEvent(user));
                    } else {
                      context.read<UserBloc>().add(AddUserEvent(user));
                    }

                    Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

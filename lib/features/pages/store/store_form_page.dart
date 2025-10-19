import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inventory_onffline_first/domain/entities/store_entity.dart';
import 'package:inventory_onffline_first/features/bloc/store/store_bloc.dart';

class StoreFormPage extends StatefulWidget {
  final StoreEntity? store;
  const StoreFormPage({super.key, this.store});

  @override
  State<StoreFormPage> createState() => _StoreFormPageState();
}

class _StoreFormPageState extends State<StoreFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController nameCtrl;
  late TextEditingController locationCtrl;
  late TextEditingController phoneCtrl;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.store?.name ?? '');
    locationCtrl = TextEditingController(text: widget.store?.location ?? '');
    phoneCtrl = TextEditingController(text: widget.store?.phone ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.store != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Editar Tienda' : 'Nueva Tienda')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) => v == null || v.isEmpty ? 'Campo obligatorio' : null,
              ),
              TextFormField(
                controller: locationCtrl,
                decoration: const InputDecoration(labelText: 'Ubicación'),
                validator: (v) => v == null || v.isEmpty ? 'Campo obligatorio' : null,
              ),
              TextFormField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: 'Teléfono'),
                validator: (v) => v == null || v.isEmpty ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: Icon(isEditing ? Icons.save : Icons.add),
                label: Text(isEditing ? 'Actualizar' : 'Guardar'),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final store = StoreEntity(
                      id: widget.store?.id,
                      name: nameCtrl.text,
                      location: locationCtrl.text,
                      phone: phoneCtrl.text,
                      createdAt: widget.store?.createdAt ?? DateTime.now(),
                    );

                    if (isEditing) {
                      context.read<StoreBloc>().add(UpdateStoreEvent(store));
                    } else {
                      context.read<StoreBloc>().add(AddStoreEvent(store));
                    }

                    Navigator.pop(context);
                  }
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}

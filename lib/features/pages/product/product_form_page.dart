import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inventory_onffline_first/domain/entities/product_entity.dart';
import 'package:inventory_onffline_first/domain/entities/store_entity.dart';
import 'package:inventory_onffline_first/domain/entities/warehouse_entity.dart';
import 'package:inventory_onffline_first/features/bloc/product/product_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/store/store_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/warehouse/warehouse_bloc.dart';

class ProductFormPage extends StatefulWidget {
  final ProductEntity? product;
  const ProductFormPage({super.key, this.product});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameCtrl;
  late TextEditingController categoryCtrl;
  late TextEditingController qtyCtrl;
  late TextEditingController priceCtrl;
  late TextEditingController imageCtrl;

  String? locationType = 'store'; // “store” o “warehouse”
  int? selectedLocationId;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    nameCtrl = TextEditingController(text: p?.name ?? '');
    categoryCtrl = TextEditingController(text: p?.category ?? '');
    qtyCtrl = TextEditingController(text: p?.quantity.toString() ?? '');
    priceCtrl = TextEditingController(text: p?.price.toString() ?? '');
    imageCtrl = TextEditingController(text: p?.imageUrl ?? '');
    locationType = 'store';

    // inicializa tipo de ubicación
    if (p?.storeId != null) {
      locationType = 'store';
      selectedLocationId = p?.storeId;
    } else if (p?.warehouseId != null) {
      locationType = 'warehouse';
      selectedLocationId = p?.warehouseId;
    }

    // dispara carga de tiendas y almacenes
    context.read<StoreBloc>().add(LoadStores());
    context.read<WarehouseBloc>().add(LoadWarehouses());
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.product != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar producto' : 'Nuevo producto'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Campo obligatorio' : null,
              ),
              TextFormField(
                controller: categoryCtrl,
                decoration: const InputDecoration(labelText: 'Categoría'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Campo obligatorio' : null,
              ),
              TextFormField(
                controller: qtyCtrl,
                decoration: const InputDecoration(labelText: 'Cantidad'),
                keyboardType: TextInputType.number,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Campo obligatorio' : null,
              ),
              TextFormField(
                controller: priceCtrl,
                decoration: const InputDecoration(labelText: 'Precio'),
                keyboardType: TextInputType.number,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: imageCtrl,
                decoration: const InputDecoration(
                  labelText: 'URL de imagen',
                  hintText: 'Pega el link de la imagen del producto',
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              if (imageCtrl.text.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: imageCtrl.text.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: imageCtrl.text,
                          placeholder: (_, __) =>
                              const CircularProgressIndicator(),
                          errorWidget: (_, __, ___) =>
                              const Icon(Icons.image_not_supported),
                          width: double.infinity,
                          height: 180,
                          fit: BoxFit.cover,
                        )
                      : const Icon(Icons.image_not_supported, size: 40),
                ),
              const SizedBox(height: 24),
              // const Text(
              //   'Ubicación del producto',
              //   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              // ),
              // const SizedBox(height: 8),

              // Elegir tipo de ubicación
              // DropdownButtonFormField<String>(
              //   initialValue: locationType,
              //   decoration: const InputDecoration(labelText: 'Tipo de ubicación'),
              //   items: const [
              //     DropdownMenuItem(value: 'store', child: Text('Tienda')),
              //     DropdownMenuItem(value: 'warehouse', child: Text('Almacén')),
              //   ],
              //   onChanged: (value) {
              //     setState(() {
              //       locationType = value;
              //       selectedLocationId = null;
              //     });
              //   },
              //   validator: (v) => v == null ? 'Selecciona una opción' : null,
              // ),
              // const SizedBox(height: 12),

              // Dropdown dinámico de tiendas o almacenes
              if (locationType == 'store')
                BlocBuilder<StoreBloc, StoreState>(
                  builder: (context, state) {
                    if (state is StoreLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is StoreLoaded) {
                      return DropdownButtonFormField<int>(
                        initialValue: selectedLocationId,
                        decoration: const InputDecoration(
                          labelText: 'Selecciona tienda',
                        ),
                        items: state.stores
                            .map(
                              (StoreEntity store) => DropdownMenuItem<int>(
                                value: store.id,
                                child: Text(store.name),
                              ),
                            )
                            .toList(),
                        onChanged: isEditing
                            ? null
                            : (v) => setState(() => selectedLocationId = v),
                        validator: (v) =>
                            v == null ? 'Selecciona una tienda' : null,
                      );
                    } else {
                      return const Text('No se pudieron cargar las tiendas.');
                    }
                  },
                ),

              if (locationType == 'warehouse')
                BlocBuilder<WarehouseBloc, WarehouseState>(
                  builder: (context, state) {
                    if (state is WarehouseLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is WarehouseLoaded) {
                      return DropdownButtonFormField<int>(
                        value: selectedLocationId,
                        decoration: const InputDecoration(
                          labelText: 'Selecciona almacén',
                        ),
                        items: state.warehouses
                            .map(
                              (WarehouseEntity w) => DropdownMenuItem<int>(
                                value: w.id,
                                child: Text(w.name),
                              ),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => selectedLocationId = v),
                        validator: (v) =>
                            v == null ? 'Selecciona un almacén' : null,
                      );
                    } else {
                      return const Text('No se pudieron cargar los almacenes.');
                    }
                  },
                ),

              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: Icon(isEditing ? Icons.save : Icons.add),
                label: Text(isEditing ? 'Actualizar' : 'Guardar'),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final newProduct = ProductEntity(
                      id: widget.product?.id,
                      name: nameCtrl.text,
                      category: categoryCtrl.text,
                      quantity: int.parse(qtyCtrl.text),
                      price: double.parse(priceCtrl.text),
                      imageUrl: imageCtrl.text,
                      storeId: locationType == 'store'
                          ? selectedLocationId
                          : null,
                      warehouseId: locationType == 'warehouse'
                          ? selectedLocationId
                          : null,
                    );

                    context.read<ProductBloc>().add(
                      AddProductEvent(newProduct),
                    );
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

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:inventory_onffline_first/features/bloc/auth/auth_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/auth/auth_state.dart';
import 'package:inventory_onffline_first/features/bloc/cart/cart_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/product/product_bloc.dart';
import 'package:inventory_onffline_first/features/pages/sales/payment_success_page.dart';

class CustomerInfo {
  final String ciNIT;
  final String fullName;

  CustomerInfo({required this.ciNIT, required this.fullName});
}

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  Future<CustomerInfo?> showCustomerFormModal(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final ciController = TextEditingController();
    final nameController = TextEditingController();
    bool isSubmitting = false;

    return showModalBottomSheet<CustomerInfo>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            // Validators
            String? validateCi(String? val) {
              if (val == null || val.trim().isEmpty) return 'CI/NIT requerido';
              final v = val.trim();
              // Acepta números largos y NIT con guiones o letras
              final valid = RegExp(r'^[0-9A-Za-z\-\s]{5,20}$');
              if (!valid.hasMatch(v)) return 'CI/NIT inválido';
              return null;
            }

            String? validateName(String? val) {
              if (val == null || val.trim().isEmpty)
                return 'Apellido y nombre requerido';
              if (val.trim().length < 3) return 'Nombre muy corto';
              return null;
            }

            Future<void> submit() async {
              if (!_formKey.currentState!.validate()) return;
              setState(() => isSubmitting = true);
              // Simular trabajo asíncrono si necesitas (ej: verificación)
              await Future.delayed(const Duration(milliseconds: 300));
              final info = CustomerInfo(
                ciNIT: ciController.text.trim(),
                fullName: nameController.text.trim(),
              );
              // Cerrar modal devolviendo datos
              if (Navigator.of(context).canPop())
                Navigator.of(context).pop(info);
              setState(() => isSubmitting = false);
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                top: 16,
                left: 16,
                right: 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Datos del cliente',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: ciController,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'CI / NIT',
                            hintText: 'Ej: 1234567 o 123456789-1',
                            border: OutlineInputBorder(),
                          ),
                          validator: validateCi,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: nameController,
                          keyboardType: TextInputType.name,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'Apellido y Nombre',
                            hintText: 'Ej: Pérez Gómez Juan',
                            border: OutlineInputBorder(),
                          ),
                          validator: validateName,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: isSubmitting
                                    ? null
                                    : () {
                                        Navigator.of(context).pop(null);
                                      },
                                child: const Text('Cancelar'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: isSubmitting ? null : submit,
                                child: isSubmitting
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text('Continuar a pago'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: 'Bs ', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(title: const Text('Carrito de compras')),
      body: BlocConsumer<CartBloc, CartState>(
        listener: (context, state) {
          if (state is CartError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is CartCheckoutSuccess) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => PaymentSuccessPage(summary: state.summary),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is CartLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is CartLoaded) {
            final items = state.items;
            if (items.isEmpty) {
              return const Center(
                child: Text(
                  'Tu carrito está vacío.',
                  style: TextStyle(fontSize: 16),
                ),
              );
            }

            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final item = items[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: item.product.imageUrl.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: item.product.imageUrl,
                                    placeholder: (_, __) =>
                                        const CircularProgressIndicator(),
                                    errorWidget: (_, __, ___) =>
                                        const Icon(Icons.image_not_supported),
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(Icons.inventory_2, size: 40),
                          ),
                          title: Text(
                            item.product.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bs ${item.product.price.toStringAsFixed(2)}',
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Subtotal: Bs ${(item.quantity * item.product.price).toStringAsFixed(2)}',
                              ),
                            ],
                          ),
                          trailing: SizedBox(
                            height: 48,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  iconSize: 22,
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: item.quantity > 1
                                      ? () {
                                          context.read<CartBloc>().add(
                                            UpdateCartItemEvent(
                                              item.product.id!,
                                              item.quantity - 1,
                                            ),
                                          );
                                          context.read<CartBloc>().add(
                                            LoadCartEvent(),
                                          );
                                        }
                                      : null,
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: Text(
                                    '${item.quantity}',
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ),
                                IconButton(
                                  iconSize: 22,
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed:
                                      item.quantity < item.product.quantity
                                      ? () {
                                          context.read<CartBloc>().add(
                                            UpdateCartItemEvent(
                                              item.product.id!,
                                              item.quantity + 1,
                                            ),
                                          );
                                          context.read<CartBloc>().add(
                                            LoadCartEvent(),
                                          );
                                        }
                                      : () {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'No puedes exceder el stock disponible',
                                              ),
                                            ),
                                          );
                                        },
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.redAccent,
                                  ),
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: const Text('Eliminar producto'),
                                        content: Text(
                                          '¿Deseas eliminar "${item.product.name}" del carrito?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: const Text('Cancelar'),
                                          ),
                                          ElevatedButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            child: const Text('Eliminar'),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (confirm == true) {
                                      context.read<CartBloc>().add(
                                        RemoveCartItemEvent(item.product.id!),
                                      );
                                      context.read<CartBloc>().add(
                                        LoadCartEvent(),
                                      );
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            '"${item.product.name}" eliminado del carrito',
                                          ),
                                          duration: const Duration(seconds: 1),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // 🔹 Total y botón de pago
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade50,
                    border: const Border(
                      top: BorderSide(color: Colors.black12),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Total: ${currency.format(state.total)}',
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.payment, color: Colors.white),
                        label: const Text(
                          'Proceder al pago',
                          style: TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        // onPressed: () {
                        //   final authState = context.read<AuthBloc>().state;
                        //   String authorId = '';

                        //   if (authState is AuthAuthenticated) {
                        //     authorId = authState.user.id!;
                        //   }
                        //   context.read<CartBloc>().add(
                        //     CheckoutCartEvent(authorId),
                        //   );
                        //   context.read<ProductBloc>().add(LoadProductsEvent());
                        // },
                        onPressed: () async {
                          // 1) Mostrar modal y esperar datos del cliente
                          final customer = await showCustomerFormModal(context);
                          if (customer == null) {
                            // usuario canceló
                            return;
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Cliente: ${customer.fullName} (CI/NIT: ${customer.ciNIT})',
                              ),
                            ),
                          );
                          final authState = context.read<AuthBloc>().state;
                          String authorId = '';

                          if (authState is AuthAuthenticated) {
                            authorId = authState.user.id!;
                          }
                          context.read<CartBloc>().add(
                            CheckoutCartEvent(authorId, customer),
                          );
                          context.read<ProductBloc>().add(LoadProductsEvent());
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          } else if (state is CartError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

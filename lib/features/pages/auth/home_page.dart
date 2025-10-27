import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inventory_onffline_first/domain/entities/user.dart';
import 'package:inventory_onffline_first/features/bloc/auth/auth_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/auth/auth_event.dart';
import 'package:inventory_onffline_first/features/navigation/sidebar.dart';
import 'package:inventory_onffline_first/features/pages/product/product_list_page.dart';
import 'package:inventory_onffline_first/features/pages/sales/sales_list_page.dart';
import 'package:inventory_onffline_first/features/pages/store/store_list_page.dart';
import 'package:inventory_onffline_first/features/pages/transfer/transfer_list_page.dart';
import 'package:inventory_onffline_first/features/pages/user/user_list_page.dart';
import 'package:inventory_onffline_first/features/pages/warehouse/warehouse_list_page.dart';

class HomePage extends StatefulWidget {
  final UserEntity currentUser;
  const HomePage({super.key, required this.currentUser});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _selectedPage = 'dashboard';

  Widget _buildPage() {
    switch (_selectedPage) {
      case 'stores':
        return const StoreListPage();
      case 'warehouses':
        return const WarehouseListPage();
      case 'users':
        return const UserListPage();
      case 'products':
        return const ProductListPage();
      case 'transfers_reports':
        return const TransferListPage();
      case 'sales':
        return const Center(child: Text('Registro de ventas'));
      case 'sales_reports':
        return const SaleListPage();
      default:
        return const Center(child: Text('Bienvenido al Dashboard'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Sidebar(
        currentUser: widget.currentUser,
        onSelectPage: (page) {
          if (page == 'logout') {
            context.read<AuthBloc>().add(AuthLogoutRequested());
          } else {
            setState(() => _selectedPage = page);
            Navigator.pop(context); // Cierra el Drawer
          }
        },
      ),
      appBar: AppBar(title: Text(_selectedPage.toUpperCase())),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _buildPage(),
      ),
    );
  }
}

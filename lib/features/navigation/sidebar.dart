import 'package:flutter/material.dart';
import 'package:inventory_onffline_first/domain/entities/user.dart';

class Sidebar extends StatelessWidget {
  final UserEntity currentUser;
  final Function(String) onSelectPage;

  const Sidebar({
    super.key,
    required this.currentUser,
    required this.onSelectPage,
  });

  @override
  Widget build(BuildContext context) {
    final isAdmin = currentUser.role == 'administrador';
    //final isManager = currentUser.role == 'gerente';
    final isSeller = currentUser.role == 'vendedor';

    return Drawer(
      backgroundColor: Colors.grey[50],
      child: ListView(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(currentUser.username),
            accountEmail: Text(currentUser.email),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: Colors.black),
            ),
          ),

          _buildItem(
            Icons.dashboard,
            'Dashboard',
            () => onSelectPage('dashboard'),
          ),

          if (isAdmin) ...[
            _buildSectionTitle('Administración'),
            _buildItem(Icons.people, 'Usuarios', () => onSelectPage('users')),
            _buildItem(Icons.store, 'Tiendas', () => onSelectPage('stores')),
            _buildItem(
              Icons.warehouse,
              'Almacenes',
              () => onSelectPage('warehouses'),
            ),
            ...[
              _buildSectionTitle('Ventas'),
              _buildItem(
                Icons.receipt_long,
                'Historial de ventas',
                () => onSelectPage('sales_reports'),
              ),
            ],
          ],
          ...[
            _buildSectionTitle('Gestión'),
            _buildItem(
              Icons.inventory,
              'Productos',
              () => onSelectPage('products'),
            ),
          ],
          if (isSeller) ...[
            _buildSectionTitle('Ventas'),
            _buildItem(
              Icons.shopping_cart,
              'Registrar retiro',
              () => onSelectPage('sales'),
            ),
          ],

          const Divider(),
          _buildItem(
            Icons.logout,
            'Cerrar sesión',
            () => onSelectPage('logout'),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.blueGrey),
      title: Text(title),
      onTap: onTap,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ),
      ),
    );
  }
}

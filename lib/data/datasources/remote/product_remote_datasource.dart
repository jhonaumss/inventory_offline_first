import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:inventory_onffline_first/data/models/product_model.dart';

class ProductRemoteDataSource {
  final SupabaseClient client;
  ProductRemoteDataSource(this.client);

  Future<List<ProductModel>> fetchAll() async {
    final response = await client.from('products').select();
    return (response as List).map((e) {
      final p = ProductModel()
        ..id = e['id']
        ..name = e['name']
        ..category = e['category']
        ..quantity = e['quantity']
        ..price = (e['price'] as num).toDouble()
        ..imageUrl = e['image_url'] ?? ''
        ..storeId = e['store_id']
        ..warehouseId = e['warehouse_id'];
      return p;
    }).toList();
  }

  Future<void> insert(ProductModel model) async {
    await client.from('products').insert({
      'name': model.name,
      'category': model.category,
      'quantity': model.quantity,
      'price': model.price,
      'image_url': model.imageUrl,
      'store_id': model.storeId,
      'warehouse_id': model.warehouseId,
    });
  }

  Future<void> delete(int id) async {
    await client.from('products').delete().eq('id', id);
  }
}

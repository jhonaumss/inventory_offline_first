import 'package:isar/isar.dart';
import 'package:inventory_onffline_first/data/models/product_model.dart';

part 'cart_item_model.g.dart';

@collection
class CartItemModel {
  Id id = Isar.autoIncrement;

  late int productId;
  late int quantity;
  late double price;
  late String name;
  late String imageUrl;
  @ignore
  ProductModel? product;

  CartItemModel();

  factory CartItemModel.fromProduct(ProductModel product, int qty) {
    return CartItemModel()
      ..productId = product.id
      ..quantity = qty
      ..price = product.price
      ..name = product.name
      ..imageUrl = product.imageUrl
      ..product = product;
  }
}

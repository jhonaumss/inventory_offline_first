import 'package:inventory_onffline_first/data/models/cart_item_model.dart';
import 'package:inventory_onffline_first/data/models/product_model.dart';
import 'package:inventory_onffline_first/data/models/sale_model.dart';
import 'package:inventory_onffline_first/data/models/store_model.dart';
import 'package:inventory_onffline_first/data/models/sync_queue_model.dart';
import 'package:inventory_onffline_first/data/models/transfer_model.dart';
import 'package:inventory_onffline_first/data/models/user_model.dart';
import 'package:inventory_onffline_first/data/models/warehouse_model.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

class IsarService {
  final Isar isar;
  IsarService(this.isar);
  static Isar? _isar;

  /// Retorna el singleton de IsarService
  static Future<IsarService> getInstance() async {
    if (_isar == null) {
      final dir = await getApplicationDocumentsDirectory();
      _isar = await Isar.open(
        [
          UserModelSchema,
          WarehouseModelSchema,
          StoreModelSchema,
          ProductModelSchema,
          TransferModelSchema,
          SyncQueueModelSchema,
          SaleModelSchema,
          CartItemModelSchema,
          // Agregar aquí cada nuevo modelo registrado
        ],
        directory: dir.path,
        inspector: true, // Desactivarlo en producción
      );
    }
    return IsarService(_isar!);
  }

  /// Limpia todos los registros de todas las colecciones
  Future<void> clearAll() async {
    await isar.writeTxn(() async {
      await isar.clear();
    });
  }

  /// Cierra la base de datos
  static Future<void> close() async {
    await _isar?.close();
    _isar = null;
  }
}

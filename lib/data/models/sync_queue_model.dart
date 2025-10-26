// lib/data/models/sync_queue_model.dart
import 'package:isar/isar.dart';

part 'sync_queue_model.g.dart';

@collection
class SyncQueueModel {
  Id id = Isar.autoIncrement;
  late String itemId;
  late String entityType; // 'transfer', ...
  late String operation; // 'create','update','delete'
  late String payload; // JSON string
  late DateTime createdAt;
  late int attempts = 0;
  late String status = 'pending'; // pending, processing, done, failed
}

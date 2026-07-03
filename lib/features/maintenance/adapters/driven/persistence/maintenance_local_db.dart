import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../../domain/models/work_order.dart';
import '../../../domain/models/sync_action.dart';

class MaintenanceLocalDb {
  static final MaintenanceLocalDb _instance = MaintenanceLocalDb._internal();
  factory MaintenanceLocalDb() => _instance;
  MaintenanceLocalDb._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'maintenance_v1.db');
    return await openDatabase(
      path,
      version: 2,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('DROP TABLE IF EXISTS work_orders');
          await db.execute('DROP TABLE IF EXISTS sync_actions');
          await db.execute('''
            CREATE TABLE work_orders (
              id TEXT PRIMARY KEY,
              title TEXT,
              description TEXT,
              assetId TEXT,
              assetName TEXT,
              scheduleId TEXT,
              priority TEXT,
              status TEXT,
              maintenanceCategory TEXT,
              maintenanceType TEXT,
              scheduledStartDate TEXT,
              scheduledEndDate TEXT,
              isMetricMeasurement INTEGER,
              assignedToId TEXT,
              createdAt TEXT,
              updatedAt TEXT,
              interventionsJson TEXT
            )
          ''');
          await db.execute('''
            CREATE TABLE sync_actions (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              workOrderId TEXT,
              actionType TEXT,
              payloadJson TEXT,
              createdAt TEXT
            )
          ''');
        }
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE work_orders (
            id TEXT PRIMARY KEY,
            title TEXT,
            description TEXT,
            assetId TEXT,
            assetName TEXT,
            scheduleId TEXT,
            priority TEXT,
            status TEXT,
            maintenanceCategory TEXT,
            maintenanceType TEXT,
            scheduledStartDate TEXT,
            scheduledEndDate TEXT,
            isMetricMeasurement INTEGER,
            assignedToId TEXT,
            createdAt TEXT,
            updatedAt TEXT,
            interventionsJson TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE sync_actions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            workOrderId TEXT,
            actionType TEXT,
            payloadJson TEXT,
            createdAt TEXT
          )
        ''');
      },
    );
  }

  Future<void> cacheWorkOrders(List<WorkOrder> workOrders) async {
    final db = await database;
    Batch batch = db.batch();
    for (var wo in workOrders) {
      batch.insert(
        'work_orders',
        wo.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<WorkOrder>> getCachedWorkOrders() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('work_orders');
    return maps.map((e) => WorkOrder.fromMap(e)).toList();
  }

  Future<void> addSyncAction(SyncAction action) async {
    final db = await database;
    await db.insert('sync_actions', action.toMap());
  }

  Future<List<SyncAction>> getPendingSyncActions() async {
    final db = await database;
    final maps = await db.query('sync_actions', orderBy: 'createdAt ASC');
    return maps.map((e) => SyncAction.fromMap(e)).toList();
  }

  Future<void> removeSyncAction(int id) async {
    final db = await database;
    await db.delete('sync_actions', where: 'id = ?', whereArgs: [id]);
  }
}

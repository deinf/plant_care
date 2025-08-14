import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/plant_model.dart';

class DBService {
  static Database? _db;

  static Future<void> init() async {
    if (_db != null) return;
    _db = await openDatabase(
      join(await getDatabasesPath(), 'plants.db'),
      onCreate: (db, version) {
        return db.execute(
          '''
          CREATE TABLE plants(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            plantName TEXT,
            lastWatered TEXT,
            notes TEXT,
            isSynced INTEGER,
            remoteId TEXT
          )
          '''
        );
      },
      version: 1,
    );
  }

  static Future<void> insertPlant(PlantModel plant) async {
    await _db!.insert(
      'plants',
      plant.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<PlantModel>> getPlants() async {
    final List<Map<String, dynamic>> maps = await _db!.query('plants');
    return List.generate(maps.length, (i) => PlantModel.fromMap(maps[i]));
  }

  static Future<void> updatePlant(PlantModel plant) async {
    await _db!.update(
      'plants',
      plant.toMap(),
      where: 'id = ?',
      whereArgs: [plant.id],
    );
  }

  static Future<void> deletePlantsByIds(List<int?> ids) async {
    if (ids.isEmpty) return;
    final idPlaceholders = List.filled(ids.length, '?').join(',');
    await _db!.delete(
      'plants',
      where: 'id IN ($idPlaceholders)',
      whereArgs: ids,
    );
  }

  static Future<void> clearAllPlants() async {
    await _db!.delete('plants');
  }
}

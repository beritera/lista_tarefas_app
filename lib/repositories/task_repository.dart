import '../database/connection_db.dart';
import '../models/task_model.dart';

class TaskRepository {
  final String tableName = 'tasks';

  Future<int> create(TaskModel task) async {
    final db = await ConnectionDb.instance.database;
    return await db.insert(tableName, task.toMap());
  }

  Future<List<TaskModel>> getAll() async {
    final db = await ConnectionDb.instance.database;

    final result = await db.query(
      tableName,
      orderBy: 'id DESC',
    );

    return result.map((map) => TaskModel.fromMap(map)).toList();
  }

  Future<TaskModel?> getById(int id) async {
    final db = await ConnectionDb.instance.database;

    final result = await db.query(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isEmpty) return null;

    return TaskModel.fromMap(result.first);
  }

  Future<int> update(TaskModel task) async {
    final db = await ConnectionDb.instance.database;

    return await db.update(
      tableName,
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await ConnectionDb.instance.database;

    return await db.delete(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
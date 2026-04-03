import 'package:mobile_app/db/database_helper.dart';
import 'package:mobile_app/models/task.dart';

class TaskService {
  final db = DatabaseHelper.instance;

  Future<List<Task>> getAllTasks() async {
    final data = await db.getTasks();
    return data.map((e) => Task.fromMap(e)).toList();
  }

  Future<void> addTask(Task task) async {
    await db.insertTask(task.toMap());
  }

  Future<void> updateTask(Task task) async {
    await db.updateTask(task.toMap());
  }

  Future<void> deleteTask(int id) async {
    await db.deleteTask(id);
  }
}
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/local_task_data_source.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final LocalTaskDataSource localDataSource;

  TaskRepositoryImpl(this.localDataSource);

  @override
  Future<Task> createTask(Task task) async {
    final taskModel = TaskModel.fromEntity(task);
    final createdTask = await localDataSource.createTask(taskModel);
    return createdTask;
  }

  @override
  Future<void> deleteTask(String id) async {
    await localDataSource.deleteTask(id);
  }

  @override
  Future<Task> getTask(String id) async {
    final task = await localDataSource.getTask(id);
    return task;
  }

  @override
  Future<List<Task>> getTasks() async {
    final tasks = await localDataSource.getTasks();
    return tasks;
  }

  @override
  Future<Task> updateTask(Task task) async {
    final taskModel = TaskModel.fromEntity(task);
    final updatedTask = await localDataSource.updateTask(taskModel);
    return updatedTask;
  }
}
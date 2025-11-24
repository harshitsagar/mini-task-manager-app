import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import '../../core/constants/app_constants.dart';
import '../models/task_model.dart';

abstract class LocalTaskDataSource {
  Future<List<TaskModel>> getTasks();
  Future<TaskModel> getTask(String id);
  Future<TaskModel> createTask(TaskModel task);
  Future<TaskModel> updateTask(TaskModel task);
  Future<void> deleteTask(String id);
}

class LocalTaskDataSourceImpl implements LocalTaskDataSource {
  final GetStorage _storage;

  LocalTaskDataSourceImpl(this._storage);

  @override
  Future<TaskModel> createTask(TaskModel task) async {
    final tasks = await getTasks();
    tasks.add(task);
    await _saveTasks(tasks);
    return task;
  }

  @override
  Future<void> deleteTask(String id) async {
    final tasks = await getTasks();
    tasks.removeWhere((task) => task.id == id);
    await _saveTasks(tasks);
  }

  @override
  Future<TaskModel> getTask(String id) async {
    final tasks = await getTasks();
    final task = tasks.firstWhere((task) => task.id == id);
    return task;
  }

  @override
  Future<List<TaskModel>> getTasks() async {
    final tasksJson = _storage.read(AppConstants.tasksKey) ?? '[]';
    final List<dynamic> tasksList = json.decode(tasksJson);
    return tasksList.map((taskJson) => TaskModel.fromJson(taskJson)).toList();
  }

  @override
  Future<TaskModel> updateTask(TaskModel updatedTask) async {
    final tasks = await getTasks();
    final index = tasks.indexWhere((task) => task.id == updatedTask.id);
    if (index != -1) {
      tasks[index] = updatedTask;
      await _saveTasks(tasks);
    }
    return updatedTask;
  }

  Future<void> _saveTasks(List<TaskModel> tasks) async {
    final tasksJson = json.encode(tasks.map((task) => task.toJson()).toList());
    await _storage.write(AppConstants.tasksKey, tasksJson);
  }
}
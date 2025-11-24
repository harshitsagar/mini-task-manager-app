import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/task.dart';
import '../../../domain/repositories/task_repository.dart';

part 'task_event.dart';
part 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository taskRepository;

  TaskBloc(this.taskRepository) : super(TaskInitial()) {
    on<LoadTasks>(_onLoadTasks);
    on<AddTask>(_onAddTask);
    on<UpdateTask>(_onUpdateTask);
    on<DeleteTask>(_onDeleteTask);
    on<ToggleTaskCompletion>(_onToggleTaskCompletion);
  }

  Future<void> _onLoadTasks(LoadTasks event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    try {
      final tasks = await taskRepository.getTasks();
      emit(TaskLoaded(tasks: tasks));
    } catch (e) {
      emit(TaskError(message: 'Failed to load tasks: $e'));
    }
  }

  Future<void> _onAddTask(AddTask event, Emitter<TaskState> emit) async {
    if (state is TaskLoaded) {
      final currentState = state as TaskLoaded;
      try {
        final newTask = Task(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: event.title,
          description: event.description,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          isCompleted: false,
        );

        await taskRepository.createTask(newTask);
        final tasks = await taskRepository.getTasks();
        emit(TaskLoaded(tasks: tasks));
      } catch (e) {
        emit(TaskError(message: 'Failed to add task: $e'));
        emit(currentState);
      }
    }
  }

  Future<void> _onUpdateTask(UpdateTask event, Emitter<TaskState> emit) async {
    if (state is TaskLoaded) {
      final currentState = state as TaskLoaded;
      try {
        final updatedTask = event.task.copyWith(updatedAt: DateTime.now());
        await taskRepository.updateTask(updatedTask);
        final tasks = await taskRepository.getTasks();
        emit(TaskLoaded(tasks: tasks));
      } catch (e) {
        emit(TaskError(message: 'Failed to update task: $e'));
        emit(currentState);
      }
    }
  }

  Future<void> _onDeleteTask(DeleteTask event, Emitter<TaskState> emit) async {
    if (state is TaskLoaded) {
      final currentState = state as TaskLoaded;
      try {
        await taskRepository.deleteTask(event.taskId);
        final tasks = await taskRepository.getTasks();
        emit(TaskLoaded(tasks: tasks));
      } catch (e) {
        emit(TaskError(message: 'Failed to delete task: $e'));
        emit(currentState);
      }
    }
  }

  Future<void> _onToggleTaskCompletion(
      ToggleTaskCompletion event,
      Emitter<TaskState> emit,
      ) async {
    if (state is TaskLoaded) {
      final currentState = state as TaskLoaded;
      try {
        final updatedTask = event.task.copyWith(
          isCompleted: !event.task.isCompleted,
          updatedAt: DateTime.now(),
        );
        await taskRepository.updateTask(updatedTask);
        final tasks = await taskRepository.getTasks();
        emit(TaskLoaded(tasks: tasks));
      } catch (e) {
        emit(TaskError(message: 'Failed to update task: $e'));
        emit(currentState);
      }
    }
  }
}
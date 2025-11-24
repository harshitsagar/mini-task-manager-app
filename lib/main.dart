import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mini_task_manager_app/data/datasources/local_task_data_source.dart';
import 'package:mini_task_manager_app/data/repositories/task_repository_impl.dart';
import 'package:mini_task_manager_app/domain/repositories/task_repository.dart';
import 'package:mini_task_manager_app/presentation/blocs/task/task_bloc.dart';
import 'package:mini_task_manager_app/presentation/pages/task_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = GetStorage().read('isDarkMode') ?? false;

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
      GetStorage().write('isDarkMode', _isDarkMode);
    });
  }

  ThemeData get _lightTheme {
    return ThemeData(
      primarySwatch: Colors.blue,
      scaffoldBackgroundColor: Colors.grey.shade50,
    );
  }

  ThemeData get _darkTheme {
    return ThemeData(
      primarySwatch: Colors.blue,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.grey.shade900,
    );
  }

  @override
  Widget build(BuildContext context) {
    final GetStorage storage = GetStorage();
    final LocalTaskDataSource localDataSource = LocalTaskDataSourceImpl(storage);
    final TaskRepository taskRepository = TaskRepositoryImpl(localDataSource);
    final TaskBloc taskBloc = TaskBloc(taskRepository)..add(LoadTasks());

    return BlocProvider<TaskBloc>(
      create: (context) => taskBloc,
      child: ScreenUtilInit(
        designSize: const Size(360, 690),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp(
            title: 'Task Manager',
            theme: _isDarkMode ? _darkTheme : _lightTheme,
            home: TaskListScreen(toggleTheme: _toggleTheme),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}

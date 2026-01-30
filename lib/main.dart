import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/reminder_bloc.dart';
import 'screens/home_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Ensure initialization is complete before running app
  await NotificationService().init();

  runApp(const WaterReminderApp());
}

class WaterReminderApp extends StatelessWidget {
  const WaterReminderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (context) => NotificationService(),
      child: BlocProvider(
        create: (context) => ReminderBloc(context.read<NotificationService>())..add(LoadReminders()),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Water Reminder',
          theme: ThemeData(
            primarySwatch: Colors.blue,
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.lightBlueAccent,
              brightness: Brightness.light,
            ),
          ),
          home: const HomeScreen(),
        ),
      ),
    );
  }
}

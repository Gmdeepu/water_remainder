import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/reminder_bloc.dart';
import 'add_reminder_screen.dart';
import 'reminder_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hydration Companion'),
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ReminderListScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: BlocBuilder<ReminderBloc, ReminderState>(
          builder: (context, state) {
            bool isAutoEnabled = false;
            // DateTime? nextReminder;

            if (state is ReminderLoaded) {
              isAutoEnabled = state.isAutoEnabled;
             
              if (state.pendingReminders.isNotEmpty) {
              
              }
            }

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.water_drop,
                  size: 100,
                  color: Colors.blueAccent,
                ),
                const SizedBox(height: 20),
                Text(
                  isAutoEnabled
                      ? 'Auto-Reminders Active'
                      : 'Auto-Reminders Paused',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 10),
                if (state is ReminderLoaded &&
                    state.pendingReminders.isNotEmpty)
                  Text('${state.pendingReminders.length} scheduled reminders'),

                const SizedBox(height: 40),

               
                ElevatedButton.icon(
                  onPressed: () {
                    context.read<ReminderBloc>().add(ToggleAutoReminders());
                  },
                  icon: Icon(
                    isAutoEnabled
                        ? Icons.notifications_off
                        : Icons.notifications_active,
                  ),
                  label: Text(
                    isAutoEnabled
                        ? 'Disable Auto Reminder'
                        : 'Enable Auto Reminder',
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Add Custom Button
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddReminderScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add Custom Reminder'),
                ),
                SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () {
                    context.read<ReminderBloc>().add(InstantNotification());
                  },
                  label: const Text('Instant notification'), // demo purpose
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

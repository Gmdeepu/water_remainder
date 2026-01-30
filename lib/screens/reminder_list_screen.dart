import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart'; 
import '../bloc/reminder_bloc.dart';

class ReminderListScreen extends StatelessWidget {
  const ReminderListScreen({super.key});

  @override
  Widget build(BuildContext context) {
   
    context.read<ReminderBloc>().add(LoadReminders());

    return Scaffold(
      appBar: AppBar(title: const Text('Scheduled Reminders')),
      body: BlocBuilder<ReminderBloc, ReminderState>(
        builder: (context, state) {
          if (state is ReminderLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ReminderLoaded) {
            if (state.pendingReminders.isEmpty) {
              return const Center(child: Text('No active reminders.'));
            }

            return ListView.separated(
              itemCount: state.pendingReminders.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final item = state.pendingReminders[index];
                String timeLabel = "Scheduled Notification";
                if (item.id > 1000000000) {
                   try {
                     // We used milliseconds / 1000 for ID. So multiply by 1000.
                     final dt = DateTime.fromMillisecondsSinceEpoch(item.id * 1000);
                     timeLabel = DateFormat('MMM d, h:mm a').format(dt);
                   } catch (_) {}
                } else if (item.id == 0) {
                    timeLabel = "Auto-Repeating Reminder";
                }

                return ListTile(
                  leading: const Icon(Icons.alarm, color: Colors.blue),
                  title: Text(item.title ?? 'Water Reminder'),
                  subtitle: Text('$timeLabel\n${item.body ?? ""}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      context.read<ReminderBloc>().add(DeleteReminder(item.id));
                    },
                  ),
                );
              },
            );
          } else if (state is ReminderError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

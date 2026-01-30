import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

// Events
abstract class ReminderEvent extends Equatable {
  const ReminderEvent();

  @override
  List<Object> get props => [];
}

class LoadReminders extends ReminderEvent {}

class InstantNotification extends ReminderEvent {}

class ToggleAutoReminders extends ReminderEvent {}

class AddCustomReminder extends ReminderEvent {
  final DateTime scheduledTime;
  const AddCustomReminder(this.scheduledTime);
}

class DeleteReminder extends ReminderEvent {
  final int id;
  const DeleteReminder(this.id);
}

// States
abstract class ReminderState extends Equatable {
  const ReminderState();

  @override
  List<Object> get props => [];
}

class ReminderLoading extends ReminderState {}

class ReminderLoaded extends ReminderState {
  final List<PendingNotificationRequest> pendingReminders;
  final bool isAutoEnabled;

  const ReminderLoaded({
    required this.pendingReminders,
    required this.isAutoEnabled,
  });

  @override
  List<Object> get props => [pendingReminders, isAutoEnabled];
}

class ReminderError extends ReminderState {
  final String message;
  const ReminderError(this.message);
}

// Bloc
class ReminderBloc extends Bloc<ReminderEvent, ReminderState> {
  final NotificationService _notificationService;

  ReminderBloc(this._notificationService) : super(ReminderLoading()) {
    on<LoadReminders>(_onLoadReminders);
    on<ToggleAutoReminders>(_onToggleAutoReminders);
    on<AddCustomReminder>(_onAddCustomReminder);
    on<DeleteReminder>(_onDeleteReminder);
    on<InstantNotification>(_onInstantNotification);
  }

  Future<void> _onLoadReminders(
    LoadReminders event,
    Emitter<ReminderState> emit,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isAutoEnabled = prefs.getBool('isAutoEnabled') ?? false;
      final pending = await _notificationService.getPendingReminders();
      
      emit(ReminderLoaded(
        pendingReminders: pending,
        isAutoEnabled: isAutoEnabled,
      ));
    } catch (e) {
      emit(ReminderError('Failed to load reminders: $e'));
    }
  }

  Future<void> _onToggleAutoReminders(
    ToggleAutoReminders event,
    Emitter<ReminderState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is ReminderLoaded) {
        final prefs = await SharedPreferences.getInstance();
        final newValue = !currentState.isAutoEnabled;
        
        await prefs.setBool('isAutoEnabled', newValue);
        
        if (newValue) {
          await _notificationService.scheduleAutoReminders();
        } else {
          await _notificationService.cancelAutoReminders();
        }

        
        final pending = await _notificationService.getPendingReminders();
        emit(ReminderLoaded(
          pendingReminders: pending,
          isAutoEnabled: newValue,
        ));
      }
    } catch (e) {
      emit(ReminderError('Failed to toggle auto reminders'));
    }
  }

  Future<void> _onInstantNotification(
    InstantNotification event,
    Emitter<ReminderState> emit,
  ) async {
    try {
      await _notificationService.showInstantNotification();
            add(LoadReminders());

    } catch (e) {
      emit(ReminderError('Failed to trigger'));
    }
  }

  Future<void> _onAddCustomReminder(
    AddCustomReminder event,
    Emitter<ReminderState> emit,
  ) async {
    try {
       await _notificationService.scheduleCustomReminder(event.scheduledTime);
       // Refresh
       add(LoadReminders());
    } catch (e) {
      emit(ReminderError('Failed to add reminder'));
    }
  }

  Future<void> _onDeleteReminder(
    DeleteReminder event,
    Emitter<ReminderState> emit,
  ) async {
    try {
      await _notificationService.cancelReminder(event.id);
      add(LoadReminders());
    } catch (e) {
      emit(ReminderError('Failed to delete reminder'));
    }
  }
}

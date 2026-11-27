import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/vehicle_model.dart';

abstract class ReminderRepository {
  Future<List<Reminder>> fetchReminders(String vehicleId);
  Future<Reminder> addReminder(Reminder reminder);
  Future<Reminder> updateReminder(Reminder reminder);
  Future<void> toggleReminder(String id, bool isCompleted);
  Future<void> deleteReminder(String id);
}

class SupabaseReminderRepository implements ReminderRepository {
  final SupabaseClient? _customClient;

  SupabaseReminderRepository({SupabaseClient? client})
      : _customClient = client;

  SupabaseClient get _client => _customClient ?? Supabase.instance.client;

  @override
  Future<List<Reminder>> fetchReminders(String vehicleId) async {
    try {
      final List<dynamic> rows = await _client
          .from('reminders')
          .select()
          .eq('vehicle_id', vehicleId)
          .order('due_date', ascending: true);

      return rows
          .map((r) => Reminder.fromSupabase(r as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('SupabaseReminderRepository fetchReminders error: $e');
      return [];
    }
  }

  @override
  Future<Reminder> addReminder(Reminder reminder) async {
    try {
      final map = reminder.toSupabaseMap();
      map.remove('id');

      final row = await _client
          .from('reminders')
          .insert(map)
          .select()
          .single();

      return Reminder.fromSupabase(row);
    } catch (e) {
      debugPrint('SupabaseReminderRepository addReminder error: $e');
      rethrow;
    }
  }

  @override
  Future<Reminder> updateReminder(Reminder reminder) async {
    try {
      final map = reminder.toSupabaseMap();
      map.remove('id');

      final row = await _client
          .from('reminders')
          .update(map)
          .eq('id', reminder.id)
          .select()
          .single();

      return Reminder.fromSupabase(row);
    } catch (e) {
      debugPrint('SupabaseReminderRepository updateReminder error: $e');
      rethrow;
    }
  }

  @override
  Future<void> toggleReminder(String id, bool isCompleted) async {
    try {
      await _client
          .from('reminders')
          .update({'is_completed': isCompleted})
          .eq('id', id);
    } catch (e) {
      debugPrint('SupabaseReminderRepository toggleReminder error: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteReminder(String id) async {
    try {
      await _client.from('reminders').delete().eq('id', id);
    } catch (e) {
      debugPrint('SupabaseReminderRepository deleteReminder error: $e');
      rethrow;
    }
  }
}

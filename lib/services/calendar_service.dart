import 'package:add_2_calendar/add_2_calendar.dart';
import '../models/task.dart';

class CalendarService {
  Future<bool> addTaskToCalendar(Task task) async {
    try {
      final Event event = Event(
        title: task.title,
        description: 'Task from Let\'s Go app',
        startDate: task.nextDueDate ?? DateTime.now(),
        endDate: (task.nextDueDate ?? DateTime.now()).add(const Duration(hours: 1)),
      );

      return await Add2Calendar.addEvent2Cal(event);
    } catch (e) {
      print('Error adding to calendar: $e');
      return false;
    }
  }

  DateTime getNextDueDate(String frequency, DateTime fromDate) {
    switch (frequency) {
      case 'daily':
        return fromDate.add(const Duration(days: 1));
      case 'weekly':
        return fromDate.add(const Duration(days: 7));
      case 'biweekly':
        return fromDate.add(const Duration(days: 14));
      case 'monthly':
        return DateTime(fromDate.year, fromDate.month + 1, fromDate.day);
      case 'every_3_months':
        return DateTime(fromDate.year, fromDate.month + 3, fromDate.day);
      case 'every_6_months':
        return DateTime(fromDate.year, fromDate.month + 6, fromDate.day);
      case 'yearly':
        return DateTime(fromDate.year + 1, fromDate.month, fromDate.day);
      default:
        return fromDate.add(const Duration(days: 7));
    }
  }
}

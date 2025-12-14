import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

// This enum defines the different views the calendar can have.
enum CalendarView { week, month, year }

class CalendarProvider with ChangeNotifier {
  // --- FIX: Define the valid date range for the entire calendar ---
  final DateTime firstValidDate = DateTime.utc(2024, 1, 1);
  final DateTime lastValidDate = DateTime.utc(2026, 12, 31);

  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarView _calendarView = CalendarView.week;

  CalendarProvider() {
    // Ensure the initial focused day is within the valid range
    if (_focusedDay.isBefore(firstValidDate)) {
      _focusedDay = firstValidDate;
      _selectedDay = firstValidDate;
    }
    if (_focusedDay.isAfter(lastValidDate)) {
      _focusedDay = lastValidDate;
      _selectedDay = lastValidDate;
    }
  }

  DateTime get focusedDay => _focusedDay;
  DateTime get selectedDay => _selectedDay;
  CalendarView get calendarView => _calendarView;

  CalendarFormat get calendarFormat {
    switch (_calendarView) {
      case CalendarView.week:
        return CalendarFormat.week;
      case CalendarView.month:
        return CalendarFormat.month;
      case CalendarView.year:
        return CalendarFormat.month;
    }
  }

  void selectDay(DateTime selectedDay, DateTime focusedDay) {
    // The TableCalendar's firstDay and lastDay props will prevent out-of-bounds selection.
    if (!isSameDay(_selectedDay, selectedDay)) {
      _selectedDay = selectedDay;
      _focusedDay = focusedDay;

      // --- UPDATE: Implement the drill-down from Month to Week view ---
      // If the user is viewing a full month and taps a day, switch to that week.
      if (_calendarView == CalendarView.month) {
        _calendarView = CalendarView.week;
      }

      notifyListeners();
    }
  }

  void focusDay(DateTime focusedDay) {
    _focusedDay = focusedDay;
    notifyListeners();
  }

  void goToPreviousPage() {
    switch (_calendarView) {
      case CalendarView.week:
        _focusedDay = DateTime(
          _focusedDay.year,
          _focusedDay.month,
          _focusedDay.day - 7,
        );
        break;
      case CalendarView.month:
        _focusedDay = DateTime(
          _focusedDay.year,
          _focusedDay.month - 1,
          _focusedDay.day,
        );
        break;
      case CalendarView.year:
        _focusedDay = DateTime(
          _focusedDay.year - 12,
          _focusedDay.month,
          _focusedDay.day,
        );
        break;
    }
    notifyListeners();
  }

  void goToNextPage() {
    switch (_calendarView) {
      case CalendarView.week:
        _focusedDay = DateTime(
          _focusedDay.year,
          _focusedDay.month,
          _focusedDay.day + 7,
        );
        break;
      case CalendarView.month:
        _focusedDay = DateTime(
          _focusedDay.year,
          _focusedDay.month + 1,
          _focusedDay.day,
        );
        break;
      case CalendarView.year:
        _focusedDay = DateTime(
          _focusedDay.year + 12,
          _focusedDay.month,
          _focusedDay.day,
        );
        break;
    }
    notifyListeners();
  }

  void toggleCalendarView() {
    if (_calendarView == CalendarView.week) {
      _calendarView = CalendarView.month;
    } else if (_calendarView == CalendarView.month) {
      _calendarView = CalendarView.year;
    } else {
      _calendarView = CalendarView.week;
    }
    notifyListeners();
  }

  void selectYear(int year) {
    _focusedDay = DateTime(year, _focusedDay.month, _focusedDay.day);
    _calendarView = CalendarView.month;
    notifyListeners();
  }
}

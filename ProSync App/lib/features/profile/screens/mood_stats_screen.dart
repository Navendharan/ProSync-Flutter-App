import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:prosync/features/mood_tracker/models/mood.dart';
import 'package:prosync/features/mood_tracker/providers/mood_provider.dart';

class MoodStatsScreen extends StatefulWidget {
  const MoodStatsScreen({super.key});

  @override
  State<MoodStatsScreen> createState() => _MoodStatsScreenState();
}

class _MoodStatsScreenState extends State<MoodStatsScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  late final Map<DateTime, List<Mood>> _moodEvents;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    final moodProvider = Provider.of<MoodProvider>(context, listen: false);

    // Group moods by date
    _moodEvents = {};
    for (var mood in moodProvider.moodHistory) {
      final date =
          DateTime(mood.timestamp.year, mood.timestamp.month, mood.timestamp.day);
      if (_moodEvents[date] == null) {
        _moodEvents[date] = [];
      }
      _moodEvents[date]!.add(mood);
    }
  }

  List<Mood> _getEventsForDay(DateTime day) {
    return _moodEvents[DateTime(day.year, day.month, day.day)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        // UPDATED: Styling for the main title
        title: Text(
          'Mood Tracker',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // NEW: Added space between title and subtitle
            const SizedBox(height: 16),
            // UPDATED: Styling for the subtitle
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0, left: 8.0),
              child: Text(
                'Mood Stats',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.normal,
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: TableCalendar<Mood>(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                eventLoader: _getEventsForDay,
                startingDayOfWeek: StartingDayOfWeek.sunday,
                calendarStyle: CalendarStyle(
                  outsideDaysVisible: false,
                  markerDecoration: const BoxDecoration(
                    color: Colors.transparent,
                  ),
                  todayDecoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                headerStyle: HeaderStyle(
                  titleCentered: true,
                  formatButtonVisible: false,
                  titleTextStyle: theme.textTheme.titleMedium!,
                  leftChevronIcon:
                      Icon(Icons.chevron_left, color: theme.iconTheme.color),
                  rightChevronIcon:
                      Icon(Icons.chevron_right, color: theme.iconTheme.color),
                ),
                calendarBuilders: CalendarBuilders(
                  markerBuilder: (context, day, events) {
                    if (events.isNotEmpty) {
                      return Positioned(
                        bottom: 1,
                        child: Image.asset(
                          events.first.assetPath,
                          width: 28,
                          height: 28,
                        ),
                      );
                    }
                    return null;
                  },
                ),
                onDaySelected: (selectedDay, focusedDay) {
                  if (!isSameDay(_selectedDay, selectedDay)) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                  }
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:prosync/app/providers/calendar_provider.dart';
import 'package:prosync/app/widgets/custom_calendar.dart';
import 'package:prosync/features/mood_tracker/models/mood.dart';
import 'package:prosync/features/mood_tracker/providers/mood_provider.dart';
import 'package:prosync/features/home/providers/quote_provider.dart';
import 'package:prosync/features/home/widgets/home_header.dart';
import 'package:prosync/features/home/widgets/quote_of_the_day_card.dart';
import 'package:prosync/features/home/widgets/priority_task_list.dart';
import 'package:prosync/features/home/widgets/squad_watchlist.dart';
import 'package:prosync/features/mood_tracker/screens/mood_tracker_screen.dart';
import 'package:prosync/features/quests/providers/daily_task_provider.dart';
import 'package:prosync/features/quests/models/daily_task.dart';
import 'package:prosync/features/home/widgets/past_day_stats_card.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onProfileTapped;
  const HomeScreen({super.key, required this.onProfileTapped});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  void _openMoodTracker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const MoodTrackerScreen(),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final selectedDay = context.watch<CalendarProvider>().selectedDay;
    final dayTasks =
        context.watch<DailyTaskProvider>().tasksForDay(selectedDay);
    final mood = context.watch<MoodProvider>().moodForDay(selectedDay);

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16.0,
            16.0 + MediaQuery.of(context).padding.top,
            16.0,
            100.0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeader(onProfileTapped: widget.onProfileTapped),
              const SizedBox(height: 24),
              const CustomCalendar(),
              const SizedBox(height: 24),
              _buildContentForDay(selectedDay, dayTasks, mood),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContentForDay(
      DateTime selectedDate, List<DailyTask> dayTasks, Mood? mood) {
    // --- FIX: Use the actual current time to determine today, past, and future. ---
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectedDay =
        DateTime(selectedDate.year, selectedDate.month, selectedDate.day);

    final isToday = selectedDay == today;
    final isFuture = selectedDay.isAfter(today);

    if (isToday) {
      // --- FIX: Pass the current day's date to the builder. ---
      return _buildTodayContent(selectedDay);
    } else if (isFuture) {
      return _buildFutureContent(dayTasks);
    } else {
      return _buildPastContent(dayTasks, mood, selectedDate);
    }
  }

  // --- Content for Today ---
  // --- FIX: Accept a date parameter to avoid hardcoding. ---
  Widget _buildTodayContent(DateTime date) {
    final todaysIncompleteTasks = context
        .watch<DailyTaskProvider>()
        // --- FIX: Use the passed-in date. ---
        .tasksForDay(date)
        .where((task) => !task.isDone)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _QuoteCard(),
        const SizedBox(height: 24),
        _MoodTrackerCard(
          onTap: _openMoodTracker,
          // --- FIX: Use the passed-in date. ---
          mood: context.watch<MoodProvider>().moodForDay(date),
          // --- FIX: Use the passed-in date. ---
          selectedDate: date,
        ),
        const SizedBox(height: 24),
        const _SectionHeader("Squad Watchlist"),
        const SizedBox(height: 16),
        const SquadWatchlist(),
        const SizedBox(height: 24),
        const _SectionHeader("Today's Quests"),
        const SizedBox(height: 16),
        InteractiveTaskList(tasks: todaysIncompleteTasks),
      ],
    );
  }

  // --- Content for a Future Date ---
  Widget _buildFutureContent(List<DailyTask> tasks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _QuoteCard(),
        const SizedBox(height: 24),
        const _SectionHeader("Upcoming Quests"),
        const SizedBox(height: 16),
        InteractiveTaskList(tasks: tasks)
      ],
    );
  }

  // --- Content for a Past Date ---
  Widget _buildPastContent(List<DailyTask> tasks, Mood? mood, DateTime date) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _QuoteCard(),
        const SizedBox(height: 24),
        _MoodTrackerCard(
            onTap: _openMoodTracker, mood: mood, selectedDate: date),
        const SizedBox(height: 24),
        PastDayStatsCard(tasks: tasks),
      ],
    );
  }
}

// --- Helper Widgets ---

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context)
          .textTheme
          .headlineSmall
          ?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard();

  @override
  Widget build(BuildContext context) {
    return Consumer<QuoteProvider>(
      builder: (context, quoteProvider, child) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: QuoteOfTheDayCard(
            key: ValueKey<String>(
              quoteProvider.quote?.text ?? 'loading',
            ),
            quote: quoteProvider.quote?.text ?? 'Loading quote...',
            author: quoteProvider.quote?.author ?? '',
          ),
        );
      },
    );
  }
}

class _MoodTrackerCard extends StatelessWidget {
  final VoidCallback onTap;
  final Mood? mood;
  final DateTime selectedDate;

  const _MoodTrackerCard({
    required this.onTap,
    required this.mood,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // --- FIX: Use the actual current time. ---
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final isToday = selectedDate.year == today.year &&
        selectedDate.month == today.month &&
        selectedDate.day == today.day;

    String title;
    Widget trailing;

    if (mood != null) {
      title = isToday
          ? "You're feeling ${mood!.mood}!"
          : "You felt ${mood!.mood} this day";
      trailing = Image.asset(mood!.assetPath, width: 32);
    } else {
      title =
          isToday ? "What's your mood today?" : "How was your mood this day?";
      trailing = const Icon(Icons.arrow_forward_ios, size: 16);
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            Row(
              children: [
                trailing,
                if (mood == null) const SizedBox(width: 8),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

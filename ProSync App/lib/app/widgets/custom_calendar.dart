import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:prosync/app/providers/calendar_provider.dart';
import 'package:table_calendar/table_calendar.dart';

class CustomCalendar extends StatelessWidget {
  const CustomCalendar({super.key});

  @override
  Widget build(BuildContext context) {
    final calendarProvider = context.watch<CalendarProvider>();
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CalendarHeader(
          focusedDay: calendarProvider.focusedDay,
          onLeftArrowTap: calendarProvider.goToPreviousPage,
          onRightArrowTap: calendarProvider.goToNextPage,
          onViewButtonTap: calendarProvider.toggleCalendarView,
          currentView: calendarProvider.calendarView,
        ),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _buildCalendarView(calendarProvider, theme),
        ),
      ],
    );
  }

  Widget _buildCalendarView(CalendarProvider provider, ThemeData theme) {
    switch (provider.calendarView) {
      case CalendarView.week:
      case CalendarView.month:
        return _buildTableCalendar(provider, theme);
      case CalendarView.year:
        return _YearView(
          key: ValueKey(provider.focusedDay.year),
          focusedYear: provider.focusedDay,
          onYearSelected: provider.selectYear,
          provider: provider, // Pass provider to access date range
        );
    }
  }

  Widget _buildTableCalendar(CalendarProvider provider, ThemeData theme) {
    return TableCalendar(
      key: ValueKey(provider.calendarFormat),
      // --- FIX: Use the valid date range from the provider ---
      firstDay: provider.firstValidDate,
      lastDay: provider.lastValidDate,
      focusedDay: provider.focusedDay,
      calendarFormat: provider.calendarFormat,
      selectedDayPredicate: (day) => isSameDay(provider.selectedDay, day),
      onDaySelected: (selectedDay, focusedDay) {
        provider.selectDay(selectedDay, focusedDay);
      },
      onPageChanged: provider.focusDay,
      headerVisible: false,
      // --- FIX: Removed the incorrect enabledDayPredicate ---
      calendarStyle: CalendarStyle(
        // TableCalendar automatically handles disabled text style
        todayDecoration: BoxDecoration(
          color: theme.colorScheme.primary.withOpacity(0.5),
          shape: BoxShape.circle,
        ),
        selectedDecoration: BoxDecoration(
          color: theme.colorScheme.primary,
          shape: BoxShape.circle,
        ),
      ),
      daysOfWeekStyle: DaysOfWeekStyle(
        weekendStyle: TextStyle(color: theme.colorScheme.secondary),
      ),
    );
  }
}

class _CalendarHeader extends StatelessWidget {
  final DateTime focusedDay;
  final VoidCallback onLeftArrowTap;
  final VoidCallback onRightArrowTap;
  final VoidCallback onViewButtonTap;
  final CalendarView currentView;

  const _CalendarHeader({
    required this.focusedDay,
    required this.onLeftArrowTap,
    required this.onRightArrowTap,
    required this.onViewButtonTap,
    required this.currentView,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final headerText = currentView == CalendarView.year
        ? DateFormat.y().format(focusedDay)
        : DateFormat.MMMM().format(focusedDay);

    final viewButtonText = currentView == CalendarView.week
        ? 'Week'
        : currentView == CalendarView.month
            ? 'Month'
            : 'Year';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: onLeftArrowTap,
          ),
          Expanded(
            child: Center(
              child: Text(
                headerText,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          _ViewToggleButton(
            label: viewButtonText,
            onPressed: onViewButtonTap,
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: onRightArrowTap,
          ),
        ],
      ),
    );
  }
}

class _ViewToggleButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _ViewToggleButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final color = theme.colorScheme.primary;

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isDarkMode ? color.withOpacity(0.2) : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _YearView extends StatelessWidget {
  final DateTime focusedYear;
  final Function(int year) onYearSelected;
  // --- FIX: Added provider to check date range ---
  final CalendarProvider provider;

  const _YearView(
      {super.key,
      required this.focusedYear,
      required this.onYearSelected,
      required this.provider});

  @override
  Widget build(BuildContext context) {
    final currentYear = focusedYear.year;
    final years = List.generate(12, (index) => (currentYear - 6) + index);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 2.2,
      ),
      itemCount: years.length,
      itemBuilder: (context, index) {
        final year = years[index];
        final isSelected = year == currentYear;
        // --- FIX: Check if the year is within the valid range ---
        final isEnabled = year >= provider.firstValidDate.year &&
            year <= provider.lastValidDate.year;

        return GestureDetector(
          // --- FIX: Only allow taps on enabled years ---
          onTap: isEnabled ? () => onYearSelected(year) : null,
          child: Container(
            margin: const EdgeInsets.all(8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              // --- FIX: Style disabled years differently ---
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : isEnabled
                      ? Theme.of(context).colorScheme.surface
                      : Theme.of(context).disabledColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              year.toString(),
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected
                    ? Theme.of(context).colorScheme.onPrimary
                    // --- FIX: Style disabled text differently ---
                    : isEnabled
                        ? Theme.of(context).textTheme.bodyLarge?.color
                        : Theme.of(context).disabledColor,
              ),
            ),
          ),
        );
      },
    );
  }
}

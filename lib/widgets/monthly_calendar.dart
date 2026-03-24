import 'package:flutter/material.dart';
import 'package:zen_beans/src/rust/api/db.dart';
import 'mood_bean.dart';
import 'day_detail_sheet.dart';
import 'package:flutter_animate/flutter_animate.dart';

class MonthlyCalendar extends StatelessWidget {
  final DateTime currentMonth;
  final List<DayEntry> entries;

  const MonthlyCalendar({super.key, required this.currentMonth, required this.entries});

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(currentMonth.year, currentMonth.month);
    final firstDayOffset = DateTime(currentMonth.year, currentMonth.month, 1).weekday % 7; 
    
    final weekdays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: weekdays.map((day) => 
               Text(day, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade400, fontSize: 13))
            ).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 16,
              crossAxisSpacing: 8,
              childAspectRatio: 0.9,
            ),
            itemCount: daysInMonth + firstDayOffset,
            itemBuilder: (context, index) {
              if (index < firstDayOffset) return const SizedBox.shrink();
              
              final dayNumber = index - firstDayOffset + 1;
              
              final dayEntries = entries.where((e) {
                final eDate = DateTime.fromMillisecondsSinceEpoch(e.date);
                return eDate.day == dayNumber && eDate.month == currentMonth.month && eDate.year == currentMonth.year;
              }).toList();
              
              // Sort descending by date to show the latest entry if multiple exist
              dayEntries.sort((a, b) => b.date.compareTo(a.date));
              final entry = dayEntries.isNotEmpty ? dayEntries.first : null;

              return GestureDetector(
                onTap: () {
                  if (entry != null) {
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      isScrollControlled: true,
                      builder: (context) => DayDetailSheet(entry: entry),
                    );
                  }
                },
                child: Center(
                  child: MoodBean(
                    moodLevel: entry?.moodType ?? 0,
                    dateNumber: dayNumber,
                    size: 44,
                  ).animate().scale(delay: (index * 5).ms, duration: 250.ms, curve: Curves.easeOutBack),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

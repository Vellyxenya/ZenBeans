import 'package:flutter/material.dart';
import 'package:zen_beans/src/rust/api/db.dart';
import '../data/stickers.dart';
import 'mood_bean.dart';
import 'package:flutter_animate/flutter_animate.dart';

class DailyTimeline extends StatelessWidget {
  final List<DayEntry> entries;

  const DailyTimeline({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.spa, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text(
              "No entries yet. Add your first bean!",
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        final date = DateTime.fromMillisecondsSinceEpoch(entry.date);
        final dateString = "${date.day}/${date.month}";

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.05),
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Column(
                  children: [
                    Text(dateString, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                    const SizedBox(height: 8),
                    MoodBean(moodLevel: entry.moodType, size: 44),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: entry.activities.map((act) {
                           final sticker = stickerMap[act];
                           if (sticker == null) return const SizedBox.shrink();
                           return Container(
                             padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                             decoration: BoxDecoration(
                               color: Colors.white,
                               borderRadius: BorderRadius.circular(16),
                               border: Border.all(color: Colors.grey.shade200),
                               boxShadow: [
                                 BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))
                               ]
                             ),
                             child: Row(
                               mainAxisSize: MainAxisSize.min,
                               children: [
                                 Icon(sticker.icon, size: 14, color: Colors.blueGrey.shade600),
                                 const SizedBox(width: 4),
                                 Text(sticker.label, style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade700, fontWeight: FontWeight.bold)),
                               ],
                             ),
                           );
                        }).toList(),
                      ),
                      if (entry.note.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(entry.note, style: TextStyle(color: Colors.grey.shade700)),
                      ]
                    ],
                  ),
                )
              ],
            ),
          ),
        ).animate().slideX(begin: 0.1, duration: 400.ms, curve: Curves.easeOut).fadeIn();
      },
    );
  }
}

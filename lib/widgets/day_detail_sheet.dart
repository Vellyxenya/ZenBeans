import 'package:flutter/material.dart';
import 'package:zen_beans/src/rust/api/db.dart';
import '../data/stickers.dart';
import 'mood_bean.dart';

class DayDetailSheet extends StatelessWidget {
  final DayEntry entry;

  const DayDetailSheet({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final date = DateTime.fromMillisecondsSinceEpoch(entry.date);
    final dateStr = "${date.day}/${date.month}/${date.year}";

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFFAFAFA),
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      padding: EdgeInsets.only(
        left: 32.0,
        right: 32.0,
        top: 32.0,
        bottom: MediaQuery.of(context).padding.bottom + 32.0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(dateStr, style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 24),
          Center(
            child: MoodBean(moodLevel: entry.moodType, size: 80),
          ),
          const SizedBox(height: 48),
          const Text("What you did", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: entry.activities.map((act) {
              final sticker = stickerMap[act];
              if (sticker == null) return const SizedBox.shrink();
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200, width: 1.5),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))
                  ]
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(sticker.icon, size: 20, color: Colors.blueGrey.shade600),
                    const SizedBox(width: 8),
                    Text(sticker.label, style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade700, fontWeight: FontWeight.bold)),
                  ],
                ),
              );
            }).toList(),
          ),
          if (entry.note.isNotEmpty) ...[
            const SizedBox(height: 32),
            const Text("Notes", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade200, width: 1.5),
              ),
              child: Text(entry.note, style: TextStyle(color: Colors.grey.shade800, height: 1.5)),
            ),
          ],
        ],
      ),
    );
  }
}

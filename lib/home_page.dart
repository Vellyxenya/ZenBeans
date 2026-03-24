import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'widgets/mood_bean.dart';
import 'widgets/monthly_calendar.dart';
import 'widgets/sticker_picker.dart';
import 'package:zen_beans/src/rust/api/db.dart';

final entriesProvider = FutureProvider<List<DayEntry>>((ref) async {
  final now = DateTime.now();
  return await getEntriesForMonth(month: now.month, year: now.year);
});

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(entriesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      appBar: AppBar(
        title: const Text('ZenBean', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "This Month",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF5A5A5A)),
                ),
                IconButton(
                  icon: const Icon(Icons.cloud_sync, color: Color(0xFFFF85A1)),
                  onPressed: () {
                    syncWithCloud();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Syncing with Firebase...')),
                    );
                  },
                )
              ],
            ),
          ),
          
          Expanded(
            child: entriesAsync.when(
              data: (entries) => MonthlyCalendar(currentMonth: DateTime.now(), entries: entries),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error loading entries: $err')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEntrySheet(context, ref),
        backgroundColor: const Color(0xFFFF85A1),
        elevation: 4,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Check-in", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ).animate().scale(delay: 500.ms, duration: 300.ms, curve: Curves.easeOutBack),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  void _showAddEntrySheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddEntrySheet(),
    ).then((_) {
      ref.invalidate(entriesProvider);
    });
  }
}

class AddEntrySheet extends StatefulWidget {
  const AddEntrySheet({super.key});

  @override
  State<AddEntrySheet> createState() => _AddEntrySheetState();
}

class _AddEntrySheetState extends State<AddEntrySheet> {
  int _selectedMood = 3;
  final List<int> _selectedStickers = [];

  void _saveEntry() async {
    final now = DateTime.now();
    final entry = DayEntry(
      id: "${now.year}_${now.month}_${now.day}",
      date: now.millisecondsSinceEpoch,
      moodType: _selectedMood,
      activities: Uint16List.fromList(_selectedStickers),
      note: "",
      photoPath: null,
    );
    await saveEntry(entry: entry);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.6,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFFFAFAFA),
            borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
          ),
          padding: EdgeInsets.only(
            left: 24.0, right: 24.0, top: 32.0,
            bottom: MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).padding.bottom + 24.0,
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text("How are you feeling?", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blueGrey), textAlign: TextAlign.center),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(5, (index) {
                    final moodVal = index + 1;
                    final isSelected = _selectedMood == moodVal;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedMood = moodVal),
                      child: MoodBean(
                        moodLevel: moodVal,
                        isSelected: isSelected,
                        size: isSelected ? 65 : 48,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 48),
                const Text("What did you do today?", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                const SizedBox(height: 24),
                StickerPicker(
                  selectedIds: _selectedStickers,
                  onStickerToggled: (id) {
                    setState(() {
                      if (_selectedStickers.contains(id)) {
                        _selectedStickers.remove(id);
                      } else {
                        _selectedStickers.add(id);
                      }
                    });
                  },
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _saveEntry,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFA6C9),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    elevation: 0,
                  ).copyWith(
                    overlayColor: WidgetStateProperty.all(Colors.white.withOpacity(0.2)),
                  ),
                  child: const Text("Save Entry", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }
}

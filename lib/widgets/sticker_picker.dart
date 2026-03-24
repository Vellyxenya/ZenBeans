import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../data/stickers.dart';

class StickerPicker extends StatelessWidget {
  final List<int> selectedIds;
  final Function(int) onStickerToggled;

  const StickerPicker({super.key, required this.selectedIds, required this.onStickerToggled});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: stickerCategories.map((category) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                category.title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: category.stickers.map((sticker) {
                  final isSelected = selectedIds.contains(sticker.id);
                  final color = isSelected ? const Color(0xFFFFA6C9) : Colors.white;
                  final iconColor = isSelected ? Colors.white : Colors.grey.shade500;
                  final borderColor = isSelected ? Colors.transparent : Colors.grey.shade300;

                  return GestureDetector(
                    onTap: () => onStickerToggled(sticker.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 72,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: borderColor, width: 1.5),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: const Color(0xFFFFA6C9).withOpacity(0.4),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                )
                              ]
                            : [],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(sticker.icon, color: iconColor, size: 28),
                          const SizedBox(height: 6),
                          Text(
                            sticker.label,
                            style: TextStyle(color: iconColor, fontWeight: FontWeight.bold, fontSize: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ).animate(target: isSelected ? 1 : 0).scale(begin: const Offset(1, 1), end: const Offset(1.05, 1.05), duration: 200.ms),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
